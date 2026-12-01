## 1. 数据层：Current autoload 新增字段

- [x] 1.1 在 `current.gd` 中新增 `pre_move_position: Vector2` 和 `pre_move_grid_index: Vector2` 字段，用于保存移动前的英雄位置
- [x] 1.2 在 `current.gd` 中新增 `pre_move_total_score: int` 字段，用于记录移动前的总分（用于buff回滚）
- [x] 1.3 在 `current.gd` 的 `is_moved` setter 中添加撤回按钮的启用/禁用逻辑：`is_moved == true && is_attacked == false && turn == "hero_turn"` 时启用，其余禁用

## 2. 移动逻辑：保存移动前位置

- [x] 2.1 在 `game_manager.hero_move()` 中，在设置 `Current.id_path` 之前，保存 `Current.pre_move_position = hero.position`、`Current.pre_move_grid_index = hero.hero_grid_index`、`Current.pre_move_total_score = Current.total_score`

## 3. 撤回逻辑：game_manager 新增撤回方法

- [x] 3.1 在 `game_manager.gd` 中新增 `_on_undo_move_button_pressed()` 方法，执行撤回逻辑
- [x] 3.2 撤回逻辑：恢复英雄位置 `hero.position = Current.pre_move_position`
- [x] 3.3 撤回逻辑：设置 `Current.is_moved = false`
- [x] 3.4 撤回逻辑：清空 `Current.id_path = []`
- [x] 3.5 撤回逻辑：英雄状态机回到 idle `hero.hero_state_machine.transition_to("idle")`
- [x] 3.6 撤回逻辑：回滚buff分数差值 `Current.total_score = Current.pre_move_total_score`
- [x] 3.7 撤回逻辑：调用 `reset_astar_solid()` 重置A*路径点
- [x] 3.8 撤回逻辑：清空保存的移动前数据 `Current.pre_move_position = Vector2.ZERO`、`Current.pre_move_grid_index = Vector2.ZERO`

## 4. UI：场景中新增撤回移动按钮

- [x] 4.1 在主场景中，血瓶按钮和回合结束按钮之间新增 `undo_move_button`（TextureButton）和 `undo_move_button_label`（Label），使用 unique name `%undo_move_button` 和 `%undo_move_button_label`
- [x] 4.2 按钮初始状态为 disabled，文字为"撤回移动"，UI风格与血瓶按钮一致
- [x] 4.3 在 `game_manager.gd` 中添加撤回按钮引用（通过路径访问而非@onready，因按钮动态添加）
- [x] 4.4 连接按钮的 `pressed` 信号到 `_on_undo_move_button_pressed()`
- [x] 4.5 添加按钮按下动画效果（与 turn_button 一致的位移效果）

## 5. 状态同步：确保各场景下按钮状态正确

- [x] 5.1 在 `_pre_hero_turn_begin()` 中确保撤回按钮重置为 disabled（新回合开始时）
- [x] 5.2 在 `_turn_process()` 敌人回合开始时禁用撤回按钮（通过 `turn != "hero_turn"` setter 逻辑自动生效）
- [x] 5.3 在 `skill_attack()` 攻击开始时禁用撤回按钮（通过 `is_attacked` setter 自动生效）
- [x] 5.4 在 `_on_turn_button_pressed()` 回合结束时禁用撤回按钮（通过流程自动生效）

## 6. 验证

- [ ] 6.1 运行游戏，验证：移动后撤回按钮出现，点击后英雄回到原位
- [ ] 6.2 验证：撤回后可以重新移动到新位置，再次撤回仍有效
- [ ] 6.3 验证：攻击后撤回按钮不可用
- [ ] 6.4 验证：敌人回合期间撤回按钮不可用
- [ ] 6.5 验证：新回合开始时撤回按钮重置