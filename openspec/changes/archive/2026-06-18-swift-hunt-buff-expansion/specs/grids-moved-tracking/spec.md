## ADDED Requirements

### Requirement: grids_moved_this_turn 变量定义
Current SHALL 新增 `grids_moved_this_turn: int` 变量，初始值为 0，用于追踪本回合英雄实际移动的格数。

#### Scenario: 变量存在且初始为0
- **WHEN** 游戏开始或新回合
- **THEN** Current.grids_moved_this_turn 为 0

### Requirement: hero_move 中赋值 grids_moved_this_turn
在 game_manager.hero_move() 中，计算 A* 路径后 SHALL 将 `Current.grids_moved_this_turn` 设为 `Current.id_path.size() - 1`（路径节点数减去起点格）。

#### Scenario: 英雄移动2格
- **WHEN** 英雄移动，id_path 有 3 个节点
- **THEN** grids_moved_this_turn 设为 2

#### Scenario: 英雄未移动
- **WHEN** 英雄未执行 hero_move
- **THEN** grids_moved_this_turn 保持为 0

### Requirement: 回合结束重置 grids_moved_this_turn
在 game_manager._turn_process() 回合重置逻辑中 SHALL 将 `Current.grids_moved_this_turn` 重置为 0。

#### Scenario: 回合结束后重置
- **WHEN** 敌人回合处理完成
- **THEN** grids_moved_this_turn 为 0

### Requirement: 撤回移动重置 grids_moved_this_turn
在 game_manager._on_undo_move_button_pressed() 撤回移动逻辑中 SHALL 将 `Current.grids_moved_this_turn` 重置为 0。

#### Scenario: 撤回移动后重置
- **WHEN** 玩家撤回移动
- **THEN** grids_moved_this_turn 为 0
