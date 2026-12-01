## ADDED Requirements

### Requirement: Debuff脚本独立目录
系统SHALL将debuff脚本放置在`scripts/debuff/`目录下，与buff脚本分离。

#### Scenario: debuff脚本从buff目录移动到debuff目录
- **WHEN** 项目结构重组完成
- **THEN** 所有debuff脚本文件位于`scripts/debuff/`目录下，`scripts/buff/`目录中不再包含debuff脚本

#### Scenario: debuff.json中debuff_res路径更新
- **WHEN** debuff脚本移动到新目录
- **THEN** debuff.json中所有debuff_res字段的路径从`res://scripts/buff/xxx_buff.gd`改为`res://scripts/debuff/xxx_buff.gd`

#### Scenario: 测试文件中debuff脚本路径更新
- **WHEN** debuff脚本移动到新目录
- **THEN** 测试文件中引用debuff脚本的路径更新为`res://scripts/debuff/xxx_buff.gd`

### Requirement: Debuff图标独立目录
系统SHALL将debuff图标放置在`images/debuff_icon/`目录下，与敌人类型图标分离。

#### Scenario: debuff图标从enemy_icon目录移动到debuff_icon目录
- **WHEN** 项目结构重组完成
- **THEN** 所有debuff相关图标文件位于`images/debuff_icon/`目录下

#### Scenario: debuff.json中debuff_icon路径更新
- **WHEN** debuff图标移动到新目录
- **THEN** debuff.json中所有debuff_icon字段的路径从`res://images/enemy_icon/xxx.png`改为`res://images/debuff_icon/xxx.png`

#### Scenario: disable_points_buff图标路径更新
- **WHEN** disable_points_buff.gd中的POINT_ICON_MAP常量引用debuff图标
- **THEN** 图标路径从`res://images/enemy_icon/disable_xxx.png`改为`res://images/debuff_icon/disable_xxx.png`

#### Scenario: disable_dice_type_buff图标路径更新
- **WHEN** disable_dice_type_buff.gd中的TYPE_ICON_MAP常量引用debuff图标
- **THEN** 图标路径从`res://images/enemy_icon/disable_xxx.png`改为`res://images/debuff_icon/disable_xxx.png`

### Requirement: 非debuff图标保留在enemy_icon目录
敌人类型图标（normal.png、elite.png、boss.png、enemy.png等）SHALL保留在`images/enemy_icon/`目录中。

#### Scenario: stage_info.json中stage_type_icon路径不变
- **WHEN** 项目结构重组完成
- **THEN** stage_info.json中stage_type_icon字段仍引用`res://images/enemy_icon/`路径

#### Scenario: game_manager中difficulty_icon路径不变
- **WHEN** game_manager.gd加载难度图标
- **THEN** 图标路径仍引用`res://images/enemy_icon/normal.png`等敌人类型图标
