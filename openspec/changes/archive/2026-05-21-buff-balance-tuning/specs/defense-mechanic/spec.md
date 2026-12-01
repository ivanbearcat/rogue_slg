## MODIFIED Requirements

### Requirement: Life barrier buff (life_barrier)
The system SHALL provide a life_barrier buff (pre_hero_turn_buff, ALWAYS lifecycle, price 5). When `process_buff()` is called and `Current.player_hp <= 2`, the buff SHALL temporarily increase `Current.player_defense` by 2 for that turn. When `process_buff()` is called and `Current.player_hp > 2`, the buff SHALL NOT modify defense. The temporary defense boost SHALL be removed at the end of each turn (before the next `process_buff()` call).

#### Scenario: Low HP activates barrier
- **WHEN** `Current.player_hp` is 2 and life_barrier process_buff() runs
- **THEN** `Current.player_defense` SHALL increase by 2

#### Scenario: HP=3 does not activate barrier
- **WHEN** `Current.player_hp` is 3 and life_barrier process_buff() runs
- **THEN** `Current.player_defense` SHALL NOT change

#### Scenario: Full HP does not activate barrier
- **WHEN** `Current.player_hp` is 5 and life_barrier process_buff() runs
- **THEN** `Current.player_defense` SHALL NOT change

#### Scenario: Barrier activates then HP recovers
- **WHEN** life_barrier was active with HP=2 (defense+2), then HP recovers to 4 on next turn
- **THEN** the temporary +2 defense SHALL be removed before the new process_buff() check

#### Scenario: Barrier at exactly HP=2
- **WHEN** `Current.player_hp` is exactly 2
- **THEN** the barrier SHALL activate (defense+2)

#### Scenario: Barrier at HP=1
- **WHEN** `Current.player_hp` is 1
- **THEN** the barrier SHALL activate (defense+2)

### Requirement: Fragile debuff (fragile) - Boss exclusive
The system SHALL provide a fragile debuff (pre_enemy_turn_buff, STAGE lifecycle, boss_debuff.json only). Each time `process_buff()` is called on an **even** round number (2, 4, 6, 8, 10), the debuff SHALL decrease `Current.player_defense` by 1 (minimum 0). On odd round numbers (1, 3, 5, 7, 9), the debuff SHALL NOT modify defense. This reduction is cumulative and irreversible within the stage. When the stage ends, `Current.player_defense` SHALL be restored to its base value (before fragile reductions).

#### Scenario: Fragile on even round
- **WHEN** fragile debuff process_buff() runs on round 2 and `Current.player_defense` is 2
- **THEN** `Current.player_defense` SHALL become 1

#### Scenario: Fragile on odd round
- **WHEN** fragile debuff process_buff() runs on round 3 and `Current.player_defense` is 1
- **THEN** `Current.player_defense` SHALL remain 1 (no reduction on odd rounds)

#### Scenario: Fragile with zero defense
- **WHEN** fragile debuff process_buff() runs on an even round and `Current.player_defense` is already 0
- **THEN** `Current.player_defense` SHALL remain 0

#### Scenario: Fragile restored at stage end
- **WHEN** fragile was active for 6 turns (defense reduced by 3 total on rounds 2,4,6) and the stage ends
- **THEN** `Current.player_defense` SHALL be restored to its value before fragile reductions

## ADDED Requirements

### Requirement: Sturdy buff interaction with defense debuffs
The sturdy buff (defined in counter-buffs spec) SHALL interact with defense-reducing debuffs by applying its floor constraint AFTER all defense modifications. When any debuff or buff modifies `Current.player_defense`, if the result would be less than 1 and sturdy is active, the value SHALL be clamped to 1.

#### Scenario: Sturdy with fragile on even round
- **WHEN** sturdy is active, fragile reduces defense from 1 to 0 on an even round
- **THEN** `Current.player_defense` SHALL be 1 (sturdy floor applied after fragile reduction)

#### Scenario: Sturdy with armor break
- **WHEN** sturdy is active and armor_break reduces defense by 2 from initial 2
- **THEN** `Current.player_defense` SHALL be 1 (sturdy floor applied after armor_break)
