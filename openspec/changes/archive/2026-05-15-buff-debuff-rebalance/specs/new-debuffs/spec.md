## ADDED Requirements

### Requirement: No drop slot debuff
The system SHALL provide a no_drop_slot debuff (pre_hero_turn_buff, STAGE lifecycle). When active, the drop slot SHALL be disabled — any dice that would be dropped SHALL be discarded instead of being available for selection. Current.drop_slot_dice SHALL always be null while this debuff is active.

#### Scenario: Dice would be dropped
- **WHEN** player attacks and dice are not part of scoring combinations with no_drop_slot debuff active
- **THEN** the drop selection UI does not appear, dropped dice are discarded, Current.drop_slot_dice remains null

#### Scenario: Existing drop slot dice
- **WHEN** no_drop_slot debuff is applied while Current.drop_slot_dice is not null
- **THEN** Current.drop_slot_dice SHALL be set to null

### Requirement: Score cap debuff
The system SHALL provide a score_cap debuff (post_attack_buff, STAGE lifecycle). When active, the single attack score (Current.once_total_score plus any post_attack bonus) SHALL not exceed 30% of Current.target_score. Any excess SHALL be discarded.

#### Scenario: Score exceeds cap
- **WHEN** player attacks and the total score from this attack would be 500, but target_score is 1000 (cap = 300)
- **THEN** the score added to total_score SHALL be 300

#### Scenario: Score below cap
- **WHEN** player attacks and the total score from this attack is 200, and target_score is 1000 (cap = 300)
- **THEN** the full 200 is added to total_score

### Requirement: Color chaos debuff
The system SHALL provide a color_chaos debuff (pre_enemy_turn_buff, STAGE lifecycle). Each turn, the debuff SHALL randomly select 1 color to have its spawn weight doubled, and 1 different color to have its spawn weight set to 0 (not spawned). The selection SHALL change each turn.

#### Scenario: Red boosted, blue suppressed
- **WHEN** color_chaos debuff activates for a turn and randomly selects red as boosted and blue as suppressed
- **THEN** red slime spawn weight is doubled, blue slime spawn weight is 0 for that turn's slime generation

#### Scenario: Weights reset each turn
- **WHEN** a new turn begins with color_chaos debuff active
- **THEN** previous turn's weight modifications are reset before applying new random selection

### Requirement: Dice decay debuff
The system SHALL provide a dice_decay debuff (pre_enemy_turn_buff, STAGE lifecycle). Each turn, the debuff SHALL reduce all 6 point base scores by 1, with a minimum of 1 per score.

#### Scenario: Scores above 1
- **WHEN** dice_decay activates and one_score=8, two_score=5, three_score=3
- **THEN** one_score=7, two_score=4, three_score=2

#### Scenario: Score at minimum
- **WHEN** dice_decay activates and one_score=1
- **THEN** one_score remains 1 (does not go below 1)

#### Scenario: All scores at 1
- **WHEN** dice_decay activates and all scores are 1
- **THEN** all scores remain 1

### Requirement: Drop penalty debuff
The system SHALL provide a drop_penalty debuff (post_attack_buff, STAGE lifecycle). For each dice that was dropped (not part of any scoring combination) in the attack, the debuff SHALL reduce Current.total_score by 3%.

#### Scenario: 2 dice dropped
- **WHEN** player attacks and 2 dice were dropped with drop_penalty debuff active
- **THEN** total_score is reduced by total_score × 2 × 0.03 = total_score × 6%

#### Scenario: No dice dropped
- **WHEN** player attacks and all dice were part of scoring combinations with drop_penalty debuff active
- **THEN** no score reduction
