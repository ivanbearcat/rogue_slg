## ADDED Requirements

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
When the undo move button is pressed, the system SHALL restore the hero to its pre-move position and reset movement state.

#### Scenario: Successful undo move
- **WHEN** the undo move button is pressed AND `Current.is_moved == true` AND `Current.is_attacked == false`
- **THEN** the hero's position SHALL be restored to `Current.pre_move_position`
- **AND** `Current.is_moved` SHALL be set to `false`
- **AND** the hero's state machine SHALL transition to "idle"
- **AND** `Current.id_path` SHALL be cleared
- **AND** the undo move button SHALL be disabled

#### Scenario: Undo move not allowed after attack
- **WHEN** the undo move button is pressed AND `Current.is_attacked == true`
- **THEN** no state change SHALL occur

### Requirement: Undo move rolls back buff side effects
When undoing a move, the system SHALL reverse any score changes caused by `do_post_hero_move_buff`.

#### Scenario: Buff score delta rolled back
- **WHEN** the undo move button is pressed AND `do_post_hero_move_buff` had previously changed `Current.total_score`
- **THEN** the score delta (total_score after move - total_score before move) SHALL be subtracted from `Current.total_score`

#### Scenario: No buff effects to roll back
- **WHEN** the undo move button is pressed AND `do_post_hero_move_buff` had no registered buffs
- **THEN** `Current.total_score` SHALL remain unchanged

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
