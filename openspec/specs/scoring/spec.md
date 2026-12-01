## MODIFIED Requirements

### Requirement: Scoring algorithm gate check integration
The ScoringAlgorithm SHALL provide a static method `check_gate(attack_slime_array_info, target_dice, gate_type, gate_count)` that checks whether a dice-type combination including the target dice satisfies the gate condition. This method SHALL be called during skill_attack() for each elite/boss slime in the attack range.

#### Scenario: Gate check called during attack
- **WHEN** skill_attack() processes an attack that includes an elite/boss slime
- **THEN** ScoringAlgorithm.check_gate() SHALL be called with the elite/boss slime's dice info, gate type, and gate count

#### Scenario: Gate check returns true
- **WHEN** check_gate() finds a valid combination including the target dice
- **THEN** the elite/boss slime SHALL be included in killed slimes and its dice SHALL participate in scoring

#### Scenario: Gate check returns false
- **WHEN** check_gate() does not find a valid combination including the target dice
- **THEN** the elite/boss slime SHALL survive and its dice SHALL still participate in scoring
