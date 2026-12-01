## MODIFIED Requirements

### Requirement: Gate check determines elite/boss death only, not scoring participation
The gate condition (`check_gate`) SHALL only determine whether an elite/boss slime dies. When the gate fails, the elite/boss slime's dice SHALL still participate in scoring alongside other slimes.

#### Scenario: Gate fails — elite/boss dice still contributes to scoring
- **WHEN** an elite/boss slime is in the attack range and its gate condition is not satisfied
- **THEN** the elite/boss slime SHALL survive (not die)
- **AND** the elite/boss slime's dice SHALL NOT be removed from `attack_slime_array_info`
- **AND** the elite/boss slime's dice SHALL participate in dice-type scoring normally

#### Scenario: Gate passes — elite/boss dies and dice participates in scoring
- **WHEN** an elite/boss slime is in the attack range and its gate condition is satisfied
- **THEN** the elite/boss slime SHALL die (play death animation)
- **AND** the elite/boss slime's dice SHALL participate in dice-type scoring
- **AND** the ELITE debuff SHALL be cleared via `clear_elite_buff`