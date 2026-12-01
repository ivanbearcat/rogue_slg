## 1. 重构 `_create_slime()` 为并行生成

- [x] 1.1 修改 `_create_slime()` 函数：将串行 `for enemy in _slime_create_array` 循环中的 `add_child` + `await _roll_dice` 改为两阶段：第一阶段批量 `add_child` 并跳过无效/重叠节点，第二阶段统一触发骰子动画
- [x] 1.2 在批量 `add_child` 后添加 `await get_tree().process_frame` 确保所有节点注册到 `Current.all_enemy_array`
- [x] 1.3 实现并行骰子动画：循环触发所有已注册史莱姆的 `dice.play("roll")` 和 `animated_sprite_2d.play("roll")`，然后 `await Tools.time_sleep(1)` 统一等待，最后批量 `dice.stop()` + `set_frame_and_progress(dice_point.pick_random(), 0)` + `animated_sprite_2d.play("idle")`
- [x] 1.4 在 `_create_slime()` 开头统一设置 `turn_button.disabled = true`，在动画结束后统一设置 `turn_button.disabled = false`（移除原来在 `_roll_dice` 中的逐个切换）

## 2. 验证与回归测试

- [x] 2.1 运行游戏，验证前3回合（3个史莱姆）是否同时出现且骰子同时掷出 — 游戏运行无报错，日志显示 _slime_create_array.size=3 正常处理
- [ ] 2.2 验证后期回合（8-10回合，6个史莱姆）是否同时出现 — 需手动测试到后期回合
- [ ] 2.3 验证出生锁定（颜色锁定、点数锁定）buff 在并行生成模式下仍正常工作 — 需手动测试带buff的回合
- [ ] 2.4 验证 `_apply_point_lock()` 在并行生成后正确修改骰子帧 — 需手动测试带点数锁定buff的回合
- [x] 2.5 验证回合按钮在生成期间保持禁用、生成结束后恢复可用 — 代码逻辑确认：开头 disabled=true，结尾 disabled=false
- [x] 2.6 验证无效节点和重叠位置节点被正确跳过和释放 — 代码逻辑确认：保留了原有的 is_instance_valid 和重叠位置检查
- [x] 2.7 验证 warning 标记在生成开始时被正确清除 — 代码逻辑确认：保留了 grids_array warning.visible = false 循环
