## ADDED Requirements

### Requirement: dice_mastery buff provides tiered dice type count bonus
The system SHALL provide a `dice_mastery` buff (post_attack_buff, ALWAYS lifecycle, price 7, rare rarity, resonance family). When `process_buff()` is called after an attack, the buff SHALL check `Current.dice_type_count` and apply a tiered bonus: if `dice_type_count >= 3`, bonus = 60%; else if `dice_type_count >= 2`, bonus = 30%; otherwise no bonus. The bonus SHALL be calculated as `Current.once_total_score × bonus_percent`. If the bonus is greater than 0, the buff SHALL add it to `Current.total_score` and display a float number effect.

#### Scenario: Three or more dice types triggered
- **WHEN** `process_buff()` is called and `Current.dice_type_count` is 3 and `Current.once_total_score` is 1000
- **THEN** the buff SHALL add `int(1000 × 0.60) = 600` to `Current.total_score`
- **AND** a float number effect SHALL display "600"

#### Scenario: Exactly two dice types triggered
- **WHEN** `process_buff()` is called and `Current.dice_type_count` is 2 and `Current.once_total_score` is 1000
- **THEN** the buff SHALL add `int(1000 × 0.30) = 300` to `Current.total_score`

#### Scenario: Only one or no dice type triggered
- **WHEN** `process_buff()` is called and `Current.dice_type_count` is 1
- **THEN** the buff SHALL NOT modify `Current.total_score`

#### Scenario: dice_mastery uses public lock during processing
- **WHEN** `process_buff()` is called and the dice type count meets a threshold
- **THEN** `"dice_mastery_buff"` SHALL be appended to `Current.public_lock_array` during calculation and removed after `Current.total_score` is updated

#### Scenario: dice_mastery tags are correct
- **WHEN** `dice_mastery` is loaded from `buff.json`
- **THEN** its `tags` array SHALL contain `["on_attack", "color", "threshold", "aggression", "rare"]`

#### Scenario: dice_mastery is in resonance family
- **WHEN** `dice_mastery` is loaded from `buff.json`
- **THEN** its `family` field SHALL be `"resonance"`
