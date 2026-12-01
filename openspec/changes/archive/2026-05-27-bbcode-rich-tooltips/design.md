## Context

当前rogue_slg项目中所有tooltip使用Godot原生`tooltip_text`属性，由`TooltipPanel`+`TooltipLabel`（普通Label节点）渲染纯文本。项目已存在26个`RichTextLabel`节点（`bbcode_enabled=true`），并在`debuff_effect_label`、`buff_shop_rlabel`等位置使用`[img]`标签，说明BBCode基础设施已有。

5个家族系统（swarm/coin/resonance/combo/desperation）在`buff.json`和`buff.gd`中定义，tags为自由格式字符串数组。现有颜色系统包括`effect_manager.gd`中的`{"green":"00ff00","red":"ff0000","purple":"ff00ff"}`。

核心约束：Godot原生tooltip使用Label节点，**不支持BBCode**。必须替换为自定义tooltip机制。

## Goals / Non-Goals

**Goals:**
- 所有tooltip支持BBCode渲染，数值增减自动着色（增加绿色，减少红色）
- 5个家族各有专属颜色，tooltip中家族名着色显示
- 标签（tags）以粗体+颜色方式突出显示
- 改造范围覆盖：buff/debuff/coin_skill/精英BOSS/商店等所有tooltip入口
- 复用项目已有的BBCode模式和RichTextLabel基础设施

**Non-Goals:**
- 不改造`addons/`目录下的tooltip（script-ide等第三方插件）
- 不改造Godot编辑器内部tooltip（ItemList tooltip等无关UI）
- 不做tooltip动画效果（仅富文本格式）
- 不改变tooltip触发机制（hover触发方式不变）
- 不做tooltip多语言/国际化（仅中文）

## Decisions

### Decision 1: 自定义Tooltip Popup vs 修改原生TooltipLabel主题

**选择**：自定义Tooltip Popup（PopupPanel + RichTextLabel）

**理由**：Godot原生tooltip系统硬编码使用`TooltipLabel`（Label节点），`tooltip_text`属性赋值后由引擎内部创建TooltipPanel/TooltipLabel渲染。Label不支持BBCode。只有两种方案：
- **方案A**：重写`_make_custom_tooltip()`方法，返回自定义Control（RichTextLabel），保持原生tooltip触发机制
- **方案B**：完全自建tooltip系统（自行监听mouse_enter/exit，创建/销毁popup）

方案A更优：复用Godot的tooltip触发时序、位置计算、自动隐藏机制，仅需替换渲染节点。改动最小，与现有代码兼容性最好。

**方案A实现**：在每个需要tooltip的节点上，重写`_make_custom_tooltip(for_position)`虚函数，返回一个包含RichTextLabel的PanelContainer。Godot引擎会自动将返回的Control作为tooltip弹出。

### Decision 2: Tooltip内容格式化策略

**选择**：创建`TooltipFormatter`工具类，集中管理BBCode转换

**理由**：~80个buff脚本+game_manager中的~20处赋值+debug_panel+slime_small，如果各自拼接BBCode字符串，维护成本极高。集中formatter可：
- 统一数值着色逻辑（正数→绿，负数→红）
- 统一家族颜色映射
- 统一标签高亮格式
- 简化各调用点代码（一行调用替代多行拼接）

**替代方案**（否决）：在JSON配置文件中直接写BBCode字符串。否决原因：数值着色需要运行时判断正负，家族/标签着色需要运行时元数据，纯静态BBCode无法实现。

### Decision 3: 家族颜色映射

**选择**：硬编码颜色常量Dictionary，与家族名一一对应

```
swarm        → #8BC34A (浅绿 - 蜂群/自然感)
coin         → #FFD700 (金色 - 金币/经济感)
resonance    → #42A5F5 (蓝色 - 共鸣/和谐感)
combo        → #FF7043 (橙红 - 连击/爆发感)
desperation  → #AB47BC (紫色 - 绝境/危险感)
```

