# Proposal: fix-settlement-run-totals

## Why

游戏结束结算画面的"总金币"显示的是金币**余额**（花掉的不计，花光的玩家看到 0），"总得分"显示的是**最后一关**的关内分数（过关清零，通关胜利时因先清零再触发 `run_end` 恒为 0）。两个数字都不符合"本局历史获得过的总量"的语义。同时发现 `total_coins` 金币余额未纳入 run 存档（`export_run_state`/`apply_run_state` 均缺失），读档后金币余额归 0。

## What Changes

- `Current` 新增两个 run 级毛收入累计器：`run_coins_earned`（本局累计获得金币）、`run_score_earned`（本局累计获得分数）。
- 累计收口在 `total_score` / `total_coins` 两个 setter 内：正向增量计入毛收入，负向变化（花销、减分 debuff）不减毛收入。起始 15 金币经同一 setter 算入。
- 撤回移动的分数回滚（`pre_move_total_score`）增加配对快照 `pre_move_score_earned`，撤回时毛收入同步回滚，避免虚高。
- 存档三件套（`reset_run_state` / `export_run_state` / `apply_run_state`）补齐：新增两个累计器、`pre_move_score_earned`，并**顺带补上缺失的 `total_coins`**（修读档归 0 bug）。加键走 `data.get(key, 默认)`，旧档兼容，无需 bump 存档版本。
- 结算画面 `_on_run_end` 快照的"总金币"与"总得分"改读两个累计器。
- 测试：`save_flow_test` 补 `total_coins` 与新增字段的存读等价断言。

## Capabilities

### New Capabilities

（无）

### Modified Capabilities

- `end-settlement-ui`：现行需求"总金币与总得分取战局结束时点的当前值"变更为"总金币取本局累计获得金币（毛收入），总得分取本局累计获得分数（毛收入）"。
- `save-system`：读档重建战局的 run 级状态清单补入金币余额与两个毛收入累计器（现行为：金币余额不入档，读档后归 0——bug 修复）。
- `undo-move`：撤回移动的回滚语义扩展——回滚 `pre_move_total_score` 的同时配对回滚 `pre_move_score_earned`（毛收入累计器随撤回同步回退）。

## Impact

- **代码**：`scripts/autoload/current.gd`（累计器与 setter 收口、存档三件套）、`scripts/game_manager.gd`（撤回快照/回滚配对两处）、`scripts/end_settlement_ui.gd`（快照取数）、`test/scripts/save/save_flow_test.gd`（断言）。
- **存档**：快照新增 3 个键（`total_coins`、`run_coins_earned`、`run_score_earned`）+ 1 个配对键（`pre_move_score_earned`）；旧档读入取默认值，不失效。
- **遥测**：不改（`telemetry-jsonl` 现有 `run_end` 字段保持不变；生涯累计是将来独立 change）。
