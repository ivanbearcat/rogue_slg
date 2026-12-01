## MODIFIED Requirements

### Requirement: Elite slime killed with matching gate
When an elite slime is killed (its dice-type gate condition is satisfied in an attack), all debuffs with ELITE lifecycle type SHALL be cleared from BuffSystem and a visual "精英击杀!" feedback SHALL be displayed. When the gate condition is NOT satisfied, the elite slime SHALL survive and its dice SHALL still participate in dice-type scoring.

#### Scenario: Elite slime killed — gate satisfied
- **WHEN** an elite slime's gate condition is satisfied during an attack
- **THEN** the elite slime SHALL die
- **AND** all debuffs with ELITE lifecycle type SHALL be cleared
- **AND** a visual "精英击杀!" feedback SHALL be displayed

#### Scenario: Elite slime survives — gate not satisfied
- **WHEN** an elite slime's gate condition is NOT satisfied during an attack
- **THEN** the elite slime SHALL survive (not play death animation)
- **AND** the elite slime's dice SHALL still participate in dice-type scoring
- **AND** the elite slime SHALL remain on the board for future attacks
- **AND** the ELITE debuff SHALL NOT be cleared

### Requirement: Elite slime moves each turn
The system SHALL move each elite slime 1 grid cell per turn during the enemy turn phase. The movement direction SHALL be randomly selected from the 4 cardinal directions. The elite slime SHALL NOT move onto a grid cell occupied by another slime or the hero.

#### Scenario: Elite slime moves to empty adjacent cell
- **WHEN** the enemy turn phase begins
- **AND** a randomly selected adjacent cell is within the 7x7 grid
- **AND** the target cell is not occupied by another slime or the hero
- **THEN** the elite slime SHALL move to the target cell

#### Scenario: Elite slime cannot move (blocked)
- **WHEN** the enemy turn phase begins
- **AND** all adjacent cells are occupied or out of bounds
- **THEN** the elite slime SHALL remain in its current position