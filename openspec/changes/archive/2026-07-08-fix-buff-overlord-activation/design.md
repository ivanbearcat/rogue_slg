## Context

### 时序架构

游戏回合流程中，buff 在 5 个时序点被处理（`buff_system.gd` 的 `TIMINGS` 常量）：

```
skill_attack():
  ① skill_system.skill_attack()
     └─ do_post_attack_buff          ← 霸主应在此执行（once_total_score 有值）
  ② do_pre_enemy_turn_buff          ← swarm_call 应在此执行（史莱姆生成前）
  ③ once_total_score = 0            ← 清零
  ④ _turn_process()
     ├─ 消耗 swarm_call_pending     ← 读取 pending，调整 slime_create_num
     └─ _create_slime()             ← 生成史莱姆
  ⑤ do_pre_hero_turn_buff           ← swarm_call 当前错误地在此执行
```

### 霸主 buff 的设计意图

7 个霸主 buff 全部配置为 `auto_activate: true` + `buff_type: "post_attack_buff"`，设计意图是：
- **不进入商店**：被 `_shop_pool` 过滤排除（`game_manager.gd:1679`）✅
- **不创建图标**：`set_buff()` 为 `pass`，无 `buff_texture` ✅（设计如此）
- **同族≥4时自动激活**：自动注册到 pipeline，`process_buff()` 被调用 ❌（缺失此逻辑）

### 现状调用链

```
game_manager._set_buff(buff_row):           ← 购买普通 buff
  ① buff = load(buff_row["buff_res"]).new(buff_row, self)
  ② BuffSystem.callv("set_" + buff_row["buff_type"], [buff, ALWAYS])
     └─ buff.set_buff()                     ← 普通 buff 创建图标
  ③ (结束，无后续同族检查)                   ← 缺失！霸主永远不会被注册
```

## Goals / Non-Goals

**Goals:**
- 实现"同族≥4时自动注册霸主 buff"的缺失逻辑，影响全部 7 个霸主
- 修正 `swarm_call` 时序，使 `< 3` 条件在史莱姆生成前被检测
- 霸主触发时同族图标联动闪烁，提供视觉反馈
- 霸主 `set_buff()` 被调用，修复绝境霸主免死等初始化逻辑

**Non-Goals:**
- 不改霸主 buff 的效果数值（+3%/只、+8%/debuff 等保持现有代码逻辑）
- 不改霸主 buff 不创建图标的设计（`set_buff()` 保持 `pass` 或仅做初始化逻辑）
- 不改 `once_total_score` 的清零时机（保持在 `game_manager.skill_attack()` 中 `_apply_score_heal()` 之后清零）
- 不改霸主的 `buff_type` 时序分配（保持全部为 `post_attack_buff`）
- 不实现霸主 buff 的 tooltip/hover 行为（霸主无图标，无需 tooltip）
- 不改 vitality_overlord 在 `_check_stage_clear()` 中的手动检查（该路径绕过 pipeline 但功能正确，保留为 fallback）

## Decisions

### 决策 1：霸主自动注册放在 `_set_buff()` 末尾，而非 `do_buff()` 中

**选择**：在 `game_manager._set_buff()` 注册完普通 buff 后，立即检查同族数量，若达到 4 则注册霸主。

**理由**：
- 购买是同族数量增长的唯一途径（霸主被排除出商店），因此在购买点检查最自然
- `do_buff()` 是高频调用点（每次攻击/回合都执行），在其中做注册检查会增加每帧开销
- 购买时注册后，霸主即刻进入 pipeline，下次 `do_post_attack_buff` 就能触发

**备选（否决）**：在 `BuffSystem.do_buff()` 末尾检查同族并注册霸主 —— 否决因高频开销，且 `do_buff` 是 `await` 函数，在其中加载资源（`load()`）不合适。

### 决策 2：同族计数不含霸主自身

**选择**：`get_family_count(family)` 返回值在霸主注册前自然不含霸主（霸主还没进 pipeline）。检查 `count >= 4` 时，4 个全都是普通 buff。霸主注册后，count 变为 5（含霸主），但不会再次触发注册（用 `is_buff_registered` 去重）。

**理由**：简单自然，无需特殊处理"排除霸主"的计数逻辑。霸主注册后 `get_family_count` 包含霸主自身，而霸主的 `process_buff` 中 `< 4` 检查也自然满足（5 ≥ 4）。

### 决策 3：用 `is_buff_registered` 去重，而非跟踪同族数量变化

**选择**：注册霸主前先 `BuffSystem.is_buff_registered(buff_id)` 检查是否已注册，已注册则跳过。

**理由**：比"记录上次同族数量，比较变化"简单且鲁棒。即使多次购买同族 buff（从 4 到 5、6），`is_buff_registered` 保证霸主只注册一次。

**备选（否决）**：跟踪 `_last_family_count` 字典，比较 3→4 变化 —— 否决因引入额外状态管理，且在关卡清理（`clear_stage_buff`）后需重置，增加复杂度。

### 决策 4：swarm_call 改为 `pre_enemy_turn_buff` 时序

**选择**：将 `buff.json` 中 `swarm_call` 的 `buff_type` 从 `"pre_hero_turn_buff"` 改为 `"pre_enemy_turn_buff"`。

