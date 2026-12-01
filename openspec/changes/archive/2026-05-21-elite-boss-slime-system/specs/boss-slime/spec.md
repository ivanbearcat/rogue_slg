## ADDED Requirements

### Requirement: Boss slime spawns at stage 12
The system SHALL spawn exactly 1 boss slime at the start of stage 12. The boss slime SHALL be placed on a random empty grid cell within the 7x7 board.

#### Scenario: Stage 12 boss slime spawn
- **WHEN** stage 12 begins (after stage transition completes)
- **THEN** 1 boss slime SHALL appear on a random empty grid cell with a random dice color and point value

### Requirement: Boss slime has fixed dice-type gate
The system SHALL assign each boss slime a dice-type gate of either 3-tongdui (3-dice same-color pair) or 3-tongshun (3-dice same-color straight), selected randomly when the boss slime spawns.

#### Scenario: Boss slime gate assignment
- **WHEN** a boss slime spawns
- **THEN** it SHALL be assigned either 3-tongdui or 3-tongshun as its gate type, selected uniformly at random

### Requirement: Boss slime applies boss debuff on spawn
The system SHALL immediately apply 1 random debuff from boss_debuff.json when a boss slime spawns. The debuff SHALL be registered with the ELITE lifecycle type.

#### Scenario: Boss slime debuff application
- **WHEN** a boss slime spawns
- **THEN** 1 random debuff from boss_debuff.json SHALL be applied to the player
- **AND** the debuff SHALL be registered with BuffSystem lifecycle type ELITE

### Requirement: Boss slime debuff removed on kill
The system SHALL remove the boss slime's associated debuff when the boss slime is killed. All debuffs registered with ELITE lifecycle type SHALL be cleared.

#### Scenario: Boss slime killed with matching gate
- **WHEN** a boss slime is killed (its dice-type gate condition is satisfied in an attack)
- **THEN** all debuffs with ELITE lifecycle type SHALL be cleared from BuffSystem
- **AND** a visual "BOSS击杀!" feedback SHALL be displayed

### Requirement: Boss slime moves each turn
The system SHALL move each boss slime 1 grid cell per turn during the enemy turn phase. The movement direction SHALL be randomly selected from the 4 cardinal directions (up/down/left/right). If the target cell is occupied by another slime or hero, or is outside the 7x7 grid, the boss slime SHALL not move.

#### Scenario: Boss slime moves to empty adjacent cell
- **WHEN** the enemy turn phase processes and the randomly selected direction leads to an empty, in-bounds cell
- **THEN** the boss slime SHALL move to that cell

#### Scenario: Boss slime blocked by obstacle
- **WHEN** the enemy turn phase processes and the randomly selected direction leads to an occupied or out-of-bounds cell
- **THEN** the boss slime SHALL stay in its current position

### Requirement: Boss slime visual identification
The system SHALL display boss slimes with a deep purple outline color `Color(18.892, 0, 18.892)` using the existing shader highlight system (is_high_light=true). Boss slimes SHALL be visually distinct from elite slimes (red), energy slimes (cyan), and coin slimes (yellow).

#### Scenario: Boss slime visual appearance
- **WHEN** a boss slime is on the board
- **THEN** it SHALL display with a deep purple outline glow using the shader highlight system

### Requirement: Boss slime tooltip
The system SHALL display a tooltip when the player hovers over a boss slime. The tooltip SHALL show: (1) the boss debuff description, (2) the required dice-type gate (e.g., "需要: 3个同对"), (3) the boss slime's dice point and color.

#### Scenario: Hovering over boss slime
- **WHEN** the player hovers the mouse over a boss slime
- **THEN** a tooltip SHALL appear showing the boss debuff description, required gate type, and the boss slime's dice info

### Requirement: Boss slime survives non-gate attacks
The system SHALL NOT kill a boss slime when the player attacks it but the dice-type gate condition is not satisfied. Normal slimes in the attack range SHALL still be killed normally. The boss slime's dice SHALL NOT participate in scoring for that attack.

#### Scenario: Attack without matching gate
- **WHEN** the player attacks and the boss slime is in range but the dice-type gate is not satisfied
- **THEN** the boss slime SHALL survive
- **AND** normal slimes in range SHALL be killed normally
- **AND** the boss slime's dice SHALL NOT be included in the scoring calculation

### Requirement: Boss slime participates in scoring when gate is met
The system SHALL include the boss slime's dice in the scoring calculation when the dice-type gate condition is satisfied and the boss slime is killed. The boss slime's dice SHALL contribute to the dice-type combination just like a normal slime.

#### Scenario: Attack with matching gate
- **WHEN** the player attacks and the boss slime is in range AND the dice-type gate is satisfied (the boss slime's dice participates in the gate-forming combination)
- **THEN** the boss slime SHALL be killed
- **AND** the boss slime's dice SHALL be included in the scoring calculation normally
