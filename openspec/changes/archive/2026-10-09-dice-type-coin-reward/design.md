# Design: 骰型等级金币奖励

## Context

结算第三行当前基于 `Current.highest_dice_num`（从未被追加、恒为 1）计算 `highest_dice_add_coin = highest_dice_num - 1`，永远显示 0。"骰型"的具体命门数据在每次攻击结算时由 `ScoringAlgorithm.count_total_score() / count_highest_score()` 返回：`[总分, 骰型名数组, 每骰型骰子数数组, 参与骰子信息数组]`。骰型等级定义已由规格 `dice-type-level-display` 固化（按骰型骰子数定级，6+ 封顶 lv5），等级→金币映射为 lv1=0、lv2=1、lv3=2、lv4=4、lv5=8。

## Goals / Non-Goals

**Goals:**
- 在骰型被结算打出的单一路径上累计本关金币奖励。
- 过关结算第三行替换为"骰型等级奖励"，数值滚动显示并入总计、加给玩家。
- 命名清理：`highest_dice_add_coin` / `Current.highest_dice_num` 全部按新语义重命名或移除，不留死字段。

**Non-Goals:**
- 不改 `dice-type-level-display` 的等级定义与显示逻辑。
- 不调整回合固定金币（行1）、剩余 HP 金币（行2）的逻辑。
- 不做金币经济数值整体重平衡（每关收益略升属设计意图）。

## Decisions

- **累计放在 skill_system 的骰型结算公共汇聚点，而不是 ScoringAlgorithm 内部。**
  ScoringAlgorithm 保持纯函数（无副作用，遥测/buff 测试均依赖其可预测性），skill_system 在拿到 `dice_type_point` 后调用一个小助手按 `[1]`（骰型名）与 `[2]`（骰子数）累加。实施核对后修正：所有攻击（含远程技能）的唯一真实结算路径是 `skill_attack()`；原设想"4 个调用点"中的 `_show_soldier_skill_1/2_attack` 为鼠标悬浮预览（每次进格重算，挂累计会悬浮刷金币）、`_show_soldier_skill_3_attack_bak` 为未使用遗留函数，故仅在 `skill_attack()` 汇聚点调用助手，覆盖全部得分路径（经用户确认）。
  备选：在 ScoringAlgorithm 内累计——被否决，纯函数被破坏、测试 mock 复杂化。

- **等级映射放在 skill_system 现有骰型等级常量旁。**
  skill_system.gd 已有 `LEVEL_COLORS` 等骰型等级常量与 `_build_dice_type_bbcode` 中的 `clampi(dice_count - 1, 1, 5)` 定级函数，新增一张 `LEVEL_COINS = {1:0, 2:1, 3:2, 4:4, 5:8}` 与之并列，复用同一个等级换算，避免两处定义漂移。

- **累计字段挂在 Current（自动加载状态总线）。**
  新增 `Current.dice_type_add_coin`，在现有关卡重置处（原 `highest_dice_num` 清零的位置，`current.gd` 的初始重置函数 + `game_manager.gd` 开局清理）清零，与 `dropped_dice_count` 等字段同一生命周期， DONE。

- **命名迁移为一次性替换：**
  - `Current.highest_dice_num` → 删除（规格已无行为依赖）。
  - `highest_dice_add_coin`（game_manager 第3行局部变量）→ `dice_type_add_coin`。
  - `stage_clear` 遥测事件参数含义由 `[固定金币, HP金币, 最高子数金币]` → `[固定金币, HP金币, 骰型等级奖励]`；查找遥测中引用旧字段名生成明细的地方一并改名。

## Risks / Trade-offs

- [一次攻击多骰型都会累计，后期关卡金币收入整体上升] → 明确为设计意图（spec 已固化）；若后续失衡再调 `LEVEL_COINS` 表。
- [4 个骰型结算调用点漏改 1 个会导致"覆盖所有路径"回归] → 结算路径统一在拿到 `dice_type_point` 后立即调助手，收口到一处；测试覆盖各路径至少各打出一个 lv2+ 骰型的场景。
- [遥测事件参数语义变更会和历史 JSONL 数据不可比] → 遥测明细字段名同步改名，历史数据按旧行为理解（旧值本来恒 0，无分析价值）。

## Open Questions

无。
