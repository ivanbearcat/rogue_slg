## Context

Buff 系统采用 5 时序 × 4 生命周期的数据驱动管线架构（`buff_system.gd`）。7 个问题中有 2 个是架构级根因：

1. **累积值陈旧读取**：`do_buff()` 内 local 变量 `family_accumulation` 在函数结束时才存入 `_last_family_accumulation`，导致同一次 `do_buff` 调用中后执行的霸主读到的总是上一轮的累积值。
2. **霸主管线硬编码**：所有霸主在 `_set_buff()` line 766 被硬编码注册到 `post_attack/ALWAYS`，但 evolution_overlord 的"每回合"语义要求在非攻击回合也触发。

其余 5 个问题是单个 buff 脚本的逻辑错误或视觉反馈缺失。

## Goals / Non-Goals

**Goals:**
- 修复累积值陈旧读取，使霸主在同一 `do_buff` 调用中能读到当前轮实时累积
- 修复 evolution_overlord 时序，使其在非攻击回合也能触发
- 修复 vigor_sprint 的 HP 联动，使移动力加减随 HP 变化实时更新
- 修复 curse_burner 的 debuff 检测，使其正确计数 debuff 数量
- 删除 desperation_overlord 的 +8%/debuff 计分逻辑
- 修复 war_supply 商店购买后回血链路
- 为 scorched_earth 加分时添加 buff 图标闪烁

**Non-Goals:**
- 不重构 buff 管线架构本身（5 时序 × 4 生命周期结构保留）
- 不修改其他家族霸主的效果逻辑（swarm/coin/resonance/vitality/swift）
- 不修改 buff.json 中非 evolution_overlord 的 buff_type 字段
- 不增加新的 buff 或新的时序类型

## Decisions

### 决策 1：HP 变化事件机制（#1 vigor_sprint）

**选择**：在 `current.gd` 的 `player_hp` setter 中通过 `EventBus` 发射 `hp_changed` 事件，vigor_sprint 订阅该事件并调用 `process_buff()`。

**理由**：
- `current.gd` 已有 `player_hp` setter（line 157 附近），只需增加一行事件发射
- `EventBus` 已是项目标准的事件总线，vigor_sprint 在 `set_buff()` 中订阅、`clear_buff()` 中取消订阅即可
- 替代方案（在所有 HP 变化点手动调用 vigor_sprint.process_buff()）分散且易遗漏

**替代方案考虑**：
- 轮询检查：在 `_process()` 中每帧检查 HP — 浪费性能，不采用
- 直接在 setter 中调用 buff 方法：破坏 Current 的单一职责，不采用

### 决策 2：累积追踪重构（#5 hunt_overlord）

**选择**：将 `do_buff()` 中的 local `family_accumulation` 提升为成员变量 `_current_family_accumulation`，在 `do_buff()` 开始时清空，`_track_family_contribution()` 写入它，`get_family_accumulation()` 读它（而非读 `_last_family_accumulation`）。

**理由**：
- 改动最小：只需将 local→成员变量，修改 `get_family_accumulation` 的读取源
- `_last_family_accumulation` 保留用于跨轮查询（如调试面板），不再作为霸主读取源

**数据流变更**：
```
Before:
  do_buff() 开始 → local family_accumulation = {}
  各 buff 执行 → _track_family_contribution 写入 local
  霸主执行 → get_family_accumulation 读 _last_family_accumulation (上一轮!)
  do_buff() 结束 → _last_family_accumulation = local.duplicate()

After:
  do_buff() 开始 → _current_family_accumulation = {}
  各 buff 执行 → _track_family_contribution 写入 _current_family_accumulation
  霸主执行 → get_family_accumulation 读 _current_family_accumulation (当前轮!)
  do_buff() 结束 → _last_family_accumulation = _current_family_accumulation.duplicate()
```

### 决策 3：evolution_overlord 时序（#6）

**选择**：将 evolution_overlord 的 `buff.json` 中 `buff_type` 从 `post_attack_buff` 改为 `pre_hero_turn_buff`，并修改 `_set_buff()` 的霸主自动注册逻辑，从硬编码 `set_post_attack_buff` 改为读取 `overlord_row["buff_type"]` 动态调用。

**理由**：
- 数据驱动：buff_type 字段已存在于 buff.json 中，只需让注册逻辑尊重它
- 影响面可控：其他 7 个霸主的 buff_type 仍为 `post_attack_buff`，行为不变
- evolution_overlord 的效果是 +1 基础分 / +1% 倍率（持久属性变更），在回合开始时触发确保本回合攻击即生效

**替代方案考虑**：
- 注册到两个时序（post_attack + pre_hero_turn）：复杂度高，且 post_attack 触发后属性叠加会导致同回合双重加成，不采用
- 在 game_manager 的回合结束逻辑中手动调用：破坏管线封装，不采用

### 决策 4：debuff 检测统一（#2 curse_burner）

**选择**：将 curse_burner 的 debuff 检测改为遍历 `game_manager.debuff_container.get_children()` 计数有 `debuff_meta` 元数据的节点，与 desperation_overlord 的 `_get_debuff_count()` 逻辑一致。

**理由**：
- 已有经过验证的参考实现（desperation_overlord）
- `debuff_container` 是 debuff 的权威来源，`public_lock_array` 是行为锁不是 debuff 列表

### 决策 5：war_supply 运行时排查（#4）

**选择**：在 `_apply_war_supply_heal()` 中增加 `print` 日志（`is_buff_registered` 返回值、`potion_count`/`potion_max` 当前值），运行时确认根因后修复。

**可能根因**：
- `potion_count` 已达 `potion_max`（clamp 后不增加）— 需确认用户是否满血瓶
- 血瓶 UI 未刷新（potion_count setter 触发了 `_update_potion_label` 但界面未重绘）
- 如果以上均排除，则代码逻辑确实正确，问题在别处

### 决策 6：scorched_earth 加分闪烁（#7）

**选择**：在 `skill_system.gd` line 120-126 的破釜沉舟加分代码块中，通过 `BuffSystem.get_buff_instance("scorched_earth")` 获取 buff 实例，调用 `EffectManager.buff_pop_effect(buff.buff_texture)`。

**理由**：
- `get_buff_instance` 已存在于 `buff_system.gd`（line 142-148），可直接使用
- 加分逻辑在 skill_system 而非 buff 脚本中，无法直接访问 buff_texture，需通过 BuffSystem 查询

## Risks / Trade-offs

- **[累积追踪重构影响所有霸主]** → 改动 `get_family_accumulation` 读取源会影响所有依赖累积的霸主（hunt/desperation/resonance 等）。但 desperation 的累积逻辑即将删除（#3），resonance 使用独立的 `resonance_ramp` 机制不受影响。hunt 是主要受益者。风险可控，需回归测试。
- **[evolution_overlord 移到 pre_hero_turn 后失去 post_attack 的族内闪烁]** → evolution_overlord 原有的族内图标联动闪烁（line 30-33）在 pre_hero_turn 触发时仍会执行，但时机从攻击后变为回合开始。这是可接受的，因为属性变更应在回合开始时生效。
- **[HP 事件发射频率]** → player_hp setter 每次变化都会发射事件。在高频扣血场景（如多敌人同时攻击）可能触发多次 process_buff。但 vigor_sprint 的 process_buff 是幂等的（基于 _move_granted 标志），多次调用安全。
- **[war_supply 根因未确认]** → 如果运行时排查发现代码逻辑正确，可能只需修复 UI 刷新。需准备 fallback 方案。
