## ADDED Requirements

### Requirement: Dice master buff
The system SHALL provide a dice_master buff (post_attack_buff, ALWAYS lifecycle, price 7). When the attack triggers 2 or more different dice type combinations (excluding "none"), the buff SHALL add 50% of once_total_score as bonus.

#### Scenario: Two dice types triggered
- **WHEN** player attacks and the scoring result contains 2 different dice types (e.g., duizi + shunzi)
- **THEN** bonus score = once_total_score × 0.50

#### Scenario: Three dice types triggered
- **WHEN** player attacks and the scoring result contains 3 different dice types
- **THEN** bonus score = once_total_score × 0.50 (same bonus, not stacking per type)

#### Scenario: Only one dice type
- **WHEN** player attacks and the scoring result contains only 1 dice type
- **THEN** no bonus score is added

#### Scenario: All dice are "none" type
- **WHEN** player attacks and no dice form any combination (all "none")
- **THEN** no bonus score is added

### Requirement: Drop hunter buff
The system SHALL provide a drop_hunter buff (pre_attack_buff, ALWAYS lifecycle, price 5). When the drop slot contains a dice (Current.drop_slot_dice != null) at the time of attack, the buff SHALL add 15% of once_total_score as bonus after the attack.

#### Scenario: Drop slot has dice
- **WHEN** player attacks while Current.drop_slot_dice is not null
- **THEN** bonus score = once_total_score × 0.15

#### Scenario: Drop slot is empty
- **WHEN** player attacks while Current.drop_slot_dice is null
- **THEN** no bonus score is added

### Requirement: Combo storm buff
The system SHALL provide a combo_storm buff (post_attack_buff, ALWAYS lifecycle, price 5). When the player attacked in the previous turn (Current.last_turn_attacked == true), the buff SHALL add 20% of once_total_score as bonus.

#### Scenario: Attacked last turn
- **WHEN** player attacks and Current.last_turn_attacked is true
- **THEN** bonus score = once_total_score × 0.20

#### Scenario: Did not attack last turn
- **WHEN** player attacks and Current.last_turn_attacked is false
- **THEN** no bonus score is added

#### Scenario: First turn of a stage
- **WHEN** player attacks on the first turn of a stage
- **THEN** Current.last_turn_attacked is false, no bonus

### Requirement: Color resonance buff
The system SHALL provide a color_resonance buff (post_attack_buff, ALWAYS lifecycle, price 7). When ALL slimes in the attack range share the same color, the buff SHALL add 30% of once_total_score as bonus.

#### Scenario: All same color
- **WHEN** player attacks 3 slimes and all are red
- **THEN** bonus score = once_total_score × 0.30

#### Scenario: Mixed colors
- **WHEN** player attacks 3 slimes with 2 red and 1 blue
- **THEN** no bonus score is added

#### Scenario: Single slime
- **WHEN** player attacks 1 slime (trivially all same color)
- **THEN** bonus score = once_total_score × 0.30

### Requirement: Late bloom buff
The system SHALL provide a late_bloom buff (post_attack_buff, ALWAYS lifecycle, price 5). When the current round number (Current.count_round) is 7 or higher, the buff SHALL add 25% of once_total_score as bonus.

#### Scenario: Round 7 or later
- **WHEN** player attacks on round 7, 8, 9, or 10
- **THEN** bonus score = once_total_score × 0.25

#### Scenario: Round 6 or earlier
- **WHEN** player attacks on round 1-6
- **THEN** no bonus score is added

### Requirement: Position master buff
The system SHALL provide a position_master buff (post_attack_buff, ALWAYS lifecycle, price 5). The buff SHALL add 3% of once_total_score per slime in the attack range (Current.skill_attack_range) as bonus.

#### Scenario: 3 slimes in range
- **WHEN** player attacks and Current.skill_attack_range contains 3 slimes
- **THEN** bonus score = once_total_score × 3 × 0.03 = once_total_score × 9%

#### Scenario: 5 slimes in range
- **WHEN** player attacks and Current.skill_attack_range contains 5 slimes
- **THEN** bonus score = once_total_score × 5 × 0.03 = once_total_score × 15%

### Requirement: Drop bonus buff
The system SHALL provide a drop_bonus buff (post_attack_buff, ALWAYS lifecycle, price 5). For each dice that was dropped (not part of any scoring combination) in the attack, the buff SHALL increase a random point's base score by 1.

#### Scenario: 2 dice dropped
- **WHEN** player attacks and 2 dice were not part of any scoring combination
- **THEN** 2 random point base scores each increase by 1 (could be same point twice)

#### Scenario: No dice dropped
- **WHEN** player attacks and all dice were part of scoring combinations
- **THEN** no base score increases

#### Scenario: 3 dice dropped
- **WHEN** player attacks and 3 dice were dropped
- **THEN** 3 random point base scores each increase by 1

### Requirement: Coin resonance buff
The system SHALL provide a coin_resonance buff (post_attack_buff, ALWAYS lifecycle, price 5). The buff SHALL add 3% of once_total_score per alive coin slime on the field as bonus.

#### Scenario: 2 coin slimes alive
- **WHEN** player attacks and 2 coin slimes are alive on the field
- **THEN** bonus score = once_total_score × 2 × 0.03 = once_total_score × 6%

#### Scenario: No coin slimes alive
- **WHEN** player attacks and no coin slimes are alive on the field
- **THEN** no bonus score is added

### Requirement: Last turn attacked tracking
The system SHALL track whether the player attacked in the previous turn via Current.last_turn_attacked boolean variable. It SHALL be set to true when skill_attack() completes, and reset to false at the start of each turn in _turn_clean().

#### Scenario: Player attacks then skips
- **WHEN** player attacks on turn 3, then skips turn 4
- **THEN** on turn 4, last_turn_attacked is false (reset at turn 4 start)

#### Scenario: Player attacks consecutive turns
- **WHEN** player attacks on turn 3 and turn 4
- **THEN** on turn 4 attack, last_turn_attacked is true
