## MODIFIED Requirements

### Requirement: Stage debuff application
The system SHALL NOT automatically apply debuffs at the start of stages 3, 6, 9, and 12. Instead, debuffs SHALL be applied when elite/boss slimes spawn at those stages. The debuff source changes from stage-level auto-application to elite/boss slime binding. Elite slimes select from the `"curse"` severity pool in `debuff.json`. Boss slimes select 1-2 debuffs from the `"curse"` severity pool in `debuff.json`.

#### Scenario: Stage 3 debuff comes from elite slime
- **WHEN** stage 3 begins
- **THEN** an elite slime SHALL spawn and apply 1 random debuff from the curse severity pool
- **AND** the debuff SHALL be registered with ELITE lifecycle type (not STAGE)

#### Scenario: Stage 12 debuff comes from boss slime
- **WHEN** stage 12 begins
- **THEN** a boss slime SHALL spawn and apply 1-2 random debuffs from the curse severity pool
- **AND** each debuff SHALL be registered with ELITE lifecycle type (not STAGE)

### Requirement: Curse debuff pool in debuff.json
The system SHALL support curse debuffs within `debuff.json` identified by `"severity": "boss"` (formerly "curse"). Elite slimes SHALL randomly select debuffs from entries with this severity value. 禁用点数和禁用骰型debuff SHALL 改为参数化条目，使用data字段存储禁用列表（disabled_points或disabled_types数组），debuff_res指向统一的参数化脚本。

#### Scenario: Elite slime selects from curse severity pool
- **WHEN** an elite slime spawns and needs to apply a debuff
- **THEN** it SHALL randomly select from `debuff.json` entries where `severity` is `"boss"`
- **AND** 参数化禁用条目SHALL被包含在选择池中

#### Scenario: Boss slime selects from curse severity pool
- **WHEN** a boss slime spawns and needs to apply debuffs
- **THEN** it SHALL randomly select 1-2 debuffs from `debuff.json` entries where `severity` is `"boss"`
- **AND** it SHALL NOT use `boss_debuff_ids` from stage config

#### Scenario: 参数化禁用点数条目在debuff pool中
- **WHEN** 查询debuff.json中severity="boss"的禁用点数条目
- **THEN** 条目SHALL包含data.disabled_points数组和debuff_res指向disable_points_buff.gd

#### Scenario: 参数化禁用骰型条目在debuff pool中
- **WHEN** 查询debuff.json中severity="boss"的禁用骰型条目
- **THEN** 条目SHALL包含data.disabled_types数组和debuff_res指向disable_dice_type_buff.gd

## REMOVED Requirements

### Requirement: ELITE lifecycle type in BuffSystem
**Reason**: The ELITE lifecycle type already exists in BuffSystem. This spec change only modifies how debuffs are selected for elite/boss slimes (from severity pool instead of hardcoded IDs). The ELITE type itself is not changing.
**Migration**: No migration needed - ELITE type remains unchanged.

### Requirement: 独立disable_one~disable_six debuff条目
**Reason**: 6个独立debuff条目已合并为参数化的disable_points条目，debuff_res指向统一的disable_points_buff.gd。
**Migration**: 使用新的参数化条目，data.disabled_points数组指定禁用的点数。

### Requirement: 独立disable_duizi~disable_tongshun debuff条目
**Reason**: 5个独立debuff条目已合并为参数化的disable_dice_type条目，debuff_res指向统一的disable_dice_type_buff.gd。
**Migration**: 使用新的参数化条目，data.disabled_types数组指定禁用的骰型。
