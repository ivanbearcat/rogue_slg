## ADDED Requirements

### Requirement: Player defense attribute
The system SHALL provide a `player_defense` attribute on the `Current` autoload with an initial value of 2. This attribute represents the player's defense rating and SHALL be used in the HP damage calculation formula.

#### Scenario: Initial defense value
- **WHEN** a new game starts
- **THEN** `Current.player_defense` SHALL be 2

#### Scenario: Defense can be modified by buffs
- **WHEN** a buff modifies `Current.player_defense`
- **THEN** the new value SHALL be used in subsequent damage calculations

### Requirement: Formula-based HP damage calculation
The `_apply_hp_damage()` function SHALL calculate damage using the formula `max(0, ceil((slime_count - player_defense) / 3))` where `slime_count` is the number of non-life-slime enemies on the field. The hardcoded阶梯 logic SHALL be replaced with this formula.

#### Scenario: Defense absorbs all damage
- **WHEN** there are 2 slimes on the field and `Current.player_defense` is 2
- **THEN** damage SHALL be 0 (ceil((2-2)/3) = 0)

#### Scenario: Defense partially absorbs damage
- **WHEN** there are 3 slimes on the field and `Current.player_defense` is 2
- **THEN** damage SHALL be 1 (ceil((3-2)/3) = 1)

#### Scenario: No slimes on field
- **WHEN** there are 0 slimes on the field and `Current.player_defense` is 2
- **THEN** damage SHALL be 0

#### Scenario: High slime count with defense
- **WHEN** there are 7 slimes on the field and `Current.player_defense` is 2
- **THEN** damage SHALL be 2 (ceil((7-2)/3) = 2)

#### Scenario: Zero defense
- **WHEN** there are 3 slimes on the field and `Current.player_defense` is 0
- **THEN** damage SHALL be 1 (ceil((3-0)/3) = 1)

#### Scenario: Defense higher than slime count
- **WHEN** there are 1 slime on the field and `Current.player_defense` is 5
- **THEN** damage SHALL be 0 (max(0, ceil((1-5)/3)) = 0)

### Requirement: Iron wall buff (iron_wall)
The system SHALL provide an iron_wall buff (pre_hero_turn_buff, ALWAYS lifecycle, price 7). When set, the buff SHALL permanently increase `Current.player_defense` by 1.

#### Scenario: Buying iron wall
- **WHEN** player buys iron_wall buff
- **THEN** `Current.player_defense` SHALL increase by 1

#### Scenario: Buying two iron walls
- **WHEN** player buys iron_wall buff twice
- **THEN** `Current.player_defense` SHALL increase by 2 total

### Requirement: Thorn armor buff (thorn_armor)
The system SHALL provide a thorn_armor buff (pre_hero_turn_buff, ALWAYS lifecycle, price 5). When set, the buff SHALL increase `Current.player_defense` by 1 AND increase `Current.slime_plus_one_count` by 1 (causing 1 extra slime to spawn each turn).

#### Scenario: Buying thorn armor
- **WHEN** player buys thorn_armor buff
- **THEN** `Current.player_defense` SHALL increase by 1
- **AND** `Current.slime_plus_one_count` SHALL increase by 1

#### Scenario: Thorn armor with existing slime_plus_one
- **WHEN** player already has slime_plus_one buff and buys thorn_armor
- **THEN** `Current.slime_plus_one_count` SHALL be 2 (1 from slime_plus_one + 1 from thorn_armor)

### Requirement: Life barrier buff (life_barrier)
The system SHALL provide a life_barrier buff (pre_hero_turn_buff, ALWAYS lifecycle, price 5). When `process_buff()` is called and `Current.player_hp <= 3`, the buff SHALL temporarily increase `Current.player_defense` by 2 for that turn. When `process_buff()` is called and `Current.player_hp > 3`, the buff SHALL NOT modify defense. The temporary defense boost SHALL be removed at the end of each turn (before the next `process_buff()` call).

