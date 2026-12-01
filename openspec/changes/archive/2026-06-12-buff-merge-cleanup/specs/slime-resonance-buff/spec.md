## MODIFIED Requirements

### Requirement: Slime resonance buff provides score bonus based on total slime count
The system SHALL provide a `slime_resonance` buff (post_attack_buff, ALWAYS lifecycle, price 5, common rarity, swarm family). When `process_buff()` is called, the buff SHALL calculate `all_enemy_array.size() × 3% × Current.once_total_score` as the bonus score. If the slime count is greater than 0, the buff SHALL add the bonus to `Current.total_score` and display a float number effect. If the slime count is 0, the buff SHALL NOT add any bonus. After this change, `slime_resonance` SHALL be the sole linear slime-count attack multiplier buff in the swarm family, with `slime_attack_score_increase` removed.

#### Scenario: Slime resonance adds score when slimes exist on field
- **WHEN** `process_buff()` is called and `Current.all_enemy_array.size()` is 5 and `Current.once_total_score` is 1000
- **THEN** the buff SHALL add `int(1000 × 5 × 0.03) = 150` to `Current.total_score`
- **AND** a float number effect SHALL display "150"

#### Scenario: Slime resonance does nothing when no slimes exist
- **WHEN** `process_buff()` is called and `Current.all_enemy_array.size()` is 0
- **THEN** the buff SHALL NOT modify `Current.total_score`
- **AND** no float number effect SHALL be displayed

#### Scenario: Slime resonance uses public lock during processing
- **WHEN** `process_buff()` is called and the slime count is greater than 0
- **THEN** `"slime_resonance_buff"` SHALL be appended to `Current.public_lock_array` during calculation and removed after `Current.total_score` is updated

#### Scenario: slime_attack_score_increase no longer exists
- **WHEN** checking buff.json for `slime_attack_score_increase`
- **THEN** the entry SHALL NOT be present
