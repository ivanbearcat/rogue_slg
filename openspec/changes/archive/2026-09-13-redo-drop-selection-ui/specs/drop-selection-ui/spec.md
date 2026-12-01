## MODIFIED Requirements

### Requirement: Drop selection popup SHALL display candidate dice as atlas textures
When the drop selection popup appears (multiple dropped dice to choose from), each candidate dice option SHALL be displayed as a large bare dice icon (approximately 96x96) rendered from the `images/ui_icon/dice_<color>_<point>.tres` AtlasTexture resources, with no card-frame backing (方案 A：裸骰子图标，不套卡面)。Options SHALL NOT render color-name text ("绿"/"红"/"蓝"/"黄") or point digits as their primary content. The popup layout SHALL be a full-screen dark panel consistent with the level-up card selection UI: full-screen dimmed background, centered title, and a centered horizontal option row.

#### Scenario: Popup shows multiple candidates
- **WHEN** the player must choose one dice from dropped dice [🟢5, 🔵2, 🟡4]
- **THEN** the popup SHALL render three options whose icons are the textures `dice_green_5.tres`, `dice_blue_2.tres`, `dice_yellow_4.tres`, displayed at a large size (approximately 96x96) on a full-screen dark panel
- **AND** the option buttons SHALL NOT show "绿5" style text as their label
- **AND** the options SHALL NOT be wrapped in a card frame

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
Clicking an icon option SHALL store the chosen dice in the drop slot, unpause the game, close the popup, and release the `drop_selection` lock from the global lock array — the same completion flow as the level-up card selection.

#### Scenario: Player picks one option
- **WHEN** the player clicks the option showing 🔵2
- **THEN** the drop slot SHALL contain [blue, 2]
- **AND** the popup SHALL close, the game SHALL unpause, `drop_selection` SHALL be removed from the lock array, and the unchosen candidates SHALL be discarded

#### Scenario: Option children do not block clicks
- **WHEN** the player's cursor lands on any child element of a dice option and clicks
- **THEN** the click SHALL pass through to the option itself and trigger the same selection behavior

## ADDED Requirements

### Requirement: Drop selection options SHALL enlarge on hover with elastic feel
When the mouse hovers over a dice option, that option SHALL scale up to approximately 1.1x around its own center with an overshoot elastic animation (matching the level-up card hover feel), and SHALL be drawn above neighboring options while enlarged. When the mouse leaves, the option SHALL elastically return to its original 1.0 scale without affecting other options.

#### Scenario: Hover enlarges elastically
- **WHEN** the mouse enters a dice option's area
- **THEN** the option scales to approximately 1.1x around its center with an overshoot (TRANS_BACK-style) ease, and is drawn above neighboring options

#### Scenario: Mouse exit restores scale
- **WHEN** the mouse leaves a dice option's area
- **THEN** the option elastically returns to 1.0 scale and the other options' scales are unaffected

#### Scenario: Effects run while game is paused
- **WHEN** the popup is visible and the game is paused and the player hovers or leaves an option
- **THEN** the scale animations run normally (not frozen by pause)

### Requirement: Drop selection SHALL pause the game during selection
When the drop selection popup appears, the game tree SHALL be paused (`get_tree().paused = true`) so the battle flow freezes while the player chooses. The popup's own process mode SHALL allow its hover/click interactions to run while paused. On selection, the game SHALL unpause.

#### Scenario: Popup pauses the game
- **WHEN** the drop selection popup appears with 2 or more candidate dice
- **THEN** the game tree SHALL be paused until the player makes a selection

#### Scenario: Selection unpauses the game
- **WHEN** the player clicks a candidate option
- **THEN** the game tree SHALL unpause as part of the selection completion

### Requirement: Drop selection popup SHALL provide an eye toggle button
The popup SHALL provide a bottom-centered eye toggle button that hides or shows all popup content except itself: showing-state icon `images/ui_icon/eye2.png`, hidden-state icon `images/ui_icon/eye.png`. The toggle behavior SHALL match the level-up UI's hide button (state-variable driven icon switching; never compare texture resource objects for state).

#### Scenario: Eye button hides content
- **WHEN** the popup is visible and the player clicks the eye toggle button
- **THEN** the icon switches to the "hidden" eye icon and all popup content except the toggle button is hidden, allowing the player to see the board underneath

#### Scenario: Eye button shows content again
- **WHEN** the popup content is hidden and the player clicks the eye toggle button again
- **THEN** the icon switches back to the "showing" eye icon and the popup content is shown again

### Requirement: Drop selection popup title SHALL match the card selection title style
The popup title ("选择一个骰子保留") SHALL use the same font resource, font size (36), and black outline styling as the level-up card selection UI's title ("选择一张卡牌").

#### Scenario: Title styling is consistent
- **WHEN** the drop selection popup is visible
- **THEN** the title label uses the same font, size 36, and black outline (size 12) as the level-up card selection title
