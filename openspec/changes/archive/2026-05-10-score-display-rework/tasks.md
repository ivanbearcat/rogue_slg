## 1. 热力条确切数字改造

- [x] 1.1 修改 `skill_system.gd` 的 `_show_dice_panel()` 函数：移除区间映射逻辑，改为直接显示确切分数（`score_bar_label.text = str(score)`），热力条格数改为对数映射（`clampi(ceil(log(score)/log(1.5)), 0, 8)`）
- [x] 1.2 修改 `_reset_dice_panel()` 函数：确保分数为0时热力条格数为0、标签为空

## 2. 骰型倍率 Hover 表

- [x] 2.1 在 `skill_system.gd` 的 `_setup_multiplier_table()` 中动态创建 `multiplier_table` 面板节点（PanelContainer），作为 `score_panal` 的兄弟节点，定位在面板右侧，默认 `visible = false`
- [x] 2.2 在 `_setup_multiplier_table()` 中创建 MarginContainer + GridContainer（7列×7行），Label 子节点由 `_fill_multiplier_table()` 动态创建
- [x] 2.3 在 `skill_system.gd` 中新增 `_fill_multiplier_table()` 函数，从 `Current.dice_multiplier_dict` 读取数据填充表格，并高亮当前骰子数量对应的行
- [x] 2.4 在 `skill_system.gd` 中新增 `_on_score_panal_mouse_entered()` 和 `_on_score_panal_mouse_exited()` 函数，实现 hover 显示/隐藏逻辑（含0.15秒延迟防闪烁）
- [x] 2.5 在 `skill_system.gd` 中新增 `_on_multiplier_table_mouse_exited()` 函数，处理从倍率表移出时的隐藏逻辑
- [x] 2.6 在 `_show_dice_panel()` 中更新 `_current_dice_count`（取 `dice_type_point[2].max()`），在 `_reset_dice_panel()` 中重置为2
- [x] 2.7 在 `_setup_multiplier_table()` 中设置 `score_panal.mouse_filter = MOUSE_FILTER_STOP`，确保能接收鼠标事件

## 3. 验证

- [ ] 3.1 运行游戏确认热力条显示确切分数而非区间标签
- [ ] 3.2 确认热力条格数与分数的对数映射关系正确
- [ ] 3.3 确认 hover 骰型面板时倍率表正确弹出，移出时正确隐藏
- [ ] 3.4 确认倍率表数据与 `dice_multiplier.json` 一致
- [ ] 3.5 确认当前骰子数量的行在倍率表中正确高亮
