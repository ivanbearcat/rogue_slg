## ADDED Requirements

### Requirement: Drop slot SHALL store one dice for future scoring
The system SHALL maintain a drop slot with capacity of 1. The drop slot stores a single dice (color + point value) that participates in the next attack's scoring calculation. The drop slot starts empty at the beginning of each stage and is cleared when the stage ends.

#### Scenario: Drop slot is empty at stage start
- **WHEN** a new stage begins
- **THEN** the drop slot SHALL be empty (no dice stored)

#### Scenario: Drop slot is cleared at stage end
- **WHEN** a stage ends (either by reaching target score or running out of turns)
- **THEN** the drop slot SHALL be cleared (any stored dice is discarded)

### Requirement: Unmatched dice SHALL drop after attack scoring
After an attack resolves, only the dice in the highest-scoring dice combination SHALL contribute to the score. All dice NOT part of that combination SHALL become "dropped dice". If no dice combination is formed, ALL dice (including drop slot dice) SHALL drop and the score for that attack SHALL be 0.

#### Scenario: Attack with leftover dice after scoring
- **WHEN** player attacks and kills slimes [🔴3, 🟢5, 🔵3] with drop slot empty
- **THEN** the highest scoring combination (e.g., pair of 3s) SHALL be scored
- **AND** the remaining dice (🟢5) SHALL become dropped dice

#### Scenario: Attack with no dice combination formed
- **WHEN** player attacks and kills slimes [🔴2, 🟢5, 🔵4] with drop slot empty, and no dice combination can be formed
- **THEN** the score for that attack SHALL be 0
- **AND** all dice [🔴2, 🟢5, 🔵4] SHALL become dropped dice

#### Scenario: Drop slot dice drops when not used in combination
- **WHEN** player attacks with drop slot containing 🔴3, and kills [🟢5, 🔵4], and 🔴3 is not part of the best combination
- **THEN** 🔴3 SHALL also become dropped dice (along with any other unmatched dice)

### Requirement: Player SHALL select one dropped dice to keep in drop slot
When dropped dice exist after an attack, the player SHALL choose exactly one dropped dice to keep in the drop slot. All other dropped dice are discarded. If the drop slot already contains a dice, the player SHALL choose from all dropped dice plus the existing drop slot dice — the unchosen dice (including the previous drop slot dice if not selected) are discarded.

#### Scenario: Drop slot empty, multiple dropped dice
- **WHEN** dropped dice are [🟢5, 🔵2, 🟡4] and drop slot is empty
- **THEN** player SHALL select one of [🟢5, 🔵2, 🟡4] to place in the drop slot
- **AND** the other two are discarded

#### Scenario: Drop slot occupied, new dropped dice appear
- **WHEN** drop slot contains 🔴3 and new dropped dice are [🔵5, 🟡4]
- **THEN** player SHALL select one from [🔴3, 🔵5, 🟡4] to keep in the drop slot
- **AND** the other two are discarded

#### Scenario: No dropped dice after attack
- **WHEN** all killed slimes plus drop slot dice form exactly one combination with no leftovers
- **THEN** the drop slot SHALL become empty (no selection needed)

### Requirement: Drop slot dice SHALL participate in next attack scoring
When the player attacks, the drop slot dice SHALL be included in the dice array passed to the scoring algorithm, alongside the killed slimes' dice. The drop slot dice is consumed (removed from the slot) only if it becomes part of a scoring combination. If it is not part of any combination, it becomes dropped dice as per the drop rules.

#### Scenario: Drop slot dice helps form a better combination
- **WHEN** drop slot contains 🔴3 and player kills [🔴5, 🔵2]
- **THEN** the scoring algorithm SHALL receive [🔴3, 🔴5, 🔵2] as input
- **AND** the same-color combination (🔴3, 🔴5) SHALL be scored
- **AND** 🔴3 is consumed from the drop slot, 🔵2 becomes dropped dice

#### Scenario: Drop slot dice does not help
- **WHEN** drop slot contains 🔴3 and player kills [🟢5, 🔵6], and 🔴3 is not part of the best combination
- **THEN** 🔴3 SHALL become dropped dice along with any other unmatched dice
- **AND** player SHALL choose from all dropped dice (including 🔴3) what to keep

### Requirement: Skipping attack SHALL generate a random dice in drop slot
When the player skips their attack (does not attack this turn), a random dice with random color (red/green/blue/yellow) and random point value (1-6) SHALL be generated. The player SHALL choose whether to keep the existing drop slot dice or replace it with the new random dice. Skipping an attack SHALL NOT grant +1 energy.

#### Scenario: Skip attack with empty drop slot
- **WHEN** player skips attack and drop slot is empty
- **THEN** a random dice (e.g., 🟢4) SHALL be generated and placed in the drop slot

#### Scenario: Skip attack with occupied drop slot
- **WHEN** player skips attack and drop slot contains 🔴3
- **THEN** a random dice (e.g., 🔵5) SHALL be generated
- **AND** player SHALL choose to keep 🔴3 or replace with 🔵5

### Requirement: No-dice-type scoring SHALL be removed
The "none" dice type (无骰型) SHALL no longer produce any score. Dice that do not form any recognized combination (pair/straight/same-color/same-pair/same-straight) SHALL always drop. The none multiplier table, none-related cards, none-related curses, and none_percent variable SHALL be removed.

#### Scenario: Dice with no combination score zero
- **WHEN** player attacks and the killed slimes' dice (plus drop slot dice) cannot form any dice combination
- **THEN** the score for that attack SHALL be 0
- **AND** all dice SHALL drop

### Requirement: Drop slot UI SHALL display in the top-right corner
The drop slot SHALL be displayed in the top-right area of the game screen. It SHALL show the currently stored dice using existing slime sprite assets (color indicates slime type, point number displayed). When empty, it SHALL show an empty slot indicator. When a selection is required, a lightweight selection overlay SHALL appear showing all dropped dice for the player to choose from.

#### Scenario: Drop slot displays stored dice
- **WHEN** drop slot contains 🔴3
- **THEN** the top-right UI SHALL show a red slime icon with "3" displayed

#### Scenario: Drop slot displays empty state
- **WHEN** drop slot is empty
- **THEN** the top-right UI SHALL show an empty slot indicator

#### Scenario: Selection overlay appears after attack with dropped dice
- **WHEN** attack resolves with dropped dice [🟢5, 🔵2, 🟡4]
- **THEN** a selection overlay SHALL appear showing these three dice as clickable options
- **AND** clicking one SHALL place it in the drop slot and dismiss the overlay