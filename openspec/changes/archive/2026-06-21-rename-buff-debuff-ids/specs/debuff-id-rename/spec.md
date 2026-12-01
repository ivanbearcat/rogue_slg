## ADDED Requirements

### Requirement: Debuff ID and name redesign
The system SHALL use the following new IDs and names for 13 specified debuffs, replacing the old ones:

| Old ID | New ID | New Name |
|---|---|---|
| disable_points | point_seal | 点数封印 |
| disable_dice_type | type_seal | 骰型封印 |
| target_score_up | score_pressure | 分数施压 |
| current_score_down | score_drain | 分数流失 |
| move_down | leg_shackles | 腿镣 |
| no_power_slime | power_slime_blind | 能量致盲 |
| power_current_score_down | power_backlash | 能量反噬 |
| reroll_slime | slime_chaos | 史莱姆混沌 |
| slime_current_score_down | swarm_drain | 虫群侵蚀 |
| slime_move | slime_migration | 史莱姆迁徙 |
| no_drop_slot | drop_ban | 掉落禁令 |
| score_cap | score_ceiling | 分数穹顶 |
| attack_score_down | attack_weaken | 攻击削弱 |

#### Scenario: Debuff JSON config updated
- **WHEN** the game loads `config/debuff.json`
- **THEN** each of the 13 debuffs SHALL have their `debuff_id`, `debuff_name` updated to new values
- **AND** `debuff_res` path SHALL reflect the new script filename (e.g. `res://scripts/debuff/point_seal_buff.gd`)

#### Scenario: Debuff script files renamed
- **WHEN** the debuff scripts are accessed
- **THEN** each old script file (e.g. `disable_points_buff.gd`) SHALL be renamed to match the new ID (e.g. `point_seal_buff.gd`)

#### Scenario: Debuff icon paths updated
- **WHEN** a debuff has a custom icon (not `res://icon.svg`)
- **THEN** the icon file SHALL be renamed to match the new ID
- **AND** `debuff_icon` path in JSON SHALL be updated accordingly

#### Scenario: Debuff tooltip text unchanged
- **WHEN** a debuff is renamed
- **THEN** the `debuff_tooltip` field SHALL remain unchanged (describes effect, not name)

### Requirement: All internal references updated
All code referencing the old debuff IDs SHALL be updated to use the new IDs.

#### Scenario: Game manager references updated
- **WHEN** `game_manager.gd` or other scripts reference a debuff by old ID string
- **THEN** the reference SHALL be updated to the new ID

#### Scenario: Test files updated
- **WHEN** test files reference a debuff by old ID or old script path
- **THEN** the reference SHALL be updated to the new ID and new script path

#### Scenario: No runtime breakage
- **WHEN** the game runs after renaming
- **THEN** all 13 renamed debuffs SHALL function identically to before (same effect, same trigger, same severity)
