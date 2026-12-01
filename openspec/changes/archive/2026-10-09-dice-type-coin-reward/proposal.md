## Why

过关结算界面第三行的"骰子数奖励"基于 `Current.highest_dice_num` 计算，但该字段全项目从未被累加（恒为初始值 1），导致该奖励永远为 0，是死功能。将其替换为有实际游戏意义的骰型等级金币奖励，让玩家通过打出更高级的骰型获得更多金币收益。

## What Changes

- 过关结算界面第三行奖励由"骰子数奖励（永远 0）"替换为**骰型等级奖励**：
  - 本关卡内每次打出骰型，按该骰型等级（由构成骰型的骰子数量决定，规格同 `dice-type-level-display`：2 骰=lv1、3 骰=lv2、4 骰=lv3、5 骰=lv4、6 骰+=lv5）累计金币：lv1=0、lv2=1、lv3=2、lv4=4、lv5=8。
  - 覆盖**所有得分路径**（主动攻击、格子结算、count_highest_score 等全部计骰型的结算）。
  - 累计值在关卡开始时清零，过关结算时一次性加给玩家，并在第三行滚动显示。
- 结算界面第三行文案由"骰子数奖励"改为"骰型等级奖励"（`clear_stage_ui.tscn`）。
- **命名修正**：`highest_dice_add_coin` 相关变量名/遥测数据改为骰型等级奖励语义（如 `dice_type_add_coin`）；废弃的 `Current.highest_dice_num` 字段及其清零逻辑一并移除。
- 遥测 `stage_clear` 事件第三项含义随之变更。

## Capabilities

### New Capabilities
- `dice-type-coin-reward`: 过关结算的骰型等级金币奖励——按每次打出骰型的等级累计金币，过关时结算给玩家。

### Modified Capabilities
<!-- 无：骰型等级显示规格（dice-type-level-display）不受影响，仅复用其等级定义。 -->

## Impact

- `scripts/game_manager.gd`：`_check_stage_clear()`、`_do_stage_clear_effect()`（行3数值来源替换）、关卡重置处移除 `highest_dice_num` 清零。
- `scripts/autoload/current.gd`：新增 `dice_type_add_coin` 累计字段与清零；移除 `highest_dice_num`。
- `scripts/skill_system.gd`：骰型结算公共路径处按等级累计奖励。
- `scenes/clear_stage_ui.tscn`：行3 label 文案改为"骰型等级奖励"。
- `scripts/autoload/telemetry.gd`：`stage_clear` 事件第三项语义同步更新。
- 宏观测算总额变化：一次打出 6 骰同顺可从最多 +5 变为 +8，后期每关金币收入上升，可能轻微影响金币经济平衡（可接受，属设计意图）。
