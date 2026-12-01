## ADDED Requirements

### Requirement: Life slime triggers on HP threshold crossing
The system SHALL trigger life slime creation only when player HP crosses the threshold from above 3 to 3 or below (i.e., `hp_before > 3` and `player_hp <= 3` after damage). The system SHALL NOT trigger life slime when HP was already ≤3 before the damage was applied.

#### Scenario: HP drops from 4 to 3
- **WHEN** player HP is 4 before damage
- **AND** damage causes HP to drop to 3
- **AND** life slime has not been spawned this stage
- **THEN** life slime SHALL be created

#### Scenario: HP drops from 5 to 3
- **WHEN** player HP is 5 before damage
- **AND** damage causes HP to drop to 3
- **AND** life slime has not been spawned this stage
- **THEN** life slime SHALL be created

#### Scenario: HP already at 3 and takes more damage
- **WHEN** player HP is 3 before damage
- **AND** damage causes HP to drop to 2
- **AND** life slime has not been spawned this stage
- **THEN** life slime SHALL NOT be created

#### Scenario: HP at 2 and takes damage
- **WHEN** player HP is 2 before damage
- **AND** damage causes HP to drop to 1
- **AND** life slime has not been spawned this stage
- **THEN** life slime SHALL NOT be created

### Requirement: Elite/boss slime dice participate in scoring even when gate fails
When an elite or boss slime's gate condition is not satisfied during an attack, the elite/boss slime's dice SHALL still participate in dice-type scoring calculations. The elite/boss slime SHALL survive (not die), but its dice contribution to score combinations SHALL be preserved.

#### Scenario: Elite slime gate fails but dice contribute to score
- **WHEN** an elite slime with dice [red, 3] and gate 3-duizi is in the attack range
- **AND** there are only 2 slimes with point value 3 (not enough for 3-duizi gate)
- **AND** the elite slime's dice [red, 3] forms a valid scoring combination with other dice
- **THEN** the elite slime's dice SHALL be included in the scoring calculation
- **AND** the resulting score SHALL reflect the elite slime's dice contribution
- **AND** the elite slime SHALL survive (not die)

#### Scenario: Boss slime gate fails but dice contribute to score
- **WHEN** a boss slime with dice [blue, 5] and gate 3-tongdui is in the attack range
- **AND** there is no other [blue, 5] dice to form tongdui
- **AND** the boss slime's dice [blue, 5] contributes to a tongse (same-color) combination
- **THEN** the boss slime's dice SHALL be included in the scoring calculation
- **AND** the resulting score SHALL reflect the boss slime's dice contribution
- **AND** the boss slime SHALL survive (not die)

#### Scenario: Elite slime gate passes and dice contribute to score
- **WHEN** an elite slime's gate condition is satisfied
- **THEN** the elite slime's dice SHALL be included in scoring
- **AND** the elite slime SHALL die

#### Scenario: Surviving elite/boss slime can participate in next attack
- **WHEN** an elite/boss slime survives an attack because its gate was not satisfied
- **AND** the player attacks again in a later turn including the same elite/boss slime
- **THEN** the elite/boss slime's dice SHALL again participate in scoring
- **AND** the gate check SHALL be performed again for the new attack
