## ADDED Requirements

### Requirement: GUT test addon must be installed and configured
The project SHALL have the GUT (Godot Unit Test) addon installed under `addons/gut/` with proper project.godot configuration for running tests from the editor command line.

#### Scenario: GUT addon installation
- **WHEN** the project is opened in Godot editor
- **THEN** GUT addon appears in the editor and test scripts can be executed via the GUT panel or command line

### Requirement: BuffTestHelper provides mock game state for isolated testing
A `BuffTestHelper` script SHALL provide mock implementations of `Current`, `game_manager`, `SceneManager`, and `EffectManager` that buff scripts depend on, enabling deterministic unit testing without a running game.

#### Scenario: Mock Current singleton
- **WHEN** a buff test calls `Current.total_score`
- **THEN** the mock returns a controllable test value instead of the actual game state

#### Scenario: Mock game_manager with buff_container
- **WHEN** a buff test calls `game_manager.buff_container.add_child()`
- **THEN** the mock accepts the child without requiring a real scene tree

### Requirement: Each buff SHALL have a corresponding test file
Every buff implementation in `scripts/buff/` SHALL have a corresponding GUT test file in `test/scripts/buff/` that tests the buff's lifecycle (set_buff, process_buff, clear_buff).

#### Scenario: Test file exists for each buff
- **WHEN** scanning `test/scripts/buff/` directory
- **THEN** there exists a test file for every `.gd` file in `scripts/buff/` (excluding `buff.gd` base class)

### Requirement: Test cases SHALL cover normal, edge, and boundary conditions
Each buff test SHALL include at minimum: (1) a normal case with typical game state, (2) an edge case with zero/empty inputs, (3) a boundary case at threshold values.

#### Scenario: Score-based buff with zero score
- **WHEN** `Current.once_total_score` is 0 and a score-adding buff processes
- **THEN** the buff adds 0 score and does not crash

#### Scenario: Threshold buff below threshold
- **WHEN** a threshold buff (e.g., tide_crusher needs ≥8 slimes) processes with fewer than threshold
- **THEN** the buff does not add any score

#### Scenario: Threshold buff at exact threshold
- **WHEN** a threshold buff processes with exactly the threshold value
- **THEN** the buff triggers correctly

### Requirement: Buff system pipeline tests SHALL verify execution order
The buff_system.gd pipeline SHALL be tested to verify ONCE → STAGE → ELITE → ALWAYS execution order and that ONCE buffs are cleared after processing.

#### Scenario: ONCE buff cleared after execution
- **WHEN** a ONCE buff is registered and processed
- **THEN** the buff is removed from the array and `clear_buff()` is called

#### Scenario: Dormant buff awakened when prerequisite registered
- **WHEN** a buff with `requires: ["slime_plus_one"]` is dormant and `slime_plus_one` is later registered
- **THEN** the dormant buff's `is_dormant` is set to `false` and its icon brightness restored

#### Scenario: Family overlord multiplier with ≥4 family buffs
- **WHEN** 4+ swarm family buffs are registered AND `swarm_overlord` is registered AND a swarm buff contributes positive score
- **THEN** an additional `int(accumulated * 0.5)` bonus score is added (approximating ×1.5)