## MODIFIED Requirements

### Requirement: Slime base score increase buff behavior
The slime_base_score_increase buff SHALL change from "random +1 base score per killed slime" to "killed slime's dice point base score +1 per killed slime". For each slime killed in the attack, the base score corresponding to that slime's dice_point SHALL increase by 1.

#### Scenario: Kill red slime with point 3
- **WHEN** player kills a slime with dice_point==3 with slime_base_score_increase buff active
- **THEN** Current.three_score increases by 1

#### Scenario: Kill 2 slimes with different points
- **WHEN** player kills a slime with point 3 and a slime with point 5
- **THEN** Current.three_score increases by 1 and Current.five_score increases by 1

#### Scenario: Kill 2 slimes with same point
- **WHEN** player kills 2 slimes both with dice_point==3
- **THEN** Current.three_score increases by 2

### Requirement: Slime percent score increase buff behavior
The slime_percent_score_increase buff SHALL change from "random +2% multiplier per killed slime (with int() truncation bug)" to "killed slime's color corresponding dice type +2% per killed slime". The color-to-dice-type mapping SHALL be: red→tongdui, yellow→shunzi, green→tongse, blue→tongshun.

#### Scenario: Kill red slime
- **WHEN** player kills a red slime with slime_percent_score_increase buff active
- **THEN** Current.tongdui_percent increases by 2

#### Scenario: Kill green slime
- **WHEN** player kills a green slime with slime_percent_score_increase buff active
- **THEN** Current.tongse_percent increases by 2

#### Scenario: Kill 2 different colored slimes
- **WHEN** player kills a red slime and a green slime
- **THEN** Current.tongdui_percent increases by 2 and Current.tongse_percent increases by 2

## REMOVED Requirements

### Requirement: Attack coin slime score increase buff
**Reason**: Replaced by coin_resonance buff which provides a more interesting mechanic (alive coin slimes add score instead of killed coin slimes)
**Migration**: Use coin_resonance buff instead, which adds 3% per alive coin slime

### Requirement: Move current score increase buff
**Reason**: Replaced by position_master buff which provides a more interesting mechanic (coverage-based instead of path-length-based)
**Migration**: Use position_master buff instead, which adds 3% per slime in attack range

### Requirement: Attack over four/five/six buffs
**Reason**: Merged into single kill_combo buff with continuous scaling (5% per kill instead of steep thresholds)
**Migration**: Use kill_combo buff instead, which adds 5% per killed slime

## ADDED Requirements

### Requirement: Numerical adjustments to existing buffs
The following numerical adjustments SHALL be applied to existing buffs:
- slime_attack_score_increase: 2% per slime → 3% per slime
- attack_power_slime_score_increase: +10% target score → +15% target score
- power_attack_score_increase: +20% → +25%
- full_range_slime_double_score: +50% → +40%
- slime_sum_score_increase: +0.1% per slime × target → +0.15% per slime × target

#### Scenario: Slime attack score increase at 3%
- **WHEN** player attacks with 4 slimes on field and slime_attack_score_increase buff active
- **THEN** bonus = once_total_score × 4 × 0.03 = once_total_score × 12%

#### Scenario: Full range at 40%
- **WHEN** player attacks and all skill_attack_range positions have slimes with full_range_slime_double_score buff active
- **THEN** bonus = once_total_score × 0.40