**理由**：5个家族固定不变（buff.gd注释明确列出），无需动态配置。颜色选择基于游戏直觉映射：蜂群=绿，金币=金，共鸣=蓝，连击=橙，绝境=紫。

### Decision 4: 数值着色规则

**选择**：正则匹配+符号判断

规则：
- 匹配模式：`+N`、`+N%`、`增加N`、`N%倍率` → 绿色 `[color=#00ff00]`
- 匹配模式：`-N`、`-N%`、`减少N`、`下降N%` → 红色 `[color=#ff0000]`
- 模糊模式：包含"增加/加分/提升/强化"关键词的数值 → 绿色
- 模糊模式：包含"减少/下降/禁用/损失/脆弱"关键词的数值 → 红色
- 纯数值（如"1点的基础分数变为0"）：根据上下文判断，debuff默认红色

**替代方案**（否决）：在JSON中为每个tooltip标注数值类型。否决原因：配置量大，维护成本高，且debuff/buff的分类本身就是暗示。

### Decision 5: 标签高亮格式

**选择**：`[b][color=#AAAAAA]标签名[/color][/b]`

标签使用灰色+粗体，不使用家族颜色（标签不属于家族），视觉上与正文区分但不抢焦点。

### Decision 6: Tooltip场景结构

**选择**：新建`tooltip_popup.tscn`场景（PanelContainer + RichTextLabel），作为`_make_custom_tooltip`返回的节点

场景结构：
```
PanelContainer (主题沿用tooltip.tres的黑色背景+白色边框+圆角)
  └── RichTextLabel (bbcode_enabled=true, fit_content=true, 自适应大小)
```

复用`tooltip.tres`的StyleBoxFlat样式（黑色背景0.98透明度、白色3px边框、8px圆角），确保视觉风格与原tooltip一致。

## Risks / Trade-offs

- **[Risk] ~80个buff脚本需逐一改造** → Mitigation：所有buff脚本统一调用`TooltipFormatter.format_buff_tooltip(buff_meta)`，改动模式相同（一行替换），可批量执行
- **[Risk] `_make_custom_tooltip`需在每个节点类型上实现** → Mitigation：创建`RichTooltip`脚本组件，继承后自动获得BBCode tooltip能力；或用工具函数为TextureRect等动态注入
- **[Risk] 数值着色正则可能误判** → Mitigation：优先匹配明确符号(+/-)，模糊关键词仅作为补充；debuff/buff分类作为默认倾向
- **[Risk] RichTextLabel性能开销比Label略高** → Mitigation：tooltip仅在hover时创建，不常驻，性能影响可忽略
- **[Trade-off] 不在JSON中写BBCode** → 优点：运行时灵活性高，数值可动态着色；缺点：formatter逻辑需覆盖所有文本模式

## Migration Plan

1. 先创建`TooltipFormatter`工具类和`tooltip_popup.tscn`场景
2. 创建`RichTooltip`脚本组件（提供`_make_custom_tooltip`+`set_rich_tooltip`方法）
3. 改造`buff_texture.tscn`和`debuff_texture.tscn`，挂载`RichTooltip`脚本
4. 批量改造~80个buff脚本的tooltip赋值（`tooltip_text = ...` → `set_rich_tooltip(...)`)
5. 改造`game_manager.gd`中~20处tooltip赋值
6. 改造`slime_small.gd`的精英tooltip
7. 改造`buff_debug_panel.gd`
8. 测试所有tooltip显示效果

Rollback：如果BBCode tooltip出现问题，各节点仍保留原生`tooltip_text`属性作为fallback，只需移除`RichTooltip`脚本即可恢复纯文本tooltip。

## Open Questions

- 数值着色的精确正则模式需在实际tooltip文本上验证，可能需要逐条调整
- 是否需要为coin_skill也添加家族/标签元数据（当前coin_skill.json无family/tags字段）