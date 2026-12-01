## ADDED Requirements

### Requirement: Dice-type gate check for elite/boss slimes
The system SHALL check whether an attack satisfies the dice-type gate condition for each elite/boss slime in the attack range. The gate condition is satisfied if and only if: (1) the elite/boss slime is in the attack range, AND (2) there exists a dice-type combination that includes the elite/boss slime's dice and meets the required gate type and count.

#### Scenario: Elite slime with 3-duizi gate satisfied
- **WHEN** an elite slime with gate type 3-duizi is in the attack range
- **AND** the attack includes at least 2 other slimes with the same point value as the elite slime
- **AND** the elite slime's dice participates in the 3-duizi combination
- **THEN** the gate condition SHALL be satisfied for that elite slime

#### Scenario: Elite slime with 2-tongdui gate satisfied
- **WHEN** an elite slime with gate type 2-tongdui is in the attack range
- **AND** the attack includes at least 1 other slime with the same color AND same point value as the elite slime
- **AND** the elite slime's dice participates in the 2-tongdui combination
- **THEN** the gate condition SHALL be satisfied for that elite slime

#### Scenario: Elite slime gate not satisfied
- **WHEN** an elite slime is in the attack range but no dice-type combination including the elite slime's dice meets the required gate type and count
- **THEN** the gate condition SHALL NOT be satisfied for that elite slime

### Requirement: Gate check must include elite/boss dice in combination
The system SHALL verify that the elite/boss slime's dice is a member of the dice-type combination that satisfies the gate. It is NOT sufficient for the gate type to exist among the attack dice if the elite/boss slime's dice is not part of that combination.

#### Scenario: Gate type exists but elite dice not in combination
- **WHEN** an elite slime with gate 3-duizi and dice [red, 3] is in the attack range
- **AND** 3 other slimes with point value 5 form a 3-duizi combination
- **AND** the elite slime's [red, 3] is NOT part of any duizi combination
- **THEN** the gate condition SHALL NOT be satisfied

#### Scenario: Gate type exists and elite dice is in combination
- **WHEN** an elite slime with gate 3-duizi and dice [red, 3] is in the attack range
- **AND** 2 other slimes with point value 3 exist in the attack range
- **AND** the elite slime's [red, 3] participates in the 3-duizi combination
- **THEN** the gate condition SHALL be satisfied

### Requirement: Gate check algorithm
The system SHALL implement a gate check method in ScoringAlgorithm that takes: (1) the attack slime array info, (2) the elite/boss slime's dice info, (3) the required gate type, (4) the required gate count. The method SHALL return whether a valid combination exists.

#### Scenario: Gate check for 3-duizi
- **WHEN** gate check is called with gate_type="duizi", gate_count=3, elite_dice=[red, 3]
- **AND** attack dice include [red, 3], [blue, 3], [green, 3], [yellow, 5]
- **THEN** the method SHALL return true (3 dice with point=3 including the elite dice)

#### Scenario: Gate check for 2-tongshun
- **WHEN** gate check is called with gate_type="tongshun", gate_count=2, elite_dice=[red, 3]
- **AND** attack dice include [red, 3], [red, 4], [blue, 5]
- **THEN** the method SHALL return true (2 same-color consecutive dice [red,3]+[red,4] including the elite dice)

#### Scenario: Gate check for 3-tongdui (boss)
- **WHEN** gate check is called with gate_type="tongdui", gate_count=3, boss_dice=[blue, 4]
- **AND** attack dice include [blue, 4], [blue, 4], [blue, 4], [red, 2]
- **THEN** the method SHALL return true (3 same-color same-point dice including the boss dice)

#### Scenario: Gate check fails when count not met
- **WHEN** gate check is called with gate_type="duizi", gate_count=3, elite_dice=[red, 3]
- **AND** attack dice include [red, 3], [blue, 3], [yellow, 5]
- **THEN** the method SHALL return false (only 2 dice with point=3, need 3)

### Requirement: Gate check integrates with attack flow
The system SHALL perform the gate check during the skill_attack() flow, after dice-type scoring is calculated but before slimes are killed. If the gate is satisfied, the elite/boss slime is included in the killed slimes. If not, the elite/boss slime is excluded from killed slimes but its dice SHALL still participate in scoring.

#### Scenario: Attack with elite slime gate satisfied
- **WHEN** skill_attack() is called and an elite slime is in range with its gate satisfied
- **THEN** the elite slime SHALL be killed along with other slimes
- **AND** the elite slime's dice SHALL be included in scoring

#### Scenario: Attack with elite slime gate not satisfied
- **WHEN** skill_attack() is called and an elite slime is in range but its gate is NOT satisfied
- **THEN** the elite slime SHALL survive
- **AND** normal slimes in range SHALL be killed
- **AND** the elite slime's dice SHALL still participate in scoring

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
