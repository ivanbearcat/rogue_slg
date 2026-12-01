## Why

当前debuff系统使用"curse（诅咒）"作为severity分类来区分精英/BOSS施加的debuff，但这个分类名不够直观，无法清晰表达debuff的来源类型。需要将"curse"概念替换为"BOSS"类型，并明确区分普通debuff和BOSS debuff。同时，debuff相关脚本和图标资源与buff混放在同一目录下，不利于代码组织和资源管理，需要将其分离到独立的debuff目录中。

## What Changes

- **删除"curse"severity类型**：移除debuff配置中`severity: "curse"`的分类方式
- **新增"BOSS"severity类型**：将原curse类型的debuff重新归类为BOSS类型
- **重新分类所有debuff**：`attack_score_down`为普通(normal)类型，其余所有debuff按是否由BOSS施加区分类型
  - 普通debuff：精英和普通敌人生成的debuff，severity = "normal"
  - BOSS debuff：BOSS敌人生成的debuff，severity = "boss"
- **创建scripts/debuff目录**：将buff目录下的debuff脚本移动到debuff目录
- **创建images/debuff_icon目录**：将enemy_icon目录下的debuff图标移动到debuff_icon目录
- **更新所有路径引用**：确保代码和配置中的脚本路径和图标路径指向新位置

## Capabilities

### New Capabilities
- `debuff-severity-reclassify`: debuff severity分类重构 - 将curse类型替换为boss类型，重新定义normal和boss两种severity
- `debuff-directory-restructure`: debuff文件目录重构 - 独立debuff脚本目录和图标目录

### Modified Capabilities
<!-- 无现有spec需要修改 -->

## Impact

- **配置文件**：`config/debuff.json` - severity字段值变更，debuff_res路径变更，debuff_icon路径变更
- **配置文件**：`config/stage_info.json` - boss_fixed_curses字段名可能需要调整
- **核心脚本**：`scripts/game_manager.gd` - 筛选curse deuff的逻辑改为筛选boss debuff
- **核心脚本**：`scripts/autoload/buff_system.gd` - ELITE生命周期可能需要对应调整为BOSS
- **debuff脚本**：约17个debuff脚本从`scripts/buff/`移动到`scripts/debuff/`
- **debuff脚本**：`disable_points_buff.gd`和`disable_dice_type_buff.gd`中的图标路径需要更新
- **图标资源**：约15个debuff相关图标从`images/enemy_icon/`移动到`images/debuff_icon/`
- **UI脚本**：`scripts/ui/buff_debug_panel.gd` - debuff_res/debuff_type映射逻辑
- **测试文件**：`test/scripts/buff/test_debuffs.gd`等 - 脚本路径引用更新
