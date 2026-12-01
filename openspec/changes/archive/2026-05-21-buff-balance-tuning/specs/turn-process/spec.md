## MODIFIED Requirements

### Requirement: Dice decay debuff triggers every 2 rounds
The dice_decay debuff (pre_enemy_turn_buff, STAGE lifecycle) SHALL decrease all point base scores by 1 (minimum 1) only on **even** round numbers (2, 4, 6, 8, 10). On odd round numbers (1, 3, 5, 7, 9), the debuff SHALL NOT modify base scores. The minimum base score after decay SHALL be 1 (not 0).

#### Scenario: Dice decay on even round
- **WHEN** dice_decay process_buff() runs on round 2 and all base scores are 10
- **THEN** all base scores SHALL become 9

#### Scenario: Dice decay on odd round
- **WHEN** dice_decay process_buff() runs on round 3 and all base scores are 9
- **THEN** all base scores SHALL remain 9 (no reduction on odd rounds)

#### Scenario: Dice decay minimum floor
- **WHEN** dice_decay process_buff() runs on an even round and a base score is 1
- **THEN** that base score SHALL remain 1 (minimum floor)

#### Scenario: Dice decay over full game
- **WHEN** dice_decay is active for 10 rounds
- **THEN** base scores SHALL be reduced by 5 total (on rounds 2, 4, 6, 8, 10)

### Requirement: Current score down debuff reduced to 2%
The current_score_down debuff (pre_enemy_turn_buff, STAGE lifecycle) SHALL reduce `Current.total_score` by 2% (not 3%) each time process_buff() is called. The deduction SHALL be `int(Current.total_score * 0.02)`.

#### Scenario: Score down 2% per round
- **WHEN** current_score_down process_buff() runs and `Current.total_score` is 1000
- **THEN** the deduction SHALL be int(1000 * 0.02) = 20

#### Scenario: Score down cumulative over 10 rounds
- **WHEN** current_score_down runs for 10 rounds starting from total_score=1000
- **THEN** the total cumulative loss SHALL be approximately 18% (vs 26% at 3%)

## ADDED Requirements

### Requirement: Attack score down boss debuff reduced to 15%
The attack_score_down boss debuff (post_attack_buff, STAGE lifecycle) SHALL reduce each attack's score by 15% (not 20%). The deduction SHALL be `int(Current.once_total_score * 0.15)`.

#### Scenario: Attack score down 15%
- **WHEN** attack_score_down is active and once_total_score is 200
- **THEN** the deduction SHALL be int(200 * 0.15) = 30

#### Scenario: Attack score down with kill combo buff
- **WHEN** attack_score_down is active and kill_combo adds 30 points
- **THEN** the 15% deduction SHALL apply to once_total_score only (not to buff additions)

### Requirement: Score cap debuff increased to 40%
The score_cap debuff (post_attack_buff, STAGE lifecycle) SHALL cap each attack's total score at 40% (not 30%) of `Current.target_score`. If `Current.once_total_score` plus all buff additions exceeds `int(Current.target_score * 0.40)`, the excess SHALL be deducted.

#### Scenario: Score cap at 40%
- **WHEN** score_cap is active, target_score is 1500, and total attack score is 700
- **THEN** the cap SHALL be int(1500 * 0.40) = 600
- **AND** the excess of 100 SHALL be deducted

#### Scenario: Score cap not triggered
- **WHEN** score_cap is active, target_score is 1500, and total attack score is 500
- **THEN** no deduction SHALL occur (500 < 600)
