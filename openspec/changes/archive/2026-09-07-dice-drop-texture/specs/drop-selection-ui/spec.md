## ADDED Requirements

### Requirement: Drop selection popup SHALL display candidate dice as atlas textures
When the drop selection popup appears (multiple dropped dice to choose from), each candidate dice option SHALL be displayed as an image texture sliced from the `images/ui_icon/color_dice.png` atlas via the `images/ui_icon/dice_<color>_<point>.tres` AtlasTexture resources. Options SHALL NOT render color-name text ("绿"/"红"/"蓝"/"黄") or point digits as their primary content.

#### Scenario: Popup shows multiple candidates
- **WHEN** the player must choose one dice from dropped dice [🟢5, 🔵2, 🟡4]
- **THEN** the popup SHALL render three options whose icons are the textures `dice_green_5.tres`, `dice_blue_2.tres`, `dice_yellow_4.tres`
- **AND** the option buttons SHALL NOT show "绿5" style text as their label

#### Scenario: Single dropped dice bypasses popup
- **WHEN** exactly one dropped dice exists
- **THEN** the popup SHALL NOT appear (unchanged behavior)
- **AND** the dice SHALL be placed into the drop slot directly

### Requirement: Drop selection options SHALL keep text tooltips
Each icon option in the drop selection popup SHALL retain a tooltip describing the dice in text form (color name and point), so the information previously carried by the button label remains available on hover.

#### Scenario: Hovering a candidate option
- **WHEN** the player hovers the option for a green dice with point 5
- **THEN** a tooltip SHALL display the dice color and point (e.g., "绿 5点") in the dice's color

### Requirement: Selecting an icon option SHALL keep the dice
Clicking an icon option SHALL behave identically to the previous text button: the chosen dice SHALL be stored in the drop slot and the popup SHALL close.

#### Scenario: Player picks one option
- **WHEN** the player clicks the option showing 🔵2
- **THEN** the drop slot SHALL contain [blue, 2]
- **AND** the popup SHALL close and the unchosen candidates SHALL be discarded