#### Scenario: Low HP activates barrier
- **WHEN** `Current.player_hp` is 3 and life_barrier process_buff() runs
- **THEN** `Current.player_defense` SHALL increase by 2

#### Scenario: Full HP does not activate barrier
- **WHEN** `Current.player_hp` is 5 and life_barrier process_buff() runs
- **THEN** `Current.player_defense` SHALL NOT change

#### Scenario: Barrier activates then HP recovers
- **WHEN** life_barrier was active with HP=3 (defense+2), then HP recovers to 5 on next turn
- **THEN** the temporary +2 defense SHALL be removed before the new process_buff() check

#### Scenario: Barrier at exactly HP=3
- **WHEN** `Current.player_hp` is exactly 3
- **THEN** the barrier SHALL activate (defense+2)

### Requirement: Armor break debuff (armor_break)
The system SHALL provide an armor_break debuff (pre_enemy_turn_buff, STAGE lifecycle). When set, the debuff SHALL decrease `Current.player_defense` by 2 (minimum 0). When cleared (stage ends), the debuff SHALL restore the decreased defense by 2.

#### Scenario: Armor break with sufficient defense
- **WHEN** `Current.player_defense` is 3 and armor_break is applied
- **THEN** `Current.player_defense` SHALL become 1

#### Scenario: Armor break with low defense
- **WHEN** `Current.player_defense` is 2 and armor_break is applied
- **THEN** `Current.player_defense` SHALL become 0

#### Scenario: Armor break with zero defense
- **WHEN** `Current.player_defense` is 0 and armor_break is applied
- **THEN** `Current.player_defense` SHALL remain 0

#### Scenario: Armor break cleared at stage end
- **WHEN** armor_break was applied (defense decreased by 2) and the stage ends
- **THEN** `Current.player_defense` SHALL increase by 2

### Requirement: Fragile debuff (fragile) - Boss exclusive
The system SHALL provide a fragile debuff (pre_enemy_turn_buff, STAGE lifecycle, boss_debuff.json only). Each time `process_buff()` is called, the debuff SHALL decrease `Current.player_defense` by 1 (minimum 0). This reduction is cumulative and irreversible within the stage. When the stage ends, `Current.player_defense` SHALL be restored to its base value (before fragile reductions).

#### Scenario: Fragile first turn
- **WHEN** fragile debuff process_buff() runs for the first time and `Current.player_defense` is 2
- **THEN** `Current.player_defense` SHALL become 1

#### Scenario: Fragile second turn
- **WHEN** fragile debuff process_buff() runs for the second time and `Current.player_defense` is 1
- **THEN** `Current.player_defense` SHALL become 0

#### Scenario: Fragile with zero defense
- **WHEN** fragile debuff process_buff() runs and `Current.player_defense` is already 0
- **THEN** `Current.player_defense` SHALL remain 0

#### Scenario: Fragile restored at stage end
- **WHEN** fragile was active for 3 turns (defense reduced by 3 total) and the stage ends
- **THEN** `Current.player_defense` SHALL be restored to its value before fragile reductions

### Requirement: Slime plus one buff adds max HP
The existing slime_plus_one buff SHALL be modified to also increase `Current.max_hp` by 1 and `Current.player_hp` by 1 when set, in addition to its existing effect of increasing `Current.slime_plus_one_count` by 1.

#### Scenario: Buying slime_plus_one
- **WHEN** player buys slime_plus_one buff
- **THEN** `Current.max_hp` SHALL increase by 1
- **AND** `Current.player_hp` SHALL increase by 1
- **AND** `Current.slime_plus_one_count` SHALL increase by 1

#### Scenario: Buying slime_plus_one twice
- **WHEN** player buys slime_plus_one buff twice
- **THEN** `Current.max_hp` SHALL increase by 2 total
- **AND** `Current.player_hp` SHALL increase by 2 total
