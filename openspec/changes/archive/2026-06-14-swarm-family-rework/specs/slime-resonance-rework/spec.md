## ADDED Requirements

### Requirement: Slime resonance reworked to kill-based slime spawning
The system SHALL provide a `slime_resonance` buff (post_attack_buff, ALWAYS lifecycle, price 5, common rarity, swarm family). When `process_buff()` is called after an attack, the buff SHALL read `Current.slime_die_sum` as the number of killed slimes. For each killed slime, the buff SHALL perform an independent 30% probability check. The total number of successful checks determines how many new slimes to spawn. New slimes SHALL be spawned at random available grid positions via `game_manager.spawn_slime_at_random_grid(count)`. If `slime_die_sum` is 0, the buff SHALL NOT spawn any slimes.

#### Scenario: Kill 3 slimes, all 3 checks pass
- **WHEN** `process_buff()` is called and `Current.slime_die_sum` is 3, and all 3 independent 30% checks succeed
- **THEN** `game_manager.spawn_slime_at_random_grid(3)` SHALL be called

#### Scenario: Kill 3 slimes, 1 check passes
- **WHEN** `process_buff()` is called and `Current.slime_die_sum` is 3, and exactly 1 of 3 independent 30% checks succeeds
- **THEN** `game_manager.spawn_slime_at_random_grid(1)` SHALL be called

#### Scenario: Kill 3 slimes, 0 checks pass
- **WHEN** `process_buff()` is called and `Current.slime_die_sum` is 3, and all 3 independent 30% checks fail
- **THEN** `game_manager.spawn_slime_at_random_grid()` SHALL NOT be called

#### Scenario: No slimes killed
- **WHEN** `process_buff()` is called and `Current.slime_die_sum` is 0
- **THEN** no slimes SHALL be spawned and no float number effect SHALL be displayed

#### Scenario: Spawn limited by available grid positions
- **WHEN** `process_buff()` determines 2 slimes should be spawned but only 1 grid position is available
- **THEN** only 1 slime SHALL be spawned at the available position

### Requirement: game_manager exposes spawn_slime_at_random_grid method
`game_manager` SHALL expose a public method `spawn_slime_at_random_grid(count: int)` that spawns `count` new slimes at random available grid positions. The method SHALL: (1) find available grid positions not occupied by hero or existing slimes, (2) clamp count to available positions, (3) instantiate slime scenes, (4) add them to the `enemys` node, (5) await `get_tree().process_frame` to ensure registration in `Current.all_enemy_array`, (6) trigger dice roll animations and await 1 second for animation.

#### Scenario: Spawn 2 slimes with 5 available grids
- **WHEN** `spawn_slime_at_random_grid(2)` is called and 5 grid positions are available
- **THEN** 2 slimes SHALL be added to the scene tree and registered in `Current.all_enemy_array`

#### Scenario: Spawn 3 slimes with only 1 available grid
- **WHEN** `spawn_slime_at_random_grid(3)` is called and only 1 grid position is available
- **THEN** 1 slime SHALL be added to the scene tree

#### Scenario: Spawn with 0 available grids
- **WHEN** `spawn_slime_at_random_grid(1)` is called and no grid positions are available
- **THEN** no slimes SHALL be spawned and the method SHALL return without error

### Requirement: Slime resonance buff config update
The `slime_resonance` entry in `config/buff.json` SHALL be updated:
- `buff_name`: "击杀增殖"
- `buff_tooltip`: "每击杀1个史莱姆，30%概率生成1个新史莱姆"
- `buff_res`: "res://scripts/buff/slime_resonance_buff.gd" (unchanged)
- `buff_type`: "post_attack_buff" (unchanged)
- `buff_price`: 5 (unchanged)
- `family`: "swarm" (unchanged)
- `tags`: ["on_kill", "slime_count", "linear", "aggression", "common"]

#### Scenario: Buff config reflects new design
- **WHEN** loading `slime_resonance` from buff.json
- **THEN** `buff_name` SHALL be "击杀增殖" and `buff_tooltip` SHALL be "每击杀1个史莱姆，30%概率生成1个新史莱姆"
