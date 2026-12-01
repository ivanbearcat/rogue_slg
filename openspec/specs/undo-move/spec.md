## Purpose

规范英雄回合内"撤回移动"操作的完整行为：撤回按钮的可用时机、撤回时对移动前全量位置（英雄+史莱姆）的恢复、得分回滚与 A* 地块重算，保证撤回既是安全的战术反悔手段，又不会留下重叠棋子或跨回合脏状态。

## Requirements

### Requirement: Save hero position before movement
The system SHALL save the hero's position and grid index before each movement starts, so that the position can be restored on undo.

#### Scenario: Position saved when hero starts moving
- **WHEN** `game_manager.hero_move()` is called and the target position is valid
- **THEN** the system SHALL save `Current.clicked_hero.position` to `Current.pre_move_position` and `Current.clicked_hero.hero_grid_index` to `Current.pre_move_grid_index` BEFORE setting `Current.id_path`

#### Scenario: Position not saved for invalid moves
- **WHEN** `game_manager.hero_move()` is called but the target position is not in `movable_grid_index_array` or is occupied
- **THEN** `Current.pre_move_position` and `Current.pre_move_grid_index` SHALL remain unchanged

### Requirement: Undo move button visibility and state
The system SHALL display an "undo move" button between the potion button and the turn end button. The button SHALL use the same UI style as the potion button with text "撤回移动".

#### Scenario: Button enabled after move before attack
- **WHEN** `Current.is_moved == true` AND `Current.is_attacked == false` AND `Current.turn == "hero_turn"`
- **THEN** the undo move button SHALL be enabled and visible

#### Scenario: Button disabled before move
- **WHEN** `Current.is_moved == false`
- **THEN** the undo move button SHALL be disabled

#### Scenario: Button disabled after attack
- **WHEN** `Current.is_attacked == true`
- **THEN** the undo move button SHALL be disabled

#### Scenario: Button disabled during enemy turn
- **WHEN** `Current.turn != "hero_turn"`
- **THEN** the undo move button SHALL be disabled

### Requirement: Undo move restores hero position
当撤回移动按钮按下时，系统 SHALL 恢复**移动开始前记录的全量位置快照**——包含英雄以及全部在场史莱姆的位置与世界坐标——而非仅恢复英雄自身，以此杜绝"移动史莱姆"类技能把史莱姆移入英雄原位后回退造成的重叠。恢复后 SHALL 重新计算不可移动地块（`reset_astar_solid()`），并清空快照。

#### Scenario: Successful undo move

- **WHEN** the undo move button is pressed AND `Current.is_moved == true` AND `Current.is_attacked == false` AND `Current.turn == "hero_turn"`
- **THEN** the hero's position, grid index, and **all slimes'** positions and grid indexes SHALL be restored to the values recorded at move start
- **AND** `Current.is_moved` SHALL be set to `false`
- **AND** the hero's state machine SHALL transition to "idle"
- **AND** the A* solid grid SHALL be recomputed
- **AND** the snapshot SHALL be cleared so a stale snapshot cannot be reapplied

#### Scenario: Undo after slime displacement skill does not overlap

- **WHEN** the hero moved, then a skill displaced a slime onto the hero's pre-move cell, and the undo move button is pressed
- **THEN** both the hero and the displaced slime SHALL return to their respective recorded positions
- **AND** no hero-slime overlap SHALL occur

#### Scenario: 快照仅覆盖本回合状态清理，不影响其他回合状态

- **WHEN** 回退执行完成
- **THEN** 经济/得分相关状态 SHALL 维持现有回退语义（回滚 `pre_move_total_score`）
- **AND** 是否因移动产生的 buff 触发回退 SHALL 保持现有实现行为不变

#### Scenario: Undo move not allowed after attack
- **WHEN** the undo move button is pressed AND `Current.is_attacked == true`
- **THEN** no state change SHALL occur

### Requirement: Undo move rolls back buff side effects
When undoing a move, the system SHALL reverse any score changes caused by `do_post_hero_move_buff`, and SHALL pair-rollback the run's earned-score accumulator so that the rolled-back score delta is not counted as permanently earned.

#### Scenario: Buff score delta rolled back
- **WHEN** the undo move button is pressed AND `do_post_hero_move_buff` had previously changed `Current.total_score`
- **THEN** the score delta (total_score after move - total_score before move) SHALL be subtracted from `Current.total_score`
- **AND** the earned-score accumulator SHALL be restored to the value recorded at move start, so the rolled-back delta is not counted as earned

#### Scenario: No buff effects to roll back
- **WHEN** the undo move button is pressed AND `do_post_hero_move_buff` had no registered buffs
- **THEN** `Current.total_score` SHALL remain unchanged
- **AND** the earned-score accumulator SHALL remain unchanged

### Requirement: Unlimited undo moves
The system SHALL allow the player to undo moves an unlimited number of times within a single turn.

#### Scenario: Multiple undo moves in one turn
- **WHEN** the player moves, undoes, moves again, and undoes again
- **THEN** each undo SHALL correctly restore the position from the most recent move

#### Scenario: Undo after re-move uses latest saved position
- **WHEN** the player moves to position A, undoes, then moves to position B
- **THEN** undoing the second move SHALL restore to the position before move B (not position A)

### Requirement: Undo move resets A* solid points
When undoing a move, the system SHALL recalculate A* solid points to reflect the hero's restored position.

#### Scenario: A* recalculated after undo
- **WHEN** the undo move button is pressed
- **THEN** `game_manager.reset_astar_solid()` SHALL be called to recalculate solid points
