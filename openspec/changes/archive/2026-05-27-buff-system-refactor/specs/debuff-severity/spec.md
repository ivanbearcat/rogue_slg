## ADDED Requirements

### Requirement: Debuff severity field
Every debuff entry in `debuff.json` SHALL declare a `severity` field with value `"normal"` or `"curse"`. Normal debuffs are applied during regular gameplay. Curse debuffs are stronger variants applied by elite and boss slimes.

#### Scenario: Debuff with normal severity
- **WHEN** a debuff entry in `debuff.json` contains `"severity": "normal"`
- **THEN** that debuff is eligible for selection during normal stage debuff generation

#### Scenario: Debuff with curse severity
- **WHEN** a debuff entry in `debuff.json` contains `"severity": "curse"`
- **THEN** that debuff is eligible for selection by elite and boss slimes

#### Scenario: Debuff without severity field
- **WHEN** a debuff entry in `debuff.json` does not contain a `severity` field
- **THEN** the system SHALL treat it as `"severity": "normal"` by default

### Requirement: Unified debuff config
All debuff definitions SHALL reside in a single `debuff.json` file. The separate `boss_debuff.json` file SHALL be deleted. Boss-only debuffs (`attack_score_down`, `fragile`) SHALL be merged into `debuff.json` with `"severity": "curse"`.

#### Scenario: Boss debuffs merged into debuff.json
- **WHEN** the game loads debuff data
- **THEN** `attack_score_down` and `fragile` are present in `debuff.json` with `"severity": "curse"`
- **AND** `boss_debuff.json` does not exist

#### Scenario: Game manager loads single debuff file
- **WHEN** `game_manager.gd` initializes
- **THEN** it loads only `debuff.json`
- **AND** it does not load `boss_debuff.json`

### Requirement: Duplicate curse debuffs removed
Curse debuff entries that have identical effects to their normal counterparts SHALL be removed. Specifically:
- `target_score_up` (curse): identical to normal → removed
- `move_down` (curse): identical to normal → removed

Curse debuffs with different effects SHALL be kept as separate entries:
- `current_score_down` (curse, -3%/turn): kept with `severity: "curse"`, distinct from normal version (-2%/turn)
- `dice_decay` (curse, every turn): kept as `dice_decay_curse` with `severity: "curse"`, distinct from normal version (every even turn)

#### Scenario: Removed duplicate does not appear in config
- **WHEN** loading `debuff.json`
- **THEN** there is exactly ONE entry for `target_score_up` with `"severity": "normal"`
- **AND** there is exactly ONE entry for `move_down` with `"severity": "normal"`

#### Scenario: Distinct curse debuff preserved
- **WHEN** loading `debuff.json`
- **THEN** there is an entry with `"debuff_id": "current_score_down"` and `"severity": "curse"` (tooltip: -3%/turn)
- **AND** there is an entry with `"debuff_id": "current_score_down"` and `"severity": "normal"` (tooltip: -2%/turn, pre_enemy_turn)
- **AND** there is an entry with `"debuff_id": "dice_decay_curse"` and `"severity": "curse"` (tooltip: every turn)

### Requirement: Elite slime random debuff from curse pool
When an elite slime spawns, it SHALL randomly select 1 debuff from entries in `debuff.json` where `severity` is `"curse"`. The debuff SHALL be registered with ELITE lifecycle type.

#### Scenario: Elite slime applies random curse debuff
- **WHEN** an elite slime spawns
- **THEN** the system randomly selects 1 debuff from the curse severity pool
- **AND** registers it with `BuffSystem.buff_type.ELITE`

#### Scenario: No curse debuffs available
- **WHEN** an elite slime spawns but no curse debuffs exist in `debuff.json`
- **THEN** no debuff is applied (graceful skip)

### Requirement: Boss slime random debuff from curse pool
When a boss slime spawns, it SHALL randomly select 1-2 debuffs from entries in `debuff.json` where `severity` is `"curse"`. The debuff(s) SHALL be registered with ELITE lifecycle type. The hardcoded `boss_debuff_ids` from stage config SHALL no longer be used.

#### Scenario: Boss slime applies random curse debuff
- **WHEN** a boss slime spawns
- **THEN** the system randomly selects 1-2 debuffs from the curse severity pool
- **AND** registers each with `BuffSystem.buff_type.ELITE`

#### Scenario: Boss slime debuff count
- **WHEN** a boss slime spawns
- **THEN** it applies at least 1 and at most 2 curse debuffs

### Requirement: is_curse_debuff field removed
The `is_curse_debuff` boolean field SHALL be removed from all debuff entries. It is replaced by the `severity` field.

#### Scenario: No is_curse_debuff in config
- **WHEN** loading `debuff.json`
- **THEN** no entry contains the key `is_curse_debuff`
