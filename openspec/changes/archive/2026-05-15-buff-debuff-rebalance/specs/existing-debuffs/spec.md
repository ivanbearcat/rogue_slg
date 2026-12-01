## MODIFIED Requirements

### Requirement: Current score down debuff magnitude
The current_score_down debuff SHALL change from reducing 5% of total_score per turn to reducing 3% of total_score per turn.

#### Scenario: 3% reduction per turn
- **WHEN** current_score_down debuff activates and total_score is 500
- **THEN** total_score is reduced by int(500 × 0.03) = 15

### Requirement: Slime current score down debuff scaling
The slime_current_score_down debuff SHALL change from reducing 1 point per slime (flat) to reducing 0.5% of total_score per slime (percentage-based, scaling with game progress).

#### Scenario: 5 slimes on field
- **WHEN** slime_current_score_down debuff activates with 5 slimes on field and total_score is 1000
- **THEN** total_score is reduced by int(1000 × 5 × 0.005) = 25

#### Scenario: 3 slimes on field
- **WHEN** slime_current_score_down debuff activates with 3 slimes on field and total_score is 200
- **THEN** total_score is reduced by int(200 × 3 × 0.005) = 3

## REMOVED Requirements

### Requirement: Move current score down debuff
**Reason**: The flat -2 per movement step is too weak to be meaningful in later stages where target scores are 1000+
**Migration**: No direct replacement; move_down debuff (movement -1) already provides a meaningful movement penalty

## ADDED Requirements

### Requirement: Disable none and no attack buffs cleanup
The disable_none_buff.gd and no_attack_buff.gd script files SHALL be deleted as they reference the removed "none" dice type which no longer exists in the game.

#### Scenario: Dead code removed
- **WHEN** the game loads
- **THEN** disable_none_buff.gd and no_attack_buff.gd files do not exist in the scripts/buff/ directory
