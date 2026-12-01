## ADDED Requirements

### Requirement: Dice panel SHALL display drop slot dice in the last row
The dice type panel (骰型板) right column SHALL display the current drop slot dice state in the 6th row (after the 5 dice type multiplier rows). When the drop slot contains a dice, the row SHALL display the dice color icon, color name, and point value. When the drop slot is empty, the row SHALL display a gray placeholder with the text "掉落" and a dash indicator.

#### Scenario: Drop slot contains a dice
- **WHEN** the drop slot contains a dice (e.g., red color, point 3)
- **THEN** the 6th row of the dice panel right column SHALL display the dice color icon, color name text, and point value "3"
- **AND** the color name text SHALL use the dice's corresponding color font

#### Scenario: Drop slot is empty
- **WHEN** the drop slot is empty (null)
- **THEN** the 6th row of the dice panel right column SHALL display a gray placeholder with text "掉落" and a dash indicator
- **AND** all text SHALL use a low-opacity gray color

#### Scenario: Drop slot row does not react to attack scoring
- **WHEN** player attacks and dice type multiplier rows get red border highlighting
- **THEN** the drop slot row SHALL NOT change its border color or style
- **AND** the drop slot row SHALL remain showing its current state unchanged

### Requirement: Drop slot panel row SHALL update when drop slot changes
When the `Current.drop_slot_dice` value changes (via its setter), the dice panel 6th row SHALL update its display to reflect the new state.

#### Scenario: Dice placed into drop slot
- **WHEN** a dice is placed into the drop slot
- **THEN** the dice panel 6th row SHALL update from empty placeholder to showing the dice color and point

#### Scenario: Dice removed from drop slot
- **WHEN** the drop slot is cleared (set to null)
- **THEN** the dice panel 6th row SHALL update from showing dice info to empty placeholder

#### Scenario: Drop slot dice changed (selection)
- **WHEN** the player selects a different dice for the drop slot
- **THEN** the dice panel 6th row SHALL update to show the new dice color and point

### Requirement: Drop slot panel row SHALL reset when dice panel resets
When `_reset_dice_panel()` is called (after attack scoring display), the drop slot row SHALL reset its display to show the current drop slot state (not clear it).

#### Scenario: Reset dice panel with dice in drop slot
- **WHEN** `_reset_dice_panel()` is called and the drop slot contains a dice
- **THEN** the drop slot row SHALL continue displaying the current dice state

#### Scenario: Reset dice panel with empty drop slot
- **WHEN** `_reset_dice_panel()` is called and the drop slot is empty
- **THEN** the drop slot row SHALL display the empty placeholder
