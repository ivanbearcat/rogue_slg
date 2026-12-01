## ADDED Requirements

### Requirement: Buff ID and name redesign
The system SHALL use the following new IDs and names for 6 specified buffs, replacing the old ones:

| Old ID | New ID | New Name |
|---|---|---|
| full_range_slime_double_score | full_range_assault | 满域强袭 |
| attack_power_slime_score_increase | power_slime_bounty | 能量猎赏 |
| power_attack_score_increase | power_surge | 能量涌动 |
| power_slime_plus_one | extra_power_slime | 额外能量 |
| max_power_puls_one | power_cap_up | 能量扩容 |
| free_refresh_one_times | free_refresh | 免费刷新 |

#### Scenario: Buff JSON config updated
- **WHEN** the game loads `config/buff.json`
- **THEN** each of the 6 buffs SHALL have their `buff_id`, `buff_name` updated to new values
- **AND** `buff_res` path SHALL reflect the new script filename (e.g. `res://scripts/buff/full_range_assault_buff.gd`)

#### Scenario: Buff script files renamed
- **WHEN** the buff scripts are accessed
- **THEN** each old script file (e.g. `full_range_slime_double_score_buff.gd`) SHALL be renamed to match the new ID (e.g. `full_range_assault_buff.gd`)

#### Scenario: Buff icon paths updated
- **WHEN** a buff has a custom icon (not `res://icon.svg`)
- **THEN** the icon file SHALL be renamed to match the new ID
- **AND** `buff_icon` path in JSON SHALL be updated accordingly

#### Scenario: Buff tooltip text unchanged
- **WHEN** a buff is renamed
- **THEN** the `buff_tooltip` field SHALL remain unchanged (describes effect, not name)

### Requirement: All internal references updated
All code referencing the old buff IDs SHALL be updated to use the new IDs.

#### Scenario: Game manager references updated
- **WHEN** `game_manager.gd` or other scripts reference a buff by old ID string
- **THEN** the reference SHALL be updated to the new ID

#### Scenario: Test files updated
- **WHEN** test files reference a buff by old ID or old script path
- **THEN** the reference SHALL be updated to the new ID and new script path

#### Scenario: No runtime breakage
- **WHEN** the game runs after renaming
- **THEN** all 6 renamed buffs SHALL function identically to before (same effect, same trigger, same price)
