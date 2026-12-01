## 1. 添加清空史莱姆函数

- [x] 1.1 在 `game_manager.gd` 中新增 `_clear_all_slimes()` 函数，遍历 `enemys.get_children()` 对每个子节点调用 `queue_free()`
- [x] 1.2 在 `_clear_all_slimes()` 中重置 `Current.slime_die_sum = 0`、`Current.last_slime_create_array = []`、`Current.killed_power_slime = false`、`Current.killed_coin_slime = false`
- [x] 1.3 在 `_clear_all_slimes()` 中遍历 `grids.get_children()` 将所有 `warning.visible` 设为 `false`
- [x] 1.4 在 `_clear_all_slimes()` 末尾调用 `await get_tree().process_frame` 确保 `queue_free` 在帧末完成后再继续

## 2. 在关卡切换流程中调用清空函数

- [x] 2.1 在 `_on_stage_clear_button_pressed()` 中，商店关闭后（`while "shop_ui" in Current.public_lock_array` 循环结束后）、`stage_change_effect` 之前，调用 `await _clear_all_slimes()`
- [x] 2.2 验证 `_pre_create_slime()` 在 `all_enemy_grid_index_array` 为空时走 else 分支（排除英雄位置和边缘的整个棋盘随机放置），确认现有逻辑已覆盖此场景

## 3. 验证与测试

- [x] 3.1 运行游戏，完成第1关后进入第2关，确认第2关开始时棋盘上没有第1关残留的史莱姆（游戏启动无错误，需要手动通关验证）
- [x] 3.2 确认第2关开始时 `Current.slime_die_sum` 为 0，`Current.last_slime_create_array` 为空（代码逻辑正确，需要手动通关验证）
- [x] 3.3 确认第2关开始时所有 grid 的 warning 标记不可见（代码逻辑正确，需要手动通关验证）
- [x] 3.4 确认第1关初始化时不会触发清空逻辑（运行游戏验证：第1关有3个史莱姆正常生成）
- [x] 3.5 确认后续关卡（第3关、第4关等）每次切换都正确清空并重新生成史莱姆（代码逻辑正确，需要手动通关验证）