**理由**：`pre_enemy_turn` 在 `_turn_process()` **之前**执行（`game_manager.skill_attack()` 第 1131 行 → 第 1167 行）。攻击后史莱姆被击杀，此时检测 `< 3` 符合"攻击后检测残敌"的语义。设置的 pending 在紧接的 `_turn_process` 中被消耗，本回合即多生成 1 只。

**备选（否决）**：改为 `post_attack_buff` —— 否决因 `post_attack` 在 `skill_system.skill_attack()` 内部触发（第 142 行），此时 `once_total_score` 刚设置，但史莱姆击杀动画可能未完成，`all_enemy_array` 状态不确定。`pre_enemy_turn` 在攻击完全结算后执行，状态更可靠。

### 决策 5：同族闪烁不逐个 await

**选择**：霸主 `process_buff()` 中遍历同族 `buff_texture`，对每个调用 `EffectManager.buff_pop_effect(texture)` 但**不 await**，让 tween 并行执行。

**理由**：`buff_pop_effect` 内部创建独立 tween，不 await 则并行运行，所有图标同时闪烁，视觉效果更好。逐个 await 会导致闪烁错峰，不像"联动触发"。

**备选（否决）**：收集所有 texture 后批量创建一个 tween 的 `parallel()` 链 —— 否决因 `buff_pop_effect` 已封装好单次闪烁逻辑，复用更简单。

### 决策 6：闪烁逻辑放在霸主 buff 自身，而非 BuffSystem 统一处理

**选择**：各霸主 buff 的 `process_buff()` 中，在 `bonus > 0` 分支内自行调用同族闪烁。

**理由**：
- 闪烁只在霸主实际加分时触发，各霸主的触发条件不同（swarm 看 slime_count，resonance 看 ramp，desperation 看 debuff_count），统一处理需传入触发信号，不如各自处理直接
- `EffectManager.buff_pop_effect` 已有现成实现，调用简单

**备选（否决）**：在 `BuffSystem.do_buff()` 末尾统一检测霸主是否触发并闪烁 —— 否决因需跨 buff 传递"是否触发"状态，增加管线复杂度。

## Risks / Trade-offs

- **[同族计数包含霸主自身]** 霸主注册后 `get_family_count` 返回 5（含霸主），其他 buff 的 tooltip 中 family count 显示会 +1。→ **Mitigation**: `tooltip_formatter.gd` 的 overlord 进度显示已处理 `≥4` 的情况（显示"已激活"），count 从 4 变 5 不影响"已激活"状态显示；若需精确显示，可在计数时排除 `auto_activate` buff，但当前无需

- **[关卡清理后霸主未清理]** `clear_stage_buff()` 清理 STAGE 生命周期 buff，霸主注册为 ALWAYS，不受关卡清理影响。若下一关同族不足 4，霸主仍留在 pipeline 中，`process_buff` 的 `< 4` 检查会跳过。→ **Mitigation**: 霸主 `process_buff` 已有 `get_family_count < 4` 的 early return，留在 pipeline 中无副作用；ALWAYS 生命周期本就跨关卡，符合设计

- **[swarm_call set_buff 购买时检查]** `set_buff()` 中 `all_enemy_array.size() < 3` 的检查在购买时执行，若购买时 ≥3 则不设 pending，但 `process_buff` 改为 `pre_enemy_turn` 后会在攻击后正确检测并设 pending。→ **Mitigation**: `set_buff()` 的立即 pending 是"购买即生效"的快捷路径，`process_buff` 是持续触发逻辑，两者互补，不冲突

- **[绝境霸主免死首次注册]** `desperation_overlord.set_buff()` 设置 `has_death_immunity = true`，此前从未被调用。修复后首次注册即设置，可能影响游戏平衡（突然获得免死）。→ **Mitigation**: 这是设计意图（绝境系≥4时应获得免死），此前是 bug 导致未生效，修复即恢复设计

- **[vitality_overlord 双路径]** `_check_stage_clear()` 手动检查 `get_family_count("vitality") >= 4`，修复后 `vitality_overlord.process_buff()` 也会执行（但它的 `process_buff` 是 `pass` 或空逻辑）。→ **Mitigation**: `vitality_overlord_buff.gd` 的 `process_buff` 若无实际逻辑则无副作用；手动检查路径保留为 fallback

## Migration Plan

无数据迁移。改动为：
1. `buff.json` 1 行值变更
2. `game_manager._set_buff()` 追加约 15-20 行
3. `buff_system.gd` 追加 1 个方法约 8 行
4. 各霸主 buff `process_buff()` 追加闪烁逻辑各约 5-8 行

回滚策略：还原上述文件即可，无残留状态（霸主注册到 pipeline 后随 `clear_stage_buff` / `clear_elite_buff` 自然清理或留在 ALWAYS 中无副作用）。

## Open Questions

- **闪烁是否应用于全部 7 个霸主？** 当前 Bug 3 用户只提到潮涌系。建议统一应用于全部霸主以保持一致性，但可分阶段实现（先 swarm_overlord 验证，再推广）。若用户只想潮涌系，则只改 `swarm_overlord_buff.gd`。
- **`set_buff()` 的立即 pending 逻辑是否保留？** `swarm_call` 改为 `pre_enemy_turn` 后，`process_buff` 已能正确触发。`set_buff()` 中的立即 pending 是"购买即下回合生效"的快捷路径，建议保留（不影响 `process_buff` 的持续逻辑），但需确认购买时 `< 3` 的检测是否有实际场景。
