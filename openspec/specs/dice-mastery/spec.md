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

### Requirement: dice_mastery buff provides tiered same-color kill bonus


The system SHALL provide a `dice_mastery` buff (post_attack_buff, ALWAYS lifecycle, price 7, resonance family) named "纯色精�?. When `process_buff()` is called after an attack, the buff SHALL count the maximum number of same-color slimes within `Current.skill_attack_range` by iterating `Current.all_enemy_array`, filtering to those whose `enemy_grid_index` is in `Current.skill_attack_range`, mapping each to a color via the slime scene-name-to-color dictionary (`{"slime_small": "green", "slime_small_red": "red", "slime_small_yellow": "yellow", "slime_small_blue": "blue"}`), and taking the largest color group size. The buff SHALL then apply a tiered bonus to `Current.once_total_score`: if the max same-color count is �?, bonus percent = 50%; else if �?, bonus percent = 30%; else if �?, bonus percent = 15%; otherwise no bonus. The bonus SHALL be calculated as `int(Current.once_total_score × bonus_percent)`. If the bonus is greater than 0, the buff SHALL add it to `Current.total_score` and display a float number effect.





#### Scenario: Five or more same-color slimes killed in range


- **WHEN** `process_buff()` is called and there are 5 green slimes within `Current.skill_attack_range` and `Current.once_total_score` is 1000


- **THEN** the buff SHALL add `int(1000 × 0.50) = 500` to `Current.total_score`


- **AND** a float number effect SHALL display "500"





#### Scenario: Exactly four same-color slimes killed in range


- **WHEN** `process_buff()` is called and there are 4 red slimes within `Current.skill_attack_range` and `Current.once_total_score` is 1000


- **THEN** the buff SHALL add `int(1000 × 0.30) = 300` to `Current.total_score`





#### Scenario: Exactly three same-color slimes killed in range


- **WHEN** `process_buff()` is called and there are 3 yellow slimes within `Current.skill_attack_range` and `Current.once_total_score` is 1000


- **THEN** the buff SHALL add `int(1000 × 0.15) = 150` to `Current.total_score`





#### Scenario: Fewer than three same-color slimes in range


- **WHEN** `process_buff()` is called and the maximum same-color count within `Current.skill_attack_range` is 2


- **THEN** the buff SHALL NOT modify `Current.total_score`





#### Scenario: Mixed colors with one color reaching threshold


- **WHEN** `process_buff()` is called and there are 3 blue slimes and 2 green slimes within `Current.skill_attack_range`


- **THEN** the buff SHALL use the blue count (3) as the max and apply the 15% bonus





#### Scenario: No slimes in attack range


- **WHEN** `process_buff()` is called and `Current.skill_attack_range` contains no slimes from `Current.all_enemy_array`


- **THEN** the buff SHALL NOT modify `Current.total_score`





#### Scenario: dice_mastery uses public lock during processing


- **WHEN** `process_buff()` is called and the same-color count meets a threshold


- **THEN** `"dice_mastery_buff"` SHALL be appended to `Current.public_lock_array` during calculation and removed after `Current.total_score` is updated





#### Scenario: dice_mastery buff_name and tooltip updated


- **WHEN** `dice_mastery` is loaded from `buff.json`


- **THEN** its `buff_name` field SHALL be `"纯色精�?`


- **AND** its `buff_tooltip` field SHALL describe the three-tier same-color kill bonus





#### Scenario: dice_mastery is in resonance family


- **WHEN** `dice_mastery` is loaded from `buff.json`


- **THEN** its `family` field SHALL be `"resonance"`
