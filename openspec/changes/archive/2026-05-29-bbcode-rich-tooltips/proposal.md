## Why

当前rogue_slg项目中所有tooltip使用Godot原生`tooltip_text`属性，由TooltipPanel+TooltipLabel（普通Label节点）渲染纯文本。Label不支持BBCode，导致：
- 数值增减无法视觉区分（+3%和-3%看起来一样）
- buff家族（swarm/coin/resonance/combo/desperation）没有专属颜色标识
- 标签（tags）无法突出显示
- buff/debuff/coin_skill图标无法在tooltip内展示
- 精英/BOSS史莱姆使用独立的手动Label实现，与其他tooltip系统不统一

项目已存在26个RichTextLabel节点（bbcode_enabled=true），并在商店价格、技能标签等位置使用`[img]`和`[color]`标签，BBCode基础设施已成熟。

## what Changes

- 创建BBCode富文本tooltip模板场景（`tooltip_popup.tscn`）：PanelContainer + MarginContainer + RichTextLabel
- 创建`TooltipManager` autoload脚本：全局tooltip显示/隐藏管理，viewport边界自适应
- 创建`TooltipFormatter`静态工具类：集中BBCode格式转换（数值着色、家族着色、标签高亮、图标嵌入）
- 改造所有buff脚本（~40个）的tooltip赋值：`tooltip_text = buff_meta["buff_tooltip"]` → `TooltipManager.set_tooltip(node, TooltipFormatter.format_buff(buff_meta))`
- 改造所有debuff脚本（~20个）的tooltip赋值
- 改造`game_manager.gd`中~15处tooltip赋值（商店buff图标、金币技能、技能替换、难度图标）
- 改造`slime_small.gd`的精英/BOSS tooltip：从手动Label改为TooltipManager统一系统
- 改造`buff_debug_panel.gd`的tooltip拼接
- 改造`drop_selection_ui.gd`的tooltip
- 移除`buff_texture.tscn`和`debuff_texture.tscn`的原生tooltip_text占位符和tooltip.tres主题引用

## capabilities

### new: bbcode-tooltip

BBCode富文本tooltip系统，支持颜色、图标、粗体、数值自动着色、家族颜色、标签高亮

### modified: buff-tooltip-rendering

所有buff/debuff的tooltip从纯文本渲染改为BBCode富文本渲染

### modified: coin-skill-tooltip-rendering

金币技能tooltip从纯文本改为BBCode富文本渲染

### modified: elite-boss-tooltip

精英/BOSS史莱姆tooltip从独立手动Label改为统一的TooltipManager系统

## impact

- **代码**：~80个buff脚本需改造tooltip赋值（模式相同，一行替换），`game_manager.gd`约15处，`slime_small.gd`精英tooltip逻辑，`buff_debug_panel.gd`，`drop_selection_ui.gd`
- **场景**：`buff_texture.tscn`和`debuff_texture.tscn`移除原生tooltip配置，新增`tooltip_popup.tscn`模板场景
- **Autoload**：新增`TooltipManager` autoload注册
- **依赖**：无新增外部依赖，仅使用项目已有的RichTextLabel和BBCode基础设施
- **回退**：保留原生`tooltip_text`属性作为fallback，移除TooltipManager脚本即可恢复纯文本tooltip