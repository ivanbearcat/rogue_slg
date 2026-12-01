## ADDED Requirements

### Requirement: Elite slime spawns at specific stages
The system SHALL spawn exactly 1 elite slime at the start of stages 3, 6, and 9. The elite slime SHALL be placed on a random empty grid cell within the 7x7 board.

#### Scenario: Stage 3 elite slime spawn
- **WHEN** stage 3 begins (after stage transition completes)
- **THEN** 1 elite slime SHALL appear on a random empty grid cell with a random dice color and point value

#### Scenario: Stage 6 elite slime spawn
- **WHEN** stage 6 begins
- **THEN** 1 elite slime SHALL appear on a random empty grid cell with a random dice color and point value

#### Scenario: Stage 9 elite slime spawn
- **WHEN** stage 9 begins
- **THEN** 1 elite slime SHALL appear on a random empty grid cell with a random dice color and point value

#### Scenario: Non-elite stages have no elite slime
- **WHEN** stages 1, 2, 4, 5, 7, 8, 10, 11 begin
- **THEN** no elite slime SHALL be spawned

### Requirement: Elite slime has random dice-type gate
The system SHALL assign each elite slime a random dice-type gate from 5 possible types: 3-duizi (3-dice pair), 3-shunzi (3-dice straight), 3-tongse (3-dice same-color), 2-tongdui (2-dice same-color pair), 2-tongshun (2-dice same-color straight). The gate type SHALL be randomly selected when the elite slime spawns.

#### Scenario: Elite slime gate assignment
- **WHEN** an elite slime spawns
- **THEN** it SHALL be assigned one of [3-duizi, 3-shunzi, 3-tongse, 2-tongdui, 2-tongshun] as its gate type, selected uniformly at random

### Requirement: Elite slime applies debuff on spawn
The system SHALL immediately apply 1 random debuff from the curse debuff pool (debuffs marked with `is_curse_debuff: true` in debuff.json) when an elite slime spawns. The debuff SHALL be registered with the ELITE lifecycle type.

#### Scenario: Elite slime debuff application
- **WHEN** an elite slime spawns
- **THEN** 1 random debuff from the curse debuff pool SHALL be applied to the player
- **AND** the debuff SHALL be registered with BuffSystem lifecycle type ELITE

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
The system SHALL move each elite slime 1 grid cell per turn during the enemy turn phase. The movement direction SHALL be randomly selected from the 4 cardinal directions (up/down/left/right). If the target cell is occupied by another slime or hero, or is outside the 7x7 grid, the elite slime SHALL not move.

#### Scenario: Elite slime moves to empty adjacent cell
- **WHEN** the enemy turn phase processes and the randomly selected direction leads to an empty, in-bounds cell
- **THEN** the elite slime SHALL move to that cell

#### Scenario: Elite slime blocked by obstacle
- **WHEN** the enemy turn phase processes and the randomly selected direction leads to an occupied or out-of-bounds cell
- **THEN** the elite slime SHALL stay in its current position

### Requirement: Elite slime visual identification
The system SHALL display elite slimes with a red outline color `Color(18.892, 0, 0)` using the existing shader highlight system (is_high_light=true). Elite slimes SHALL be visually distinct from normal slimes, energy slimes (cyan), and coin slimes (yellow).

#### Scenario: Elite slime visual appearance
- **WHEN** an elite slime is on the board
- **THEN** it SHALL display with a red outline glow using the shader highlight system

### Requirement: Elite slime tooltip
The system SHALL display a tooltip when the player hovers over an elite slime. The tooltip SHALL show: (1) the debuff description, (2) the required dice-type gate (e.g., "需要: 3个对子"), (3) the elite slime's dice point and color.

#### Scenario: Hovering over elite slime
- **WHEN** the player hovers the mouse over an elite slime
- **THEN** a tooltip SHALL appear showing the debuff description, required gate type, and the elite slime's dice info

#### Scenario: Moving mouse away from elite slime
- **WHEN** the player moves the mouse away from an elite slime
- **THEN** the tooltip SHALL disappear

### Requirement: Elite slime survives non-gate attacks
The system SHALL NOT kill an elite slime when the player attacks it but the dice-type gate condition is not satisfied. Normal slimes in the attack range SHALL still be killed normally. The elite slime's dice SHALL NOT participate in scoring for that attack.

#### Scenario: Attack without matching gate
- **WHEN** the player attacks and the elite slime is in range but the dice-type gate is not satisfied
- **THEN** the elite slime SHALL survive
- **AND** normal slimes in range SHALL be killed normally
- **AND** the elite slime's dice SHALL NOT be included in the scoring calculation

### Requirement: Elite slime participates in scoring when gate is met
The system SHALL include the elite slime's dice in the scoring calculation when the dice-type gate condition is satisfied and the elite slime is killed. The elite slime's dice SHALL contribute to the dice-type combination just like a normal slime.

#### Scenario: Attack with matching gate
- **WHEN** the player attacks and the elite slime is in range AND the dice-type gate is satisfied (the elite slime's dice participates in the gate-forming combination)
- **THEN** the elite slime SHALL be killed
- **AND** the elite slime's dice SHALL be included in the scoring calculation normally
