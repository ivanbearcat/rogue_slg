## MODIFIED Requirements

### Requirement: Reset slime-related tracking state on stage transition
The system SHALL reset the following state variables to their initial values when clearing slimes on stage transition:
- `Current.slime_die_sum` SHALL be set to 0
- `Current.last_slime_create_array` SHALL be set to an empty array
- `Current.killed_power_slime` SHALL be set to false

#### Scenario: Slime kill counter resets between stages
- **WHEN** the player killed 5 slimes in stage 1 and transitions to stage 2
- **THEN** `Current.slime_die_sum` SHALL be 0 at the start of stage 2

#### Scenario: Last slime create array is cleared
- **WHEN** the player transitions from stage 1 to stage 2
- **THEN** `Current.last_slime_create_array` SHALL be an empty array, containing no references to destroyed slime nodes

## REMOVED Requirements

### Requirement: Reset killed_coin_slime on stage transition
**Reason**: The `killed_coin_slime` variable and all coin slime mechanics are being removed as coin slimes are no longer generated in the game.
**Migration**: No migration needed — coin slimes do not exist in gameplay. The variable was tracking a dead mechanic.