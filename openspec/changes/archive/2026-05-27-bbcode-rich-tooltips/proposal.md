## Why

当前所有tooltip使用Godot原生`tooltip_text`属性，渲染为纯文本Label，无法表达颜色、粗体等富文本信息。玩家在查看buff/debuff/技能描述时，无法快速识别：数值增减（+/-）、所属家族、标签分类。这导致信息密度低、关键信息不突出，影响策略决策效率。

## What Changes

- **新建自定义BBCode Tooltip系统**：替换Godot原生tooltip，使用RichTextLabel渲染BBCode富文本，支持`[color]`、`[b]`等标签
- **数值颜色标注**：buff/debuff/技能tooltip中的增减数值自动着色（增加→绿色，减少→红色）
- **家族颜色体系**：5个家族（swarm/coin/resonance/combo/desperation）各有专属颜色，在tooltip中显示家族名时着色
- **标签高亮**：tags数组中的标签在tooltip中以粗体+颜色方式着重显示
- **改造所有tooltip入口**：统一改造buff/debuff/coin_skill/elite_boss等所有tooltip显示路径

## Capabilities

### New Capabilities
- `bbcode-tooltip-system`: 自定义BBCode tooltip弹窗组件，替代Godot原生tooltip，支持RichTextLabel渲染BBCode
- `tooltip-color-rules`: tooltip着色规则系统——数值增减颜色、家族颜色映射、标签高亮样式
- `tooltip-text-formatter`: tooltip文本格式化工具，将原始纯文本+元数据转换为BBCode字符串

### Modified Capabilities

（无现有spec需要修改）

## Impact

- **场景文件**：`buff_texture.tscn`、`debuff_texture.tscn`需接入自定义tooltip；`main.tscn`中的26个RichTextLabel可复用现有BBCode能力
- **脚本文件**：~80个buff脚本中的`tooltip_text = buff_meta["buff_tooltip"]`赋值需统一改造；`game_manager.gd`中~20处tooltip赋值需改造；`slime_small.gd`的精英tooltip需改造；`buff_debug_panel.gd`需改造
- **配置文件**：`buff.json`、`debuff.json`、`boss_debuff.json`、`coin_skill.json`中的tooltip文本字段需改为BBCode格式，或由formatter自动转换
- **主题资源**：`tooltip.tres`可能需要更新以适配RichTextLabel样式
- **现有行为**：tooltip触发方式不变（hover显示），仅渲染方式和内容格式改变
