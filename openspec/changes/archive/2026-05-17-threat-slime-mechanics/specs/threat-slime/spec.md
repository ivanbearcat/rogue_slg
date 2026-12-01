## ADDED Requirements

### Requirement: Threat slime types and visual identification
The system SHALL define 5 threat slime types, each with a unique outline color distinct from energy (cyan `Color(0, 18.892, 18.892)`) and coin (yellow `Color(18.892, 18.892, 0)`) slimes:
- Corrosion: purple `Color(18.892, 0, 18.892)` — erodes base score
- Curse: orange `Color(18.892, 10, 0)` — countdown then triggers debuff
- Plague: pink `Color(18.892, 5, 18.892)` — drains current total score
- Parasite: magenta `Color(18.892, 0, 5)` — raises target score
- Swell: white `Color(18.892, 18.892, 18.892)` — spawns extra slimes

#### Scenario: Threat slime visual identification
- **WHEN** a threat slime is spawned
- **THEN** it SHALL have `is_high_light=true` and its corresponding `outline_color` set on `animated_sprite_2d.material`
- **AND** the outline color SHALL be visually distinct from energy and coin slime colors

### Requirement: Threat slime spawn timing
The system SHALL spawn exactly 1 threat slime on round 3 of each stage. The threat type SHALL be randomly selected from the 5 types. No threat slimes SHALL spawn on rounds other than round 3.

#### Scenario: Threat slime spawns on round 3
- **WHEN** `Current.count_round` becomes 3 during `_turn_process`
- **THEN** the system SHALL select 1 random threat type from the 5 types
- **AND** convert 1 existing normal slime (from `Current.normal_slime_array`) into that threat type

#### Scenario: No threat slime on other rounds
- **WHEN** `Current.count_round` is not 3
- **THEN** no threat slime SHALL be spawned or converted

### Requirement: Threat slime conversion from normal slime
The system SHALL convert an existing normal slime into a threat slime by setting its `threat_type`, `outline_color`, and `is_high_light` properties. The converted slime MUST NOT already be an energy or coin slime.

#### Scenario: Converting a normal slime to threat slime
- **WHEN** threat slime conversion is triggered
- **THEN** the system SHALL pick 1 random slime from `Current.normal_slime_array`
- **AND** set `slime.threat_type` to the selected threat type string
- **AND** set `slime.animated_sprite_2d.material.outline_color` to the corresponding color
- **AND** set `slime.animated_sprite_2d.material.is_high_light` to `true`

#### Scenario: No normal slimes available for conversion
- **WHEN** threat slime conversion is triggered but `Current.normal_slime_array` is empty
- **THEN** no conversion SHALL occur (graceful no-op)

### Requirement: Corrosion slime effect
When a corrosion slime (`threat_type="corrosion"`) is alive at the start of a hero turn, the system SHALL reduce a random dice point's base score by 1. The reduction SHALL be permanent for the stage (not restored on kill). The effect SHALL stop when the corrosion slime is killed.

#### Scenario: Corrosion slime reduces base score each round
- **WHEN** a hero turn begins and a corrosion slime is alive
- **THEN** the system SHALL randomly select 1 of the 6 dice point scores
- **AND** reduce that score by 1 (minimum 0)
- **AND** display a red "-1" floating number on the corresponding dice score label
- **AND** flash the dice score label red

#### Scenario: Corrosion slime killed stops further erosion
- **WHEN** a corrosion slime is killed
- **THEN** no further base score reduction SHALL occur from that slime
- **AND** previously reduced base scores SHALL NOT be restored

### Requirement: Curse slime effect
When a curse slime (`threat_type="curse"`) spawns, it SHALL have a `curse_countdown` of 3. Each round the curse slime survives, the countdown SHALL decrease by 1. When the countdown reaches 0, a random debuff from the curse debuff pool SHALL be applied. Killing the curse slime before countdown reaches 0 SHALL prevent the debuff entirely.

