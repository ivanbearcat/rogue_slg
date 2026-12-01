## ADDED Requirements

### Requirement: Clear all slimes on stage transition
The system SHALL clear all slime nodes from the `enemys` node when transitioning to a new stage (after the shop closes, before `stage_change_effect` plays). This applies starting from stage 2 onward; stage 1 initialization is unaffected.

#### Scenario: Stage 2 starts with no residual slimes from stage 1
- **WHEN** the player clears stage 1, completes the shop, and the shop UI closes
- **THEN** all slime child nodes under the `enemys` node SHALL be removed via `queue_free`, and `Current.all_enemy_array` SHALL return an empty array on the next frame

#### Scenario: Stage 1 initialization is not affected
- **WHEN** the game starts and `_ready` runs for the first time
- **THEN** no slime clearing SHALL occur; the initial `_pre_create_slime` call SHALL work as before

### Requirement: Reset slime-related tracking state on stage transition
The system SHALL reset the following state variables to their initial values when clearing slimes on stage transition:
- `Current.slime_die_sum` SHALL be set to 0
- `Current.last_slime_create_array` SHALL be set to an empty array
- `Current.killed_power_slime` SHALL be set to false
- `Current.killed_coin_slime` SHALL be set to false

#### Scenario: Slime kill counter resets between stages
- **WHEN** the player killed 5 slimes in stage 1 and transitions to stage 2
- **THEN** `Current.slime_die_sum` SHALL be 0 at the start of stage 2

#### Scenario: Last slime create array is cleared
- **WHEN** the player transitions from stage 1 to stage 2
- **THEN** `Current.last_slime_create_array` SHALL be an empty array, containing no references to destroyed slime nodes

### Requirement: Clear grid warning markers on stage transition
The system SHALL set `warning.visible` to `false` on all grid nodes when clearing slimes on stage transition, removing stale spawn preview markers from the previous stage.

#### Scenario: Warning markers from previous stage are removed
- **WHEN** the player transitions from stage 1 to stage 2, and stage 1 had grids with `warning.visible = true`
- **THEN** all grid nodes SHALL have `warning.visible = false` before the new stage's `_pre_create_slime` runs

### Requirement: New stage slimes generate on empty board
After clearing slimes on stage transition, the system SHALL allow `_pre_create_slime` to generate slimes using the empty-board branch (the `else` clause when `all_enemy_grid_index_array` is empty), whichplaces slimes randomly across the board excluding hero position and margin grids.

#### Scenario: Stage 2 generates slimes on empty board
- **WHEN** slimes are cleared at the start of stage 2 and `_turn_process` runs
- **THEN** `_pre_create_slime` SHALL place new slimes on random available grid positions (excluding hero position and margin grids), not clustered around previous stage's slime positions