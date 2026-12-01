## MODIFIED Requirements

### Requirement: Color lock buff spawn mechanism
The color lock buff (green_lock, red_lock, blue_lock, yellow_lock) SHALL change from "guarantee at least 1 slime of the target color exists on the field by spawning an extra slime" to "guarantee the next slime spawn includes at least 1 slime of the target color by replacing a spawn slot". The buff's process_buff() SHALL be a no-op. The actual guarantee logic SHALL be implemented in _pre_create_slime().

#### Scenario: Green lock with 3 slimes spawning
- **WHEN** _pre_create_slime() generates 3 slime spawn entries and green_lock buff is active
- **THEN** one of the 3 spawn entries SHALL be replaced with "slime_small" (green) if none of the entries is already green

#### Scenario: Green lock with green already in spawn
- **WHEN** _pre_create_slime() generates 3 slime spawn entries and one is already "slime_small" (green) and green_lock buff is active
- **THEN** no replacement is needed, the spawn list remains unchanged

#### Scenario: Multiple color locks
- **WHEN** green_lock and red_lock are both active and 3 slimes are spawning
- **THEN** one spawn entry SHALL be replaced with "slime_small" (green) and another with "slime_small_red" (red), ensuring both colors are present in the spawn

#### Scenario: More locks than spawn slots
- **WHEN** 4 color locks are active but only 2 slimes are spawning
- **THEN** the first 2 locks (by buff list order) SHALL be guaranteed, the remaining 2 are not guaranteed this turn

#### Scenario: Color lock buff process_buff is no-op
- **WHEN** color_lock_buff process_buff() is called
- **THEN** no slime spawning or modification occurs (the logic is in _pre_create_slime instead)

## ADDED Requirements

### Requirement: Color lock tooltip update
The color lock buff tooltip SHALL be updated from "保证场上至少有1个X色史莱姆" to "下次出生的史莱姆中保证有X色".

#### Scenario: Green lock tooltip
- **WHEN** green_lock buff is displayed
- **THEN** tooltip text is "下次出生的史莱姆中保证有绿色"
