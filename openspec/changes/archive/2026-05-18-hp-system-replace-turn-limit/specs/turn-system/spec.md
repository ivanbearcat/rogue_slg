## MODIFIED Requirements

### Requirement: Turn failure condition uses HP instead of turn count
The `_pre_hero_turn_begin` function SHALL check `Current.player_hp <= 0` instead of `Current.count_round > 10` as the game over condition. When HP is 0 or below, the game SHALL be paused (same behavior as the previous turn-count failure).

#### Scenario: HP reaches 0 triggers game over
- **WHEN** `Current.player_hp` is 0 or below at the start of a hero turn
- **THEN** the game SHALL be paused (same as previous `count_round > 10` behavior)

#### Scenario: HP above 0 continues game
- **WHEN** `Current.player_hp` is 1 or above at the start of a hero turn
- **THEN** the game SHALL continue normally regardless of turn count

### Requirement: Turn process applies HP deduction
The `_turn_process` function SHALL call an HP deduction function after attack resolution and before the next hero turn begins. The HP deduction SHALL be based on the number of slimes on the field (excluding life slimes) using the defined tier system.

#### Scenario: HP deduction applied each turn
- **WHEN** a turn ends and the next turn process begins
- **THEN** `_apply_hp_damage()` SHALL be called
- **AND** HP SHALL be deducted based on the slime count tier

#### Scenario: HP deduction triggers life slime
- **WHEN** HP deduction causes player HP to drop to 3 or below, and no life slime has been spawned this stage
- **THEN** a life slime SHALL be spawned

### Requirement: Turn count continues incrementing without limit
The `count_round` variable SHALL continue to increment each turn without a hard cap. The turn ship animation for rounds beyond 10 SHALL be handled gracefully (no animation or loop back).

#### Scenario: Turn count beyond 10
- **WHEN** `count_round` reaches 11 or higher
- **THEN** `count_round` SHALL continue to increment normally
- **AND** the turn label SHALL display the count
- **AND** no game over SHALL be triggered by turn count alone

#### Scenario: Turn ship animation beyond 10
- **WHEN** `count_round` exceeds 10
- **THEN** the turn ship SHALL be hidden (replaced by HP bar)
- **AND** no ship animation SHALL be triggered

### Requirement: First turn no HP deduction buff
The `turn_plus_one_buff` SHALL be modified to prevent HP deduction on the first turn of each stage (instead of preventing the turn counter from incrementing). When this buff is active and `count_round == 1`, the HP deduction SHALL be skipped.

#### Scenario: First turn with turn_plus_one_buff
- **WHEN** `turn_plus_one_buff` is active and `count_round == 1`
- **THEN** HP deduction SHALL be skipped for that turn

#### Scenario: First turn without the buff
- **WHEN** `turn_plus_one_buff` is not active and `count_round == 1`
- **THEN** HP deduction SHALL apply normally

### Requirement: Late turn danger slime doubling preserved
The slime spawn doubling on turns 8-10 SHALL be preserved. The danger warning on turn 8 SHALL also be preserved. These mechanics SHALL continue to function independently of the HP system.

#### Scenario: Slime doubling still active on turn 8-10
- **WHEN** `count_round` is 8, 9, or 10
- **THEN** `Current.slime_create_num` SHALL be set to 6 (doubled from base 3)

#### Scenario: Danger warning still shown on turn 8
- **WHEN** `count_round` is 8
- **THEN** the "危险⚠️" warning SHALL be displayed