#### Scenario: Curse slime countdown decreases each round
- **WHEN** a hero turn begins and a curse slime is alive with `curse_countdown > 0`
- **THEN** the countdown SHALL decrease by 1
- **AND** the countdown value SHALL be visually displayed on the slime

#### Scenario: Curse slime countdown reaches zero
- **WHEN** a curse slime's countdown reaches 0
- **THEN** a random debuff SHALL be applied from the curse debuff pool (limited to: `current_score_down`, `target_score_up`, `move_down`, `dice_decay`)
- **AND** the curse slime's threat visual marker SHALL be removed (it becomes a normal slime again)
- **AND** a debuff notification SHALL be displayed

#### Scenario: Curse slime killed before countdown
- **WHEN** a curse slime is killed while `curse_countdown > 0`
- **THEN** no debuff SHALL be applied
- **AND** a "threat eliminated" visual feedback SHALL be shown

### Requirement: Plague slime effect
When a plague slime (`threat_type="plague"`) is alive at the start of a hero turn, the system SHALL reduce `Current.total_score` by 3%. The effect SHALL stop when the plague slime is killed. Lost score is not restored.

#### Scenario: Plague slime drains total score each round
- **WHEN** a hero turn begins and a plague slime is alive
- **THEN** `Current.total_score` SHALL be reduced by 3% (rounded down, minimum 0)
- **AND** a red floating number showing the loss SHALL appear on the hero
- **AND** the `total_score` label SHALL flash

#### Scenario: Plague slime killed stops draining
- **WHEN** a plague slime is killed
- **THEN** no further total score reduction SHALL occur from that slime
- **AND** previously lost score SHALL NOT be restored

### Requirement: Parasite slime effect
When a parasite slime (`threat_type="parasite"`) is alive at the start of a hero turn, the system SHALL increase `Current.target_score` by 2%. The effect SHALL stop when the parasite slime is killed. Increased target score is not reverted.

#### Scenario: Parasite slime raises target score each round
- **WHEN** a hero turn begins and a parasite slime is alive
- **THEN** `Current.target_score` SHALL be increased by 2% (rounded down)
- **AND** a purple floating number showing the increase SHALL appear on the target score label
- **AND** the `target_score` label SHALL flash purple

#### Scenario: Parasite slime killed stops raising target
- **WHEN** a parasite slime is killed
- **THEN** no further target score increase SHALL occur from that slime
- **AND** previously increased target score SHALL NOT be reverted

### Requirement: Swell slime effect
When a swell slime (`threat_type="swell"`) is alive during the enemy turn phase, the system SHALL add 1 to the slime spawn count for that round. The effect SHALL stop when the swell slime is killed (next round's spawn count returns to normal).

#### Scenario: Swell slime increases spawn count
- **WHEN** the enemy turn phase begins and a swell slime is alive
- **THEN** `Current.slime_create_num` SHALL be increased by 1 for that round
- **AND** the extra slime SHALL be spawned along with normal slimes

#### Scenario: Swell slime killed restores normal spawn count
- **WHEN** a swell slime is killed before the next enemy turn
- **THEN** the next round's `slime_create_num` SHALL return to the base value (3, or 6 for rounds 8-10)
- **AND** no extra slime SHALL spawn from that swell slime

### Requirement: Threat slime kill feedback
When any threat slime is killed, the system SHALL display a green "威胁消除!" floating text on the hero node.

#### Scenario: Killing a threat slime shows feedback
- **WHEN** a slime with `threat_type != ""` is killed
- **THEN** a green floating text "威胁消除!" SHALL appear on the hero node
- **AND** the threat type SHALL be cleared (no further effects from that slime)

### Requirement: Threat slime data model
The `Slime` class SHALL have a `threat_type: String` variable (default empty string) and a `curse_countdown: int` variable (default 0).

#### Scenario: Default slime has no threat type
- **WHEN** a normal slime is created
- **THEN** `threat_type` SHALL be `""` and `curse_countdown` SHALL be `0`

#### Scenario: Curse slime has countdown initialized
- **WHEN** a curse slime is converted
- **THEN** `threat_type` SHALL be `"curse"` and `curse_countdown` SHALL be `3`