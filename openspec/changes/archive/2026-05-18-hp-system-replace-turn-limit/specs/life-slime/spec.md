## ADDED Requirements

### Requirement: Life slime spawn trigger
Each stage SHALL spawn exactly 1 life slime when the player's HP drops to 3 or below for the first time in that stage. The life slime SHALL NOT spawn if the player's HP is above 3, or if a life slime has already been spawned for the current stage. The life slime SHALL NOT be counted toward the slime total used for HP deduction.

#### Scenario: HP drops to 3 for the first time in a stage
- **WHEN** player HP drops to 3 or below for the first time in the current stage
- **THEN** 1 life slime SHALL be spawned on the field

#### Scenario: HP is above 3
- **WHEN** player HP is 4 or above
- **THEN** no life slime SHALL be spawned

#### Scenario: Life slime already spawned this stage
- **WHEN** a life slime has already been spawned for the current stage (whether killed or still alive)
- **THEN** no additional life slime SHALL be spawned for the remainder of this stage

#### Scenario: New stage resets life slime spawn
- **WHEN** a new stage begins
- **THEN** the life slime spawn tracking SHALL be reset
- **AND** a new life slime CAN be spawned when HP drops to 3 or below

### Requirement: Life slime healing effect
When a life slime is killed, the player SHALL recover 3 HP (up to max_hp). Overflow SHALL be discarded.

#### Scenario: Killing a life slime with room to heal
- **WHEN** player HP is 2 and a life slime is killed
- **THEN** player HP SHALL become 5 (2 + 3, capped at max_hp)

#### Scenario: Killing a life slime at near-full HP
- **WHEN** player HP is 4, max_hp is 6, and a life slime is killed
- **THEN** player HP SHALL become 6 (4 + 3 = 7, capped at max_hp 6)

#### Scenario: Killing a life slime at full HP
- **WHEN** player HP equals max_hp and a life slime is killed
- **THEN** player HP SHALL remain at max_hp (overflow discarded)

### Requirement: Life slime visual identification
Life slimes SHALL have a pink outline color distinct from energy slimes (cyan), coin slimes (yellow), and all threat slime colors. The outline SHALL use `is_high_light=true` with a pink `outline_color`.

#### Scenario: Life slime visual appearance
- **WHEN** a life slime is spawned
- **THEN** it SHALL have `is_high_light=true` on `animated_sprite_2d.material`
- **AND** `outline_color` SHALL be set to pink `Color(1.0, 0.4, 0.7)`

### Requirement: Life slime persistence
If a life slime is not killed, it SHALL remain on the field across turns (like energy and coin slimes). It SHALL occupy 1 grid cell and affect slime positioning.

#### Scenario: Life slime not killed persists
- **WHEN** a life slime is alive at the end of a turn and is not killed
- **THEN** it SHALL remain on the field for the next turn

#### Scenario: Life slime occupies a grid cell
- **WHEN** a life slime is on the field
- **THEN** it SHALL occupy 1 grid cell
- **AND** other slimes and the hero SHALL NOT occupy the same cell
