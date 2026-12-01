### Requirement: Simultaneous slime spawning
The system SHALL spawn all pre-generated slimes simultaneously in a single frame, rather than one-by-one sequentially. All slimes in `_slime_create_array` MUST be added to the scene tree (`enemys.add_child`) within the same frame, without any `await` between individual `add_child` calls.

 All slimes MUST be added to the scene tree (`enemys.add_child`) within the same frame, without any `await` between individual `add_child` calls.

#### Scenario: Multiple slimes spawn in same frame
- **WHEN** `_create_slime()` is called with 3 slimes in `_slime_create_array`
- **THEN** all 3 slimes are added to the scene tree within the same frame, and no individual `await` occurs between `add_child` calls

#### Scenario: Late turn double spawn count
- **WHEN** turn count is 8-10 and `slime_create_num` is 6
- **THEN** all 6 slimes are added to the scene tree within the same frame

### Requirement: Parallel dice roll animation
The system SHALL trigger all slime dice roll animations simultaneously. After all slimes are added to the scene tree and registered in `Current.all_enemy_array`, all dice animations MUST start at the same time, with a single unified `await` of 1 second, after which all animations are stopped and random dice frames are assigned.

 After all slimes are added to the scene tree and registered in `Current.all_enemy_array`, all dice animations MUST start at the same time, with a single unified `await` of 1 second, after which all animations are stopped and random dice frame are assigned.

#### Scenario: Dice animations play simultaneously
- **WHEN** 3 slimes are spawned simultaneously
- **THEN** all 3 slimes' `dice.play("roll")` and `animated_sprite_2d.play("roll")` are triggered in the same loop without `await`, followed by a single `await Tools.time_sleep(1)`, then all dice are stopped and assigned random frames

#### Scenario: Total spawn time is ~1 second
- **WHEN** any number of slimes (1-6) are spawned
- **THEN** the total time from first `add_child` to all dice settled is approximately 1 second, regardless of slime count

### Requirement: Spawn lock and point lock timing preserved
The system SHALL preserve the existing timing of `_apply_spawn_lock()` and `_apply_point_lock()`. Spawn lock MUST still be applied during `_pre_create_slime()`, and point lock MUST still be applied after `_create_slime()` completes, with `Current.last_slime_create_array` populated correctly.

 Spawn lock MUST still be applied during `_pre_create_slime()`, and point lock MUST still be applied after `_create_slime()` completes, with `Current.last_slime_create_array` populated correctly.

#### Scenario: Point lock still works after simultaneous spawn
- **WHEN** `_create_slime()` completes with simultaneous spawning
- **THEN** `_apply_point_lock()` is called immediately after, and `Current.last_slime_create_array` contains all spawned slimes that are valid and in `Current.all_enemy_array`

### Requirement: Turn button state management
The system SHALL manage the turn button disabled state correctly during simultaneous spawn. The turn button MUST be disabled at the start of `_create_slime()` and re-enabled after all dice animations complete, without intermediate toggles.
 The turn button MUST be disabled at the start of `_create_slime()` and re-enabled after all dice animations complete, without intermediate toggles.

#### Scenario: Turn button stays disabled during entire spawn
- **WHEN** `_create_slime()` begins spawning 3 slimes simultaneously
- **THEN** `turn_button.disabled` is set to `true` at the start and remains `true` throughout the spawn process, and is set to `false` only after all dice animations settle

### Requirement: Invalid and overlapping slimes handled
The system SHALL skip invalid slimes (not `is_instance_valid`) and slimes at positions overlapping with the hero or existing enemies, freeing them via `queue_free()`. This MUST happen before the batch animation phase.

#### Scenario: Invalid slime skipped
- **WHEN** an enemy in `_slime_create_array` is not `is_instance_valid`
- **THEN** that enemy is skipped and not added to the scene tree

#### Scenario: Overlapping position slime freed
- **WHEN** an enemy's `enemy_grid_index` equals `Current.hero.hero_grid_index` or is in `Current.all_enemy_grid_index_array`
- **THEN** that enemy is freed via `queue_free()` and not added to the scene tree