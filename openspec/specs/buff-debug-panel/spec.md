## ADDED Requirements

### Requirement: Debug panel displays all BUFF and DEBUFF buttons
The system SHALL display a debug panel under the main scene root node containing TextureButton elements for every BUFF defined in `res://config/buff.json` and every DEBUFF defined in `res://config/debuff.json`. BUFF buttons and DEBUFF buttons SHALL be displayed in separate labeled sections. Each button SHALL use the icon texture specified in the corresponding JSON entry's `buff_icon` or `debuff_icon` field. Each button SHALL display the name and tooltip from the JSON entry.

#### Scenario: Panel shows all BUFF buttons
- **WHEN** the game starts and the debug panel is visible
- **THEN** the panel contains one TextureButton for each entry in buff.json, with the correct icon texture and tooltip text

#### Scenario: Panel shows all DEBUFF buttons
- **WHEN** the game starts and the debug panel is visible
- **THEN** the panel contains one TextureButton for each entry in debuff.json, with the correct icon texture and tooltip text

#### Scenario: BUFF and DEBUFF sections are separated
- **WHEN** the debug panel is displayed
- **THEN** BUFF buttons appear in a section labeled "BUFF" and DEBUFF buttons appear in a separate section labeled "DEBUFF"

### Requirement: Clicking a button adds the corresponding BUFF or DEBUFF effect
The system SHALL, when a user clicks a BUFF or DEBUFF button on the debug panel, call `game_manager._set_buff()` with the corresponding JSON entry data dictionary, adding the effect to the game without deducting any coins.

#### Scenario: Clicking a BUFF button adds the buff
- **WHEN** the user clicks a BUFF button (e.g., "slime_plus_one")
- **THEN** the system calls `game_manager._set_buff()` with the slime_plus_one entry from buff.json, and the buff effect is applied to the game

#### Scenario: Clicking a DEBUFF button adds the debuff
- **WHEN** the user clicks a DEBUFF button (e.g., "disable_one")
- **THEN** the system calls `game_manager._set_buff()` with the disable_one entry from debuff.json, and the debuff effect is applied to the game

#### Scenario: Adding buff does not cost coins
- **WHEN** the user clicks any BUFF or DEBUFF button on the debug panel
- **THEN** the player's coin count is not reduced

### Requirement: Debug panel is centered with semi-transparent background
The debug panel SHALL be positioned at the center of the screen. The panel SHALL have a semi-transparent background so that the game content behind it remains partially visible.

#### Scenario: Panel is centered on screen
- **WHEN** the debug panel is visible
- **THEN** the panel is positioned at the horizontal and vertical center of the viewport

#### Scenario: Panel has semi-transparent background
- **WHEN** the debug panel is visible
- **THEN** the background of the panel has an alpha value less than 1.0, allowing game content to be partially visible behind it

### Requirement: Debug panel default visibility is visible
The debug panel SHALL be visible by default when the game starts. The user SHALL be able to manually hide the panel by setting its `visible` property to `false`.

#### Scenario: Panel is visible on game start
- **WHEN** the game starts
- **THEN** the debug panel is visible

#### Scenario: User can hide the panel
- **WHEN** the user sets the debug panel's visible property to false
- **THEN** the debug panel is no longer displayed on screen

### Requirement: Debug panel uses CanvasLayer to avoid scale distortion
The debug panel SHALL be implemented as a CanvasLayer node (or child of a CanvasLayer) so that it is not affected by the parent game_manager node's 4x4 scale transformation.

#### Scenario: Panel UI elements are correctly sized
- **WHEN** the debug panel is displayed
- **THEN** all buttons, labels, and layout elements appear at their intended pixel sizes, not scaled by the game_manager's 4x4 transformation