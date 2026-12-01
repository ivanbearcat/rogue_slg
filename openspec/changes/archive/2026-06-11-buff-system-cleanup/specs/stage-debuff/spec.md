## MODIFIED Requirements

### Requirement: Curse debuff pool in debuff.json
The system SHALL support curse debuffs within `debuff.json` identified by `"severity": "curse"`. Elite slimes SHALL randomly select debuffs from entries with this severity value。禁用点数和禁用骰型debuff SHALL 改为参数化条目，使用data字段存储禁用列表（disabled_points或disabled_types数组），debuff_res指向统一的参数化脚本。

#### Scenario: Elite slime selects from curse severity pool
- **WHEN** an elite slime spawns and needs to apply a debuff
- **THEN** it SHALL randomly select from `debuff.json` entries where `severity` is `"curse"`
- **AND** 参数化禁用条目SHALL被包含在选择池中

#### Scenario: 参数化禁用点数条目在debuff pool中
- **WHEN** 查询debuff.json中severity="curse"的禁用点数条目
- **THEN** 条目SHALL包含data.disabled_points数组和debuff_res指向disable_points_buff.gd

#### Scenario: 参数化禁用骰型条目在debuff pool中
- **WHEN** 查询debuff.json中severity="curse"的禁用骰型条目
- **THEN** 条目SHALL包含data.disabled_types数组和debuff_res指向disable_dice_type_buff.gd

## REMOVED Requirements

### Requirement: 独立disable_one~disable_six debuff条目
**Reason**: 6个独立debuff条目已合并为参数化的disable_points条目，debuff_res指向统一的disable_points_buff.gd。
**Migration**: 使用新的参数化条目，data.disabled_points数组指定禁用的点数。

### Requirement: 独立disable_duizi~disable_tongshun debuff条目
**Reason**: 5个独立debuff条目已合并为参数化的disable_dice_type条目，debuff_res指向统一的disable_dice_type_buff.gd。
**Migration**: 使用新的参数化条目，data.disabled_types数组指定禁用的骰型。
