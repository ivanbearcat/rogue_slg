## ADDED Requirements

### Requirement: slime_kill_empower buff provides kill-based multiplier bonus
The system SHALL provide a `slime_kill_empower` buff (post_attack_buff, ALWAYS lifecycle, price 7, rare rarity, swarm family). When `process_buff()` is called after an attack, the buff SHALL calculate `Current.slime_die_sum × 1% × Current.once_total_score` as the bonus score. If `slime_die_sum` is greater than 0, the buff SHALL add the bonus to `Current.total_score` and display a float number effect. If `slime_die_sum` is 0, the buff SHALL NOT add any bonus.

#### Scenario: Kill-based multiplier with multiple kills
- **WHEN** `process_buff()` is called and `Current.slime_die_sum` is 3 and `Current.once_total_score` is 1000
- **THEN** the buff SHALL add `int(1000 × 3 × 0.01) = 30` to `Current.total_score`
- **AND** a float number effect SHALL display "30"

#### Scenario: No kills this attack
- **WHEN** `process_buff()` is called and `Current.slime_die_sum` is 0
- **THEN** the buff SHALL NOT modify `Current.total_score`

#### Scenario: Kill-based multiplier uses public lock
- **WHEN** `process_buff()` is called and `Current.slime_die_sum` is greater than 0
- **THEN** `"slime_kill_empower_buff"` SHALL be appended to `Current.public_lock_array` during calculation and removed after `Current.total_score` is updated

#### Scenario: slime_kill_empower tags are correct
- **WHEN** `slime_kill_empower` is loaded from `buff.json`
- **THEN** its `tags` array SHALL contain `["on_kill", "slime_count", "linear", "aggression", "rare"]`

#### Scenario: slime_kill_empower is in swarm family
- **WHEN** `slime_kill_empower` is loaded from `buff.json`
- **THEN** its `family` field SHALL be `"swarm"`
