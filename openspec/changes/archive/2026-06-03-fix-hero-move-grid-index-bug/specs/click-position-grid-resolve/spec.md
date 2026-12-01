## ADDED Requirements

### Requirement: hero_move uses mouse click position to resolve target grid index
The `hero_move()` function in game_manager SHALL resolve the target grid index from the click event's global position, converting it to the grid local coordinate system via `game_manager.to_local()` and then `position_to_grid_index()`. It SHALL NOT rely on `Current.grid_index` for movement target determination.

#### Scenario: Click on movable grid with mouse_entered signal working normally
- **WHEN** mouse enters a movable grid (signal fires correctly), and player clicks
- **THEN** hero moves to the grid corresponding to the click position (same result as before, but derived from event position instead of Current.grid_index)

#### Scenario: Click on movable grid with mouse_entered signal missed
- **WHEN** mouse moves fast and mouse_entered signal did not fire for the target grid, and player clicks while the mouse is visually over a movable grid
- **THEN** hero still moves to the correct grid under the mouse cursor, because the target is calculated from the click event position

#### Scenario: Click on grid outside movable range
- **WHEN** player clicks on a grid that is not in Current.movable_grid_index_array
- **THEN** hero does not move (existing guard clause works with the new grid_index calculation)

#### Scenario: Click outside the grid area entirely
- **WHEN** player clicks outside the 7x7 grid area
- **THEN** hero does not move (position_to_grid_index returns an out-of-range index, which is not in movable_grid_index_array)

### Requirement: hero_move signal carries InputEvent parameter
The `hero_move` signal SHALL accept an `InputEvent` parameter so that the click position can be passed from the input handler to game_manager.

#### Scenario: move.gd emits hero_move with event
- **WHEN** player left-clicks in move state
- **THEN** move.gd emits `hero_move` signal with the InputEventMouseButton as parameter

#### Scenario: coin_skill_move.gd emits hero_move with event
- **WHEN** player left-clicks in coin_skill_move state
- **THEN** coin_skill_move.gd emits `hero_move` signal with the InputEventMouseButton as parameter

### Requirement: mouse_entered/exited signals and Current.grid_index remain unchanged
The existing `mouse_entered`/`mouse_exited` signal handlers on grid nodes and `Current.grid_index` SHALL continue to function as before for UI display purposes (cursor, attack range highlighting, etc.). The grid_index calculated from click position is used ONLY for movement target resolution.

#### Scenario: Cursor still shows when mouse enters grid
- **WHEN** mouse enters a grid area
- **THEN** cursor.show() is called and Current.grid_index is set (unchanged behavior)

#### Scenario: Attack range still shows when mouse enters grid with target
- **WHEN** mouse enters a grid where target.visible is true
- **THEN** show_skill_attack event is emitted (unchanged behavior)

#### Scenario: Cursor hides when mouse exits grid
- **WHEN** mouse exits a grid area
- **THEN** cursor.hide() is called and Current.grid_index is set to Vector2.ZERO (unchanged behavior)
