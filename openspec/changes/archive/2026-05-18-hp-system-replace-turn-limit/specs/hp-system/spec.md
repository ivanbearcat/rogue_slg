## ADDED Requirements

### Requirement: Player HP system
The system SHALL maintain a player HP value and HP max value. Initial HP SHALL be 5, initial HP max SHALL be 5. HP SHALL persist across stages (cross-stage inheritance). HP SHALL NOT exceed HP max — any healing that would exceed HP max SHALL be discarded (overflow disappears).

#### Scenario: Initial HP at game start
- **WHEN** a new game starts
- **THEN** `Current.player_hp` SHALL be 5
- **AND** `Current.max_hp` SHALL be 5

#### Scenario: HP overflow disappears
- **WHEN** player HP is 4 and a healing effect grants +3 HP
- **THEN** `Current.player_hp` SHALL be set to `max_hp` (5)
- **AND** the excess 2 HP SHALL be discarded

#### Scenario: HP persists across stages
- **WHEN** a stage is cleared with HP at 3
- **THEN** the next stage SHALL start with HP at 3

### Requirement: HP deduction at turn end
After attack resolution and before the next turn begins, the system SHALL deduct HP based on the number of slimes remaining on the field. Life slimes SHALL NOT be counted toward the slime total for HP deduction. The deduction tiers SHALL be:
- 0 slimes: -0 HP
- 1-3 slimes: -1 HP
- 4-6 slimes: -2 HP
- 7+ slimes: -3 HP

#### Scenario: No slimes remaining
- **WHEN** 0 slimes remain on the field at turn end (excluding life slimes)
- **THEN** player HP SHALL NOT be deducted

#### Scenario: 1-3 slimes remaining
- **WHEN** 2 slimes remain on the field at turn end (excluding life slimes)
- **THEN** player HP SHALL be reduced by 1

#### Scenario: 4-6 slimes remaining
- **WHEN** 5 slimes remain on the field at turn end (excluding life slimes)
- **THEN** player HP SHALL be reduced by 2

#### Scenario: 7+ slimes remaining
- **WHEN** 8 slimes remain on the field at turn end (excluding life slimes)
- **THEN** player HP SHALL be reduced by 3

#### Scenario: Life slimes excluded from count
- **WHEN** 3 normal slimes and 1 life slime remain on the field at turn end
- **THEN** the slime count for HP deduction SHALL be 3 (not 4)
- **AND** player HP SHALL be reduced by 1

### Requirement: Level-up HP recovery
When the player levels up, player HP SHALL increase by 1 (up to max_hp). If HP is already at max_hp, the healing SHALL be discarded.

#### Scenario: Level up with room to heal
- **WHEN** player HP is 3 and max_hp is 5, and the player levels up
- **THEN** player HP SHALL become 4

#### Scenario: Level up at full HP
- **WHEN** player HP is 5 and max_hp is 5, and the player levels up
- **THEN** player HP SHALL remain 5 (overflow discarded)

### Requirement: HP max growth at level milestones
Every 5 levels (at level 5, 10, 15, 20, ...), HP max SHALL increase by 1, and player HP SHALL also increase by 1 simultaneously.

#### Scenario: Reaching level 5
- **WHEN** player reaches level 5 (from level 4)
- **THEN** `Current.max_hp` SHALL increase by 1 (from 5 to 6)
- **AND** `Current.player_hp` SHALL increase by 1

#### Scenario: Reaching level 10
- **WHEN** player reaches level 10 (from level 9)
- **THEN** `Current.max_hp` SHALL increase by 1 (from 6 to 7)
- **AND** `Current.player_hp` SHALL increase by 1

#### Scenario: Non-milestone level
- **WHEN** player reaches level 6 (not a multiple of 5)
- **THEN** `Current.max_hp` SHALL NOT change
- **AND** only the regular level-up +1 HP SHALL apply

### Requirement: Game over on HP depletion
The game SHALL end in failure when player HP reaches 0 or below. This replaces the previous `count_round > 10` failure condition.

#### Scenario: HP reaches 0
- **WHEN** player HP is deducted to 0
- **THEN** the game SHALL be paused and display game over

#### Scenario: HP goes below 0
- **WHEN** player HP is deducted below 0 (e.g., -3 deduction from 1 HP)
- **THEN** the game SHALL be paused and display game over

### Requirement: Victory condition no longer requires turn limit
The stage clear condition SHALL be `total_score >= target_score` regardless of turn count. The previous `count_round <= 10` restriction SHALL be removed.

#### Scenario: Clearing stage at any turn count
- **WHEN** player's total_score reaches target_score on turn 12
- **THEN** the stage SHALL be cleared successfully

#### Scenario: Score reached but HP is 0
- **WHEN** player's total_score reaches target_score but HP is 0
- **THEN** the game SHALL be over (failure takes precedence over victory)
