## 1. 配置与数据

- [x] 1.1 在 `config/coin_skill.json` 中新增 swap 技能条目（coin_skill_id="swap", coin_skill_name="位置交换", coin_skill_icon="res://icon.svg", coin_skill_tooltip="交换2个史莱姆的位置", coin_skill_cost=2, coin_skill_shop_cost=4）

## 2. 史莱姆场景选中标记节点

- [x] 2.1 在 `scenes/slime_small.tscn` 的 Area2D 下新增 `selected_marker` Sprite2D 子节点，纹理设为 `icon.svg`，默认隐藏，位置偏移到史莱姆上方
- [x] 2.2 在 `scenes/slime_small_red.tscn` 的 Area2D 下新增同样的 `selected_marker` 子节点
- [x] 2.3 在 `scenes/slime_small_yellow.tscn` 的 Area2D 下新增同样的 `selected_marker` 子节点
- [x] 2.4 在 `scenes/slime_small_blue.tscn` 的 Area2D 下新增同样的 `selected_marker` 子节点

## 3. Slime 脚本适配

- [x] 3.1 在 `scripts/slime_small.gd` 中新增 `@onready var selected_marker: Sprite2D = $Area2D/selected_marker` 引用
- [x] 3.2 在 `scripts/slime_small.gd` 中新增 `show_selected_marker()` 和 `hide_selected_marker()` 方法

## 4. CursorManager 适配

- [x] 4.1 在 `scripts/autoload/cursor_manager.gd` 的 `change_cursor()` 的 `cursor_name_dict` 中添加 `"swap": ["res://images/mouse_icon/mouse_target.png", Vector2(18, 18)]`
- [x] 4.2 在 `scripts/autoload/cursor_manager.gd` 的 `reset_cursor()` 中清除 swap 相关状态：如果 `_swap_first_target` 存在则隐藏其选中标记并置空（需通过 EventBus 或直接访问 coin_skill_system）

## 5. Grid 适配

- [x] 5.1 在 `scripts/grid.gd` 的 `_on_area_2d_mouse_entered()` match 中新增 `"swap"` 分支，逻辑与 `"reroll_dice"` 相同（有史莱姆时显示 attack 红框）
- [x] 5.2 在 `scripts/grid.gd` 的 `_on_area_2d_mouse_exited()` match 中新增 `"swap"` 分支，触发 `hide_skill_attack` 事件

## 6. 金币技能系统核心逻辑

- [x] 6.1 在 `scripts/coin_skill_system.gd` 中新增 `var _swap_first_target: Slime = null` 状态变量
- [x] 6.2 在 `scripts/coin_skill_system.gd` 的 `_ready()` 中订阅 "swap" 和 "swap_clicked" 事件
- [x] 6.3 实现 `swap()` 函数：SELECT_1 阶段——显示所有有史莱姆格子的 target 蓝框，如果鼠标当前格子有史莱姆则显示 attack 红框
- [x] 6.4 实现 `swap_clicked()` 函数：两阶段选择逻辑——如果 `_swap_first_target` 为空则进入第一阶段选中（记录目标、隐藏其蓝框/红框、显示选中标记），否则进入第二阶段（执行交换）
- [x] 6.5 实现交换执行函数 `_execute_swap(slime_a, slime_b)`：记录两个史莱姆位置，使用 Tween 并行动画移动到对方位置（1秒），动画期间 `Current.action_lock=true`，动画结束后 `reset_astar_solid()` + `action_lock=false`，然后调用 `_clicked_public_action("swap")` 消耗技能
- [x] 6.6 确保取消时清理：`reset_cursor()` 或 ESC/右键取消时，如果 `_swap_first_target` 不为空，则隐藏其选中标记并置空

## 7. 验证与测试

- [x] 7.1 在 Godot 编辑器中运行游戏，购买 swap 技能并验证激活流程（鼠标光标变化、蓝框/红框显示）
- [x] 7.2 验证两阶段选择：选中第1个史莱姆后出现选中标记，选中第2个后执行交换动画
- [x] 7.3 验证交换动画：两个史莱姆1秒内移动到对方位置，可穿越障碍，期间禁止操作
- [x] 7.4 验证 ESC/右键取消：SELECT_1 和 SELECT_2 阶段均可取消，所有视觉标记清除
- [x] 7.5 验证精英/BOSS史莱姆可作为交换目标
- [x] 7.6 验证技能消耗：交换完成后技能按钮禁用、图标变暗
