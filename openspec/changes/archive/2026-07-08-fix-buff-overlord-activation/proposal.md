## Why

潮涌系 buff 存在三个 bug，根因可归结为两类缺失：**霸主 buff 从未注册进 pipeline**（Bug 2/3 的阻塞点）和 **swarm_call 时序配置错误**（Bug 1 的根因）。

### Bug 1：潮涌呼唤不生效

`swarm_call`（潮涌呼唤）在 `buff.json` 中配置为 `buff_type: "pre_hero_turn_buff"`，但 `process_buff()` 检查 `all_enemy_array.size() < 3` 的时机是在 `_turn_process()` **之后**（史莱姆已生成 3 个基础值），导致 `3 < 3` 永远为 false，pending 永远不被设置。即使 `set_buff()` 购买时设置了 pending（下回合生效一次），`process_buff` 的持续触发逻辑也形同虚设。

```
当前时序（错误）：
  _turn_process() → 生成3只史莱姆 → do_pre_hero_turn_buff → swarm_call.process_buff()
                                                     ↑ 3 < 3 = false → 永不触发

应有时序：
  do_pre_enemy_turn_buff → swarm_call.process_buff() → _turn_process() → 消耗pending生成
                                ↑ 攻击后<3 → pending+=1               ↑ 本回合即生效
```

### Bug 2：潮涌霸主不加分

`swarm_overlord`（潮涌霸主）配置为 `auto_activate: true`，被正确排除出商店池（`game_manager.gd:1679`），但**整个代码库中没有任何逻辑实现"同族≥4时自动注册霸主 buff 到 pipeline"**。测试 `test_overlord_auto_activate` 是空跑的——只在 `family_count >= 4` 时才断言，而霸主自身未注册，count 永远不含霸主，条件永远不满足。

这影响**全部 7 个霸主 buff**（swarm/resonance/desperation/vitality/hunt/swift/evolution overlord），它们的 `process_buff()` 从未被调用：

| buff_id | family | 期望效果 | 实际状态 |
|---------|--------|----------|----------|
| swarm_overlord | swarm | 每存活1只+3% | ❌ 从未执行 |
| resonance_overlord | resonance | ramp延迟加分 | ❌ 从未执行 |
| desperation_overlord | desperation | 免死+每debuff+8% | ❌ 从未执行（set_buff 也未调用，has_death_immunity 永远 false） |
| vitality_overlord | vitality | 过关hp+1 | ⚠️ game_manager 手动检查 get_family_count 绕过（部分生效） |
| hunt_overlord | hunt | 猎杀系+50% | ❌ 从未执行 |
| swift_overlord | swift | 移动力+1/每格+5% | ❌ 从未执行 |
| evolution_overlord | evolution | 每回合随机+1 | ❌ 从未执行 |

### Bug 3：霸主触发时无闪烁反馈

霸主 buff 的 `set_buff()` 为 `pass`（设计如此——不创建图标），因此没有 `buff_texture` 可供 `buff_pop_effect()` 调用。用户期望霸主生效时，**同派系的所有 buff 图标一起闪烁**，以视觉化体现霸主触发。当前既无此行为，也缺少获取同 family buff 图标的 API。

## What Changes

### 修复 1：swarm_call 时序修正

- 将 `config/buff.json` 中 `swarm_call` 的 `buff_type` 从 `"pre_hero_turn_buff"` 改为 `"pre_enemy_turn_buff"`，使 `process_buff()` 在 `_turn_process()` 之前执行，攻击后检测到 `< 3` 即设置 pending，本回合 `_turn_process` 即消耗生成额外史莱姆。

### 修复 2：霸主 buff 自动注册

- 在 `game_manager._set_buff()` 中，购买 buff 并注册到 pipeline 后，检查该 buff 的 `family` 是否达到 4 个（不含霸主自身，因霸主此时还未注册）。若达到，查找 `buff_json_data` 中同 family 且 `auto_activate: true` 的霸主条目，加载并注册到对应时序 pipeline（`BuffSystem.buff_type.ALWAYS`）。
- 仅在同族从 3→4 时触发一次注册，避免重复注册。
- 霸主 buff 的 `set_buff()` 被调用（执行如 `desperation_overlord` 的 `has_death_immunity` 设置），`process_buff()` 从此每次 `do_post_attack_buff` 被调用。

### 修复 3：同族图标联动闪烁

- `BuffSystem` 新增 `get_family_buffs(family) -> Array` 方法，返回同 family 的所有已注册 buff 实例。
- 霸主 buff 的 `process_buff()` 中，当 `bonus > 0` 时，遍历同 family buff 的 `buff_texture`（跳过无 texture 的霸主自身），对每个调用 `EffectManager.buff_pop_effect()`，实现同族图标一起闪烁。
- 闪烁不阻塞加分逻辑（`buff_pop_effect` 的 tween 可并行启动，不逐个 await）。

## Capabilities

### New Capabilities

无新增 capability，均为对现有 capability 的修改。

### Modified Capabilities

- `buff-overlord`：新增"同族≥4时自动注册霸主 buff 到 pipeline"要求；明确霸主 `set_buff()` 被调用以执行初始化逻辑（如绝境霸主免死标记）；原 spec 中的 ×1.5 乘法描述与实际代码（+3%/只等）不符，以实际代码为准修正
- `data-driven-buff-pipeline`：新增"购买 buff 后检查同族数量并自动注册霸主"的管线扩展行为
- `swarm-call`：修正时序要求——`process_buff` SHALL 在 `pre_enemy_turn` 时序执行（史莱姆生成之前），使 `< 3` 条件能在攻击后、生成前被检测
- `overlord-pulse-border`：霸主触发时的同族图标联动闪烁行为（若该 spec 已有相关要求则修正，否则新增）

## Impact

- **`config/buff.json`**：`swarm_call` 条目的 `buff_type` 值变更（1 行）
- **`scripts/game_manager.gd`**：`_set_buff()` 函数末尾追加同族数量检查 + 霸主自动注册逻辑（约 15-20 行）；需访问 `buff_json_data` 查找霸主条目
- **`scripts/autoload/buff_system.gd`**：新增 `get_family_buffs(family) -> Array` 方法（约 8 行）
- **`scripts/buff/swarm_overlord_buff.gd`**：`process_buff()` 中 `bonus > 0` 分支追加同族图标闪烁逻辑（约 5-8 行）
- **`scripts/buff/resonance_overlord_buff.gd`**：同上追加闪烁（可选，若用户希望所有霸主统一支持）
- **`scripts/buff/desperation_overlord_buff.gd`**：同上
- **`scripts/buff/hunt_overlord_buff.gd`**：同上
- **`scripts/buff/swift_overlord_buff.gd`**：同上
- **`scripts/buff/evolution_overlord_buff.gd`**：同上
- **`scripts/buff/vitality_overlord_buff.gd`**：同上（若需统一）
- **`test/scripts/buff/test_buff_system.gd`**：`test_overlord_auto_activate` 改为真正测试"注册第4个同族 buff 后霸主自动注册"的完整流程
- **`test/scripts/buff/test_swarm_buffs.gd`**：补充 swarm_call 在 `pre_enemy_turn` 时序下 pending 设置与消耗的测试
