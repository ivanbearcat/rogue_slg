## ADDED Requirements

### Requirement: Slime spawn count SHALL double on turns 8-10
When the current turn number is 8, 9, or 10, the slime spawn count SHALL be doubled from the base value (3) to 6. This applies before any buff modifications (e.g., slime_plus_one_buff adds on top of the doubled base). On turns 1-7, the spawn count SHALL remain at the base value. The resulting HP damage SHALL be calculated using the defense-aware formula `max(0, ceil((slime_count - player_defense) / 3))` instead of the previous hardcoded阶梯.

#### Scenario: Turn 7 spawns normal amount
- **WHEN** the current turn is 7
- **THEN** `Current.slime_create_num` SHALL be 3 (base value)

#### Scenario: Turn 8 spawns doubled amount
- **WHEN** the current turn is 8
- **THEN** `Current.slime_create_num` SHALL be 6 (doubled from base 3)

#### Scenario: Turn 9 spawns doubled amount
- **WHEN** the current turn is 9
- **THEN** `Current.slime_create_num` SHALL be 6

#### Scenario: Turn 10 spawns doubled amount
- **WHEN** the current turn is 10
- **THEN** `Current.slime_create_num` SHALL be 6

#### Scenario: Buff stacks on doubled base
- **WHEN** the current turn is 8 and player has slime_plus_one_buff active
- **THEN** `Current.slime_create_num` SHALL be 7 (doubled base 6 + buff 1)

#### Scenario: Late turn damage with defense
- **WHEN** the current turn is 8, 6 slimes are on the field, and `Current.player_defense` is 2
- **THEN** HP damage SHALL be 2 (ceil((6-2)/3) = 2) instead of the previous hardcoded 2

### Requirement: Danger warning SHALL display at the start of turn 8 each stage
When the current turn reaches 8 within a stage, a "危险⚠️" warning SHALL be displayed once at the start of that turn using the existing `stage_effect_label` mechanism (same visual effect as stage transition notifications). The warning triggers only on turn 8 — it does not repeat on turns 9 and 10.

#### Scenario: Danger warning at start of turn 8
- **WHEN** the current turn becomes 8
- **THEN** the `stage_effect_label` SHALL display "危险⚠️" with the same typewriter animation as stage transition effects

#### Scenario: No danger warning on turn 9
- **WHEN** the current turn becomes 9
- **THEN** no danger warning SHALL be displayed (it was already shown on turn 8)

#### Scenario: No danger warning on turn 10
- **WHEN** the current turn becomes 10
- **THEN** no danger warning SHALL be displayed (it was already shown on turn 8)

#### Scenario: No danger warning before turn 8
- **WHEN** the current turn is 7 or earlier
- **THEN** no danger warning SHALL be displayed
