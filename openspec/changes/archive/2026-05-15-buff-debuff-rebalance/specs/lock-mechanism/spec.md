## ADDED Requirements

### Requirement: Color lock buffs
The system SHALL provide 4 color lock buffs (green_lock, red_lock, blue_lock, yellow_lock) as pre_enemy_turn_buff with ALWAYS lifecycle, price 5 each. Each color lock buff SHALL ensure that at least 1 slime of the corresponding color exists on the field at the start of each enemy turn.

#### Scenario: No green slime on field
- **WHEN** the enemy turn starts and no green slime exists on the field with green_lock buff active
- **THEN** the system SHALL spawn 1 green slime at a valid grid position

#### Scenario: Green slime already exists
- **WHEN** the enemy turn starts and at least 1 green slime exists on the field with green_lock buff active
- **THEN** no additional slime is spawned

#### Scenario: All 4 color locks active
- **WHEN** all 4 color lock buffs are active and the field has no slimes
- **THEN** the system SHALL spawn at least 1 slime of each color

### Requirement: Point lock buffs
The system SHALL provide 6 point lock buffs (one_lock through six_lock) as pre_enemy_turn_buff with ALWAYS lifecycle, price 3 each. Each point lock buff SHALL ensure that at least 1 slime with the corresponding dice point exists on the field at the start of each enemy turn.

#### Scenario: No slime with point 3 on field
- **WHEN** the enemy turn starts and no slime with dice_point==3 exists on the field with three_lock buff active
- **THEN** the system SHALL force 1 existing slime's dice to show point 3, or spawn a new slime with point 3

#### Scenario: Slime with point 3 already exists
- **WHEN** the enemy turn starts and at least 1 slime with dice_point==3 exists on the field with three_lock buff active
- **THEN** no modification is made

### Requirement: Color lock replaces probability increase
The system SHALL replace green/red/blue/yellow_slime_probability_increase buffs with the corresponding color lock buffs. The old buff script files and buff.json entries SHALL be removed.

#### Scenario: Old probability buffs removed
- **WHEN** the game loads buff.json
- **THEN** green_slime_probability_increase, red_slime_probability_increase, blue_slime_probability_increase, yellow_slime_probability_increase entries are not present

### Requirement: Point lock replaces probability increase
The system SHALL replace one~six_point_probability_increase buffs with the corresponding point lock buffs. The old buff script files and buff.json entries SHALL be removed.

#### Scenario: Old probability buffs removed
- **WHEN** the game loads buff.json
- **THEN** one_point_probability_increase through six_point_probability_increase entries are not present
