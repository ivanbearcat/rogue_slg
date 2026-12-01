# Tasks: fix-settlement-run-totals

## 1. Current 毛收入累计器（current.gd）

- [x] 1.1 新增 run 级字段：`_run_coins_earned` / `_run_score_earned`（含公开读法）与 `_pre_move_score_earned`，附"成对修改纪律"式注释指向 save-system 毛收入规格；验证：脚本解析无错误（headless 启动无 parse error）
- [x] 1.2 `total_score` setter 内累计正增量：`v > _total_score` 时 `_run_score_earned += v - _total_score`（clamp 逻辑保持在前）；验证：headless 手工脚本注入 `Current.total_score += 100` 后 `_run_score_earned == 100`，注入减分后累计器不变
- [x] 1.3 `total_coins` setter 内同法累计 `_run_coins_earned`；验证：注入 `total_coins += 10` 累计器 +10；`total_coins = total_coins` 自刷新惯用法增量为 0；花销 `-=` 不减累计器
- [x] 1.4 起始金币算入口径确认：`game_manager.gd:353` 的 `Current.total_coins = 15` 经 setter 天然计入；验证：新开局后 `_run_coins_earned == 15`

## 2. 撤回移动配对回滚（game_manager.gd）

- [x] 2.1 快照点 `:1359` 与 `pre_move_total_score` 同行赋值 `_run_score_earned` 快照到 `_pre_move_score_earned`；验证：移动触发位置 buff 加分后，快照值 = 移动前毛收入
- [x] 2.2 回滚点 `_on_undo_move_button_pressed`（`:1595`）直写恢复 `_run_score_earned = _pre_move_score_earned`；验证：headless 撤回流程后累计器回到移动前值，再撤回/重移循环（undo-move 规格多次撤回场景）数值不漂移

## 3. 存档三件套补键（current.gd，含读档归 0 bug 修复）

- [x] 3.1 `reset_run_state()` 清零 4 个新字段（`_run_coins_earned`、`_run_score_earned`、`_pre_move_score_earned`，与 `pre_move_total_score` 同点）；验证：再玩一次 → 选人 → 新开局，累计器从 0 起算
- [x] 3.2 `export_run_state()` 增 4 键：`total_coins`（修读档归 0 bug）、`run_coins_earned`、`run_score_earned`、`pre_move_score_earned`；验证：`SaveManager.capture()` 快照含 4 键且值正确
- [x] 3.3 `apply_run_state()` 对应灌入（`int(data.get(key, 默认))` 直写 `_` 前缀，零 setter 触发）；验证：headless 快照 → 灌入往返值相等（save_codec/save_flow 既有模式），且灌入后累计器未被二次累计
- [x] 3.4 确认不 bump `SAVE_VERSION`：旧档（无 4 键）读入取默认值不判坏档；验证：手工删除快照 4 键后 `read_save_data()` 正常返回

## 4. 结算画面取数（end_settlement_ui.gd）

- [x] 4.1 `_on_run_end` 快照字典 `coins` / `total_score` 改读 `_run_coins_earned` / `_run_score_earned`（节点、动效、`max_once_score` 行不动）；验证：`test/scripts/end_settlement/flow_probe.tscn` headless 运行，胜利态总得分非 0
- [x] 4.2 失败路径抽查：HP 归零结算的总金币 = 本局毛收入（含已花部分）、总得分 = 全程累计（非最后一关分）；验证：flow_probe / 手工跑一局败局核对

## 5. 测试与回归

- [x] 5.1 `save_flow_test.gd` 补断言：快照含 `total_coins` 与 3 个新累计字段、读档后与保存点等价（补上现有测试漏掉的余额项）；验证：headless 运行 `test/scripts/save/save_flow_test.tscn` 全绿
- [x] 5.2 既有回归：`save_codec_test.tscn`、`save_close_test.tscn`、`undo-move` 相关测试全绿；验证：headless 逐一运行，退出码 0
- [x] 5.3 手工冒烟：开新局拿金币 → 花钱 → 存档退出 → 继续读档余额正确 → 打完一局看结算三个数字口径正确（毛收入/单次最高/毛收入）；验证：实跑记录与规格场景一致
