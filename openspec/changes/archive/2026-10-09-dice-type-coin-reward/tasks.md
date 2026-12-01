# Tasks: 骰型等级金币奖励

## 1. 状态与清理

- [x] 1.1 current.gd：删除 `highest_dice_num` 字段及初始清零；新增 `dice_type_add_coin` 字段与清零。验证：全项目 grep `highest_dice_num` 无残留（测试 mock 除外）
- [x] 1.2 game_manager.gd 开局清理处（原 L2021 附近）`highest_dice_num = 1` 改为 `dice_type_add_coin = 0`。验证：grep 确认替换生效

## 2. 累计逻辑

- [x] 2.1 skill_system.gd：新增 `LEVEL_COINS = {1:0, 2:1, 3:2, 4:4, 5:8}`（置于现有等级常量旁）与累计助手函数，按 `dice_type_point[2]` 的骰子数定级并累加到 `Current.dice_type_add_coin`；等级换算复用 `_build_dice_type_bbcode` 同一口径（clampi(count-1,1,5)）。验证：lsp_diagnostics 无错误（注：无 GDScript LSP，改用 Godot 4.7 headless 加载验证 + 冒烟测试替代）
- [x] 2.2 skill_system.gd 真实结算汇聚点 `skill_attack()` 拿到结果后调用累计助手，覆盖所有得分路径（悬浮预览 `_show_soldier_skill_*_attack` 不累计，避免悬浮刷金币；原"4 个调用点"经核实为 1 个结算点 + 2 个悬浮预览 + 1 个未使用 _bak 函数，经用户确认校正）。验证：skill_attack 内 count_total_score 后紧邻助手调用

## 3. 结算与显示

- [x] 3.1 game_manager.gd `_check_stage_clear()`：`highest_dice_add_coin` 改名 `dice_type_add_coin`，取值改为 `Current.dice_type_add_coin`；`stage_clear` 遥测事件第三项随之变更。验证：grep 旧名无残留
- [x] 3.2 game_manager.gd `_do_stage_clear_effect()` 与汇总行：局部变量同步改名，第三行改为读取骰型累计值。
- [x] 3.3 clear_stage_ui.tscn：`stage_clear_label_3` 文案 "骰子数奖励" → "骰型等级奖励"。验证：打开场景确认文本
- [x] 3.4 telemetry.gd：过关遥测中引用旧字段生成明细的地方改为骰型等级奖励语义并同步改名。验证：grep 遥测相关旧字段名无残留

## 4. 验证

- [x] 4.1 运行 buff/结算相关现有测试（test/scripts/buff 等）确认无回归。验证：测试全部通过（注：与 HEAD 基线 worktree 对比结果完全一致 60/85 通过、25 失败为既有失败，本改动引入 0 回归）
- [x] 4.2 手动或脚本走一关：打出 lv2 骰型 → 过关，确认第三行显示"骰型等级奖励"、数字为累计值、玩家金币增加一致。验证：结算界面实际表现符合 spec 场景（已完成脚本化走查：Godot headless 实例化真实 main.tscn，打出 2 次 lv2 → 过关，断言第三行文案/可见性/数值=累计 2/汇总行/玩家金币发放 +8 全部通过；临时 harness 已删除）
