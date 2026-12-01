## Requirements

### Requirement: Dice panel SHALL display drop slot dice in the last row
The dice type panel's drop slot row SHALL display the current drop slot dice state using an image texture sliced from the `images/ui_icon/color_dice.png` atlas (24×24 per cell, 1px gap). The texture SHALL be provided by one of 24 AtlasTexture resources `images/ui_icon/dice_<color>_<point>.tres` (color ∈ green/blue/red/yellow, point ∈ 1-6; row order green/blue/red/yellow, column order = point). When the drop slot contains a dice, the row SHALL display that dice's image. When the drop slot is empty, the row SHALL display blank (no texture, no placeholder text).

#### Scenario: Drop slot contains a dice
- **WHEN** the drop slot contains a dice (e.g., red color, point 3)
- **THEN** the drop slot row SHALL display the texture `dice_red_3.tres` (atlas region Rect2(50, 50, 24, 24))
- **AND** no color-name text ("绿"/"红"/"蓝"/"黄") SHALL be rendered in the row

#### Scenario: Drop slot is empty
- **WHEN** the drop slot is empty (null)
- **THEN** the drop slot row SHALL display blank (texture cleared)
- **AND** no placeholder text or dash indicator SHALL be shown

#### Scenario: Drop slot row does not react to attack scoring
- **WHEN** player attacks and dice type multiplier rows get red border highlighting
- **THEN** the drop slot row SHALL NOT change its border color or style
- **AND** the drop slot row SHALL remain showing its current state unchanged

### Requirement: Drop slot panel row SHALL update when drop slot changes
When the `Current.drop_slot_dice` value changes (via its setter), the drop slot row SHALL update its display to reflect the new state.

#### Scenario: Dice placed into drop slot
- **WHEN** a dice is placed into the drop slot
- **THEN** the drop slot row SHALL update from blank to that dice's atlas slice texture

#### Scenario: Dice removed from drop slot
- **WHEN** the drop slot is cleared (set to null)
- **THEN** the drop slot row SHALL update from showing a dice texture to blank

#### Scenario: Drop slot dice changed (selection)
- **WHEN** the player selects a different dice for the drop slot
- **THEN** the drop slot row SHALL update to show the new dice's atlas slice texture

### Requirement: Drop slot panel row SHALL reset when dice panel resets
When `_reset_dice_panel()` is called (after attack scoring display), the drop slot row SHALL reset its display to show the current drop slot state (not clear it).

#### Scenario: Reset dice panel with dice in drop slot
- **WHEN** `_reset_dice_panel()` is called and the drop slot contains a dice
- **THEN** the drop slot row SHALL continue displaying the current dice state

#### Scenario: Reset dice panel with empty drop slot
- **WHEN** `_reset_dice_panel()` is called and the drop slot is empty
- **THEN** the drop slot row SHALL display the empty placeholder