## Why

Buff 系统存在 7 个效果异常/bug，涵盖移动力判定失效、debuff 检测错误、霸主累积值陈旧读取、霸主管线错位、以及视觉反馈缺失。其中两个是架构级根因（`get_family_accumulation` 读上一轮陈旧值、所有霸主硬编码到 `post_attack` 管线），影响多个霸主 buff 的正确触发。这些问题导致玩家可见的 buff 效果与描述不符，严重影响游戏体验。

## What Changes

1. **旺盛疾跑 HP 联动**：`vigor_sprint_buff.gd` 的移动力加减判定从"仅 `pre_hero_turn` 执行一次"改为"每次玩家 HP 变化时重新判断"，通过订阅 HP 变化事件实现。
2. **诅咒焚烧 debuff 检测修复**：`curse_burner_buff.gd` 的 debuff 计数从遍历 `public_lock_array` 匹配字符串模式改为遍历 `game_manager.debuff_container` 计数实际 debuff 节点（与 `desperation_overlord_buff.gd` 的 `_get_debuff_count()` 一致）。
3. **绝境霸主效果重构**：删除 `desperation_overlord_buff.gd` 的 `process_buff()` 中"每有1个debuff绝境系得分额外+8%"逻辑，仅保留 `set_buff()` 中的全局免死授予（family≥4 时由 auto_activate 自动触发注册）。
4. **战场补给回血修复**：排查 `_apply_war_supply_heal()` 在商店购买 buff 后未生效的根因（代码逻辑链路看起来正确，需运行时确认），修复后确保购买 buff 即获得血瓶。
5. **猎杀霸主累积值修复**：**BREAKING** 修复 `buff_system.gd` 的 `get_family_accumulation()` 陈旧读取问题——将 `do_buff()` 中的 local `family_accumulation` 改为成员变量 `_current_family_accumulation`，使霸主在同一 `do_buff` 调用中能读到当前轮的实时累积值。
6. **击杀强化（进化霸主）时序修复**：`evolution_overlord_buff.gd` 的"每回合"效果当前仅在 `post_attack` 触发（仅攻击回合生效）。增加在 `pre_hero_turn` 时序也触发的机制，使非攻击回合也能生效；并添加视觉反馈（浮动数字或特效）。
7. **破釜沉舟加分闪烁**：在 `skill_system.gd` 的破釜沉舟加分代码块中，通过 `BuffSystem.get_buff_instance("scorched_earth")` 获取 buff 实例，调用 `EffectManager.buff_pop_effect(buff.buff_texture)` 实现加分时的 buff 图标闪烁。

## Capabilities

### New Capabilities
- `buff-effect-fixes-v2`: 第二批 buff 效果修复，覆盖旺盛疾跑 HP 联动（#1）、诅咒焚烧 debuff 检测（#2）、战场补给回血（#4）三个无独立现有 spec 的 bug 修复。

### Modified Capabilities
- `buff-overlord`: 绝境霸主删除 +8%/debuff 计分逻辑（#3）；猎杀霸主修复累积值陈旧读取（#5）；进化霸主增加 pre_hero_turn 时序触发以满足"每回合"语义（#6）
- `scorched-earth-buff`: 破釜沉舟得分加成触发时增加 buff 图标闪烁效果（#7）

## Impact

- **`scripts/autoload/buff_system.gd`**：`do_buff()` 累积追踪机制重构（local→成员变量），`get_family_accumulation()` 读取源变更。影响所有依赖累积的霸主（hunt/desperation/resonance 等）。
- **`scripts/autoload/current.gd`**：`player_hp` setter 增加 HP 变化事件发射（供 vigor_sprint 订阅）。
- **`scripts/buff/vigor_sprint_buff.gd`**：订阅 HP 变化事件，每次变化调用 `process_buff()`。
- **`scripts/buff/curse_burner_buff.gd`**：debuff 检测逻辑重写。
- **`scripts/buff/desperation_overlord_buff.gd`**：`process_buff()` 清空计分逻辑。
- **`scripts/buff/evolution_overlord_buff.gd`**：增加 pre_hero_turn 时序触发路径。
- **`scripts/buff/scorched_earth_buff.gd`**：可能新增暴露 buff_texture 的辅助方法。
- **`scripts/skill_system.gd`**：破釜沉舟加分代码块增加 buff_pop_effect 调用。
- **`scripts/game_manager.gd`**：可能需要调整霸主注册逻辑以支持多时序注册；排查 war_supply 回血链路。
- **`openspec/specs/buff-overlord/spec.md`**：更新 desperation_overlord/hunt_overlord/evolution_overlord 需求。
- **`openspec/specs/scorched-earth-buff/spec.md`**：新增加分闪烁需求。
