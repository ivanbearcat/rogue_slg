## ADDED Requirements

### Requirement: Kill combo replaces attack_over_four/five/six
The system SHALL replace the three separate attack_over_four, attack_over_five, and attack_over_six buffs with a single kill_combo buff. The kill_combo buff SHALL add 5% of once_total_score per slime killed in the attack.

#### Scenario: Kill 3 slimes
- **WHEN** player attacks and kills 3 slimes with kill_combo buff active
- **THEN** bonus score = once_total_score × 3 × 0.05 = once_total_score × 15%

#### Scenario: Kill 6 slimes
- **WHEN** player attacks and kills 6 slimes with kill_combo buff active
- **THEN** bonus score = once_total_score × 6 × 0.05 = once_total_score × 30%

#### Scenario: Kill 1 slime
- **WHEN** player attacks and kills 1 slime with kill_combo buff active
- **THEN** bonus score = once_total_score × 1 × 0.05 = once_total_score × 5%

### Requirement: Kill combo uses post_attack_buff timing
The kill_combo buff SHALL be a post_attack_buff with ALWAYS lifecycle. It SHALL use Current.slime_die_sum to determine the number of killed slimes.

#### Scenario: Buff triggers after every attack
- **WHEN** player performs any attack with kill_combo buff active
- **THEN** the buff process_buff() runs after the attack, using slime_die_sum to calculate bonus

### Requirement: Old attack_over buffs removed
The system SHALL remove attack_over_four_buff.gd, attack_over_five_buff.gd, and attack_over_six_buff.gd script files. The corresponding entries in buff.json SHALL be removed.

#### Scenario: Old buffs no longer available
- **WHEN** the game loads buff.json
- **THEN** attack_over_four, attack_over_five, and attack_over_six entries are not present
