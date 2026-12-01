## MODIFIED Requirements

### Requirement: Drop slot UI SHALL display in the top-right corner
The drop slot SHALL be displayed in the top-right area of the game screen. It SHALL show the currently stored dice using existing slime sprite assets (color indicates slime type, point number displayed). When empty, it SHALL show an empty slot indicator. When a selection is required, a lightweight selection overlay SHALL appear showing all dropped dice for the player to choose from. Additionally, the drop slot state SHALL be mirrored in the dice panel right column's 6th row as a non-interactive status display.

#### Scenario: Drop slot displays stored dice
- **WHEN** drop slot contains 🔴3
- **THEN** the top-right UI SHALL show a red slime icon with "3" displayed
- **AND** the dice panel 6th row SHALL also show the dice color and point "3"

#### Scenario: Drop slot displays empty state
- **WHEN** drop slot is empty
- **THEN** the top-right UI SHALL show an empty slot indicator
- **AND** the dice panel 6th row SHALL show a gray placeholder

#### Scenario: Selection overlay appears after attack with dropped dice
- **WHEN** attack resolves with dropped dice [🟢5, 🔵2, 🟡4]
- **THEN** a selection overlay SHALL appear showing these three dice as clickable options
- **AND** clicking one SHALL place it in the drop slot and dismiss the overlay
- **AND** the dice panel 6th row SHALL update to reflect the selected dice
