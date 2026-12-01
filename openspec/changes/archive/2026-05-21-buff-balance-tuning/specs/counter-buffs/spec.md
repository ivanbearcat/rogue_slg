## ADDED Requirements

### Requirement: Point Guard buff (point_guard)
The system SHALL provide a point_guard buff (pre_hero_turn_buff, ALWAYS lifecycle, price 5). When set, the buff SHALL randomly select 1 point value (1-6) at the start of each stage and grant immunity to the corresponding disable_point debuff for that stage. The selected point SHALL be displayed in the buff tooltip. When a disable_point debuff would set the base score of the immune point to 0, the point_guard SHALL prevent that reduction and the base score SHALL remain unchanged.

#### Scenario: Point guard blocks disable point debuff
- **WHEN** point_guard is active with immune point=3 and disable_three debuff is also active
- **THEN** the base score for point 3 SHALL remain at its normal value (not set to 0)
- **AND** other disabled points SHALL still have base score set to 0

#### Scenario: Point guard selects random point each stage
- **WHEN** a new stage starts and point_guard is active
- **THEN** a random point value (1-6) SHALL be selected as the immune point for this stage

#### Scenario: Point guard without disable debuff
- **WHEN** point_guard is active but no disable_point debuff exists
- **THEN** the buff SHALL have no effect on gameplay (but still occupies a buff slot)

### Requirement: Type Guard buff (type_guard)
The system SHALL provide a type_guard buff (pre_hero_turn_buff, ALWAYS lifecycle, price 5). When set, the buff SHALL randomly select 1 dice type (duizi, shunzi, tongse, tongdui, tongshun) at the start of each stage and grant immunity to the corresponding disable_type debuff for that stage. The selected type SHALL be displayed in the buff tooltip. When a disable_type debuff would set the multiplier of the immune type to 0%, the type_guard SHALL prevent that reduction and the multiplier SHALL remain at its normal value.

#### Scenario: Type guard blocks disable type debuff
- **WHEN** type_guard is active with immune type=duizi and disable_duizi debuff is also active
- **THEN** the duizi multiplier SHALL remain at its normal value (not set to 0%)
- **AND** other disabled types SHALL still have multiplier set to 0%

#### Scenario: Type guard selects random type each stage
- **WHEN** a new stage starts and type_guard is active
- **THEN** a random dice type SHALL be selected as the immune type for this stage

### Requirement: Score Shield buff (score_shield)
The system SHALL provide a score_shield buff (pre_enemy_turn_buff, ALWAYS lifecycle, price 7). When any debuff would reduce `Current.total_score` by a percentage (current_score_down, slime_current_score_down, power_current_score_down), the score_shield SHALL halve the reduction amount. The final deduction SHALL be `int(original_deduction / 2)`.

#### Scenario: Score shield halves current_score_down
- **WHEN** score_shield is active and current_score_down debuff would deduct 3% of total_score
- **THEN** the actual deduction SHALL be int(3% / 2) = 1% of total_score

#### Scenario: Score shield halves slime_current_score_down
- **WHEN** score_shield is active and slime_current_score_down would deduct 0.5% per slime
- **THEN** the actual deduction per slime SHALL be int(0.5% / 2) = 0.25% of total_score

#### Scenario: Score shield halves power_current_score_down
- **WHEN** score_shield is active and power_current_score_down would deduct 10% of total_score
- **THEN** the actual deduction SHALL be int(10% / 2) = 5% of total_score

#### Scenario: Score shield does not affect attack score
- **WHEN** score_shield is active and the player attacks normally
- **THEN** the attack score SHALL NOT be modified by score_shield

### Requirement: Sturdy buff (sturdy)
The system SHALL provide a sturdy buff (pre_hero_turn_buff, ALWAYS lifecycle, price 5). When set, the buff SHALL ensure `Current.player_defense` never drops below 1. Any debuff or effect that would reduce defense to 0 or below SHALL instead set it to 1.

#### Scenario: Sturdy prevents defense from reaching zero
- **WHEN** sturdy is active and fragile debuff would reduce defense from 1 to 0
- **THEN** `Current.player_defense` SHALL be 1 instead of 0

#### Scenario: Sturdy with armor break
- **WHEN** sturdy is active and armor_break reduces defense by 2 from an initial value of 2
- **THEN** `Current.player_defense` SHALL be 1 (not 0)

#### Scenario: Sturdy does not increase defense
- **WHEN** sturdy is active and defense is already 3
- **THEN** `Current.player_defense` SHALL remain 3 (sturdy only prevents going below 1)

#### Scenario: Sturdy with iron_wall
- **WHEN** sturdy and iron_wall are both active and fragile reduces defense by 3 from 3
- **THEN** `Current.player_defense` SHALL be 1 (sturdy floor applies after all reductions)
