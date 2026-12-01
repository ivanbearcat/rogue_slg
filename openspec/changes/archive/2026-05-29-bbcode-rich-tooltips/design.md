## Context

当前rogue_slg项目中所有tooltip使用Godot原生`tooltip_text`属性，由`TooltipPanel`+`TooltipLabel`（普通Label节点）渲染纯文本。项目已存在26个`RichTextLabel`节点（`bbcode_enabled=true`），并在`debuff_effect_label`、`buff_shop_rlabel`等位置使用`[img]`标签和`[color]`标签，说明BBCode基础设施已有。

5个家族系统（swarm/coin/resonance/combo/desperation）在`buff.json`和`buff.gd`中定义，tags为自由格式字符串数组。现有颜色系统包括`game_manager.gd`中的`{"red":"cc0808","green":"0fff5b"}`以及`current.gd`中的4色史莱姆映射`{"green":Color(0.3,0.8,0.3),"red":Color(0.9,0.3,0.3),"blue":Color(0.3,0.5,0.9),"yellow":Color(0.9,0.85,0.2)}`。

精英/BOSS史莱姆tooltip使用完全独立的系统——手动创建Label节点+StyleBoxFlat，固定位置在史莱姆上方，z_index=100，mouse_enter/exit手动toggle visible。

核心约束：Godot原生tooltip使用Label节点，**不支持BBCode**。必须替换为自定义tooltip机制。

## Goals / Non-Goals

**Goals:**
- 所有tooltip支持BBCode渲染，数值增减自动着色（增加绿色`0fff5b`，减少红色`cc0808`）
- 5个家族各有专属颜色，tooltip中家族名着色显示
- 标签（tags）以粗体+灰色方式突出显示
- tooltip标题行显示buff/debuff/coin_skill的icon图标（`[img]`标签）
- 改造范围覆盖：buff/debuff/coin_skill/精英BOSS/商店等所有tooltip入口
- 精英/BOSS史莱姆tooltip保持固定位置（在史莱姆上方），而非mouse-follow
- 复用项目已有的BBCode模式和RichTextLabel基础设施

**Non-Goals:**
- 不改造`addons/`目录下的tooltip（script-ide等第三方插件）
- 不改造Godot编辑器内部tooltip（ItemList tooltip等无关UI）
- 不做tooltip动画效果（仅富文本格式）
- 不做tooltip多语言/国际化（仅中文）
- 不使用`_make_custom_tooltip()`方法（有fit_content已知bug）

## Decisions

### Decision 1: TooltipManager Autoload vs _make_custom_tooltip()

**选择**：TooltipManager Autoload + tooltip_popup.tscn场景

**理由**：
- `_make_custom_tooltip()`有已知bug：`RichTextLabel.fit_content=true`在PopupPanel中不正常工作（Godot Issue #79429），需`finished` signal workaround
- `_make_custom_tooltip()`需在每个节点类型上重写虚函数（TextureRect/TextureButton/Label等），改造成本高
- TooltipManager Autoload提供全局唯一popup实例，统一管理show/hide/viewport边界自适应
- 项目已有manual show/hide模式（slime_small.gd的精英tooltip），团队对此模式熟悉
- Autoload模式对所有tooltip入口点（buff/debuff/coin_skill/slime）都是一行调用

**实现**：
- `TooltipManager`作为Autoload，持有`tooltip_popup.tscn`场景实例
- `show_tooltip(node: Control, bbcode_text: String, offset: Vector2 = Vector2(20, 10))`：将popup定位在node附近+offset，设置bbcode_text，显示popup
- `show_tooltip_at(position: Vector2, bbcode_text: String)`：在指定位置显示（用于精英/BOSS史莱姆固定位置tooltip）
- `hide_tooltip()`：隐藏popup
- viewport边界自适应：popup位置超出viewport时自动调整

**替代方案**（否决）：完全自建tooltip系统（自行监听mouse_enter/exit）— 此方案需在每个节点添加信号连接，但TooltipManager可以在内部统一处理，调用者只需调用show/hide即可

### Decision 2: Tooltip内容格式化策略

**选择**：创建`TooltipFormatter`静态工具类，集中管理BBCode转换

**理由**：~80个buff脚本+game_manager中的~15处赋值+debug_panel+slime_small，如果各自拼接BBCode字符串，维护成本极高。集中formatter可：
- 统一数值着色逻辑（正数→绿`0fff5b`，负数→红`cc0808`）
- 统一家族颜色映射
- 统一标签高亮格式
- 统一icon嵌入格式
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

**补充颜色**（从项目已有色扩展）：
- 数值增加：`#0fff5b`（项目已有绿色，从game_manager.gd）
- 数值减少：`#cc0808`（项目已有红色，从game_manager.gd）
- 标签颜色：`#AAAAAA`（灰色，不抢焦点）
- 精英标识：`#cc0808`（红色，与精英史莱姆轮廓色一致）
- BOSS标识：`#AB47BC`（紫色，与BOSS轮廓色一致）

### Decision 4: 数值着色规则

**选择**：正则匹配+符号判断+类型倾向

规则：
- 明确符号：`+N`、`+N%` → 绿色 `[color=#0fff5b]`
- 明确符号：`-N`、`-N%` → 红色 `[color=#cc0808]`
- 关词模式：包含"增加/加分/提升/强化/额外"关键词的数值 → 绿色
- 关词模式：包含"减少/下降/禁用/损失/脆弱/扣"关键词的数值 → 红色
- 默认倾向：buff tooltip默认绿色倾向，debuff tooltip默认红色倾向
- 特殊处理：`"X的基础分数变为0"` → 红色（debuff语境）

### Decision 5: 标签高亮格式

**选择**：`[b][color=#AAAAAA]标签名[/color][/b]`

标签使用灰色+粗体，不使用家族颜色（标签不属于家族），视觉上与正文区分但不抢焦点。

### Decision 6: Tooltip场景结构

**选择**：新建`tooltip_popup.tscn`场景（PanelContainer + MarginContainer + RichTextLabel）

场景结构：
```
PanelContainer (top_level=true, 主题沿用tooltip.tres的黑色背景+白色边框+圆角)
  └── MarginContainer (content_margin_all=8)
      └── RichTextLabel (bbcode_enabled=true, fit_content=true, custom_minimum_size.x=250,
                         autowrap_mode=WORD_SMART, scroll_active=false, mouse_filter=IGNORE)
```

复用`tooltip.tres`的StyleBoxFlat样式（黑色背景0.98透明度、白色3px边框、8px圆角、阴影），确保视觉风格与原tooltip一致。

### Decision 7: Tooltip内容模板格式

**Buff tooltip模板**：
```
[img=24]{buff_icon_path}[/img] [b][font_size=18]{buff_name}[/font_size][/b]
[color={family_color}]{family_cn_name}系[/color]

{auto_colorized_buff_tooltip}

[color=#AAAAAA][b]{tag1}[/b] [b]{tag2}[/b] ...[/color]
```

**Debuff tooltip模板**：
```
[img=24]{debuff_icon_path}[/img] [color=#cc0808]▼ 减益[/color] [b][font_size=18]{debuff_name}[/font_size][/b]

{auto_colorized_debuff_tooltip (倾向红色)}
```

**Coin Skill tooltip模板**：
```
[img=24]{coin_skill_icon_path}[/img] [b][font_size=18]{coin_skill_name}[/font_size][/b]

{auto_colorized_coin_skill_tooltip}
```

**精英/BOSS史莱姆tooltip模板**：
```
[color=#cc0808]★ 精英史莱姆[/color] / [color=#AB47BC]★ BOSS史莱姆[/color]
[color=#FFD700]需要: {gate_type_cn} ×{gate_count}[/color]
骰子: [b]{dice_point}点[/b] [img=12]{dice_color_icon}[/img]
```

**家族名中英映射**：
```
swarm → 蜂群
coin → 铸币
resonance → 共鸣
combo → 连击
desperation → 绝境
```

### Decision 8: 精英/BOSS tooltip定位策略

**选择**：固定位置（在史莱姆上方），与当前行为一致

**理由**：
- 精英/BOSS史莱姆tooltip需要快速扫视，固定位置比mouse-follow更方便
- 当前实现就是固定位置（`position = Vector2(-80, -40)`），保持用户体验不变
- 使用`TooltipManager.show_tooltip_at(position, bbcode_text)`而非`show_tooltip(node, bbcode_text)`

**实现**：在slime_small.gd中，mouse_enter时调用`TooltipManager.show_tooltip_at(self.global_position + Vector2(-80, -40), formatted_text)`，mouse_exit时调用`TooltipManager.hide_tooltip()`。

### Decision 9: Tooltip触发机制

**选择**：调用方手动监听mouse_enter/exit信号

**理由**：
- TooltipManager是Autoload，不自动绑定信号
- 各调用方（buff_texture, debuff_texture, shop_icon等）已有tooltip_text属性触发Godot原生tooltip
- 改造后需移除tooltip_text，改为mouse_enter时调用TooltipManager.show_tooltip，mouse_exit时调用TooltipManager.hide_tooltip
- 对于buff/debuff_texture场景，可以在场景脚本中统一监听信号

**实现**：创建`RichTooltip`脚本组件，挂载到buff_texture.tscn和debuff_texture.tscn上，自动监听mouse_enter/exit并调用TooltipManager。其他节点在各自脚本中手动调用。

## Risks / Trade-offs

- **[Risk] ~80个buff脚本需逐一改造** → Mitigation：所有buff脚本统一调用`TooltipFormatter.format_buff(buff_meta)`，改动模式相同（一行替换），可批量执行
- **[Risk] 数值着色正则可能误判** → Mitigation：优先匹配明确符号(+/-)，模糊关键词仅作为补充；debuff/buff分类作为默认倾向
- **[Risk] RichTextLabel性能开销比Label略高** → Mitigation：tooltip仅在hover时创建，不常驻，性能影响可忽略
- **[Risk] 精英tooltip从Label改为TooltipManager可能改变视觉效果** → Mitigation：复用tooltip.tres的StyleBoxFlat样式，与原Label的StyleBoxFlat背景风格一致
- **[Trade-off] 不在JSON中写BBCode** → 优点：运行时灵活性高，数值可动态着色；缺点：formatter逻辑需覆盖所有文本模式
- **[Trade-off] Autoload而非_make_custom_tooltip** → 优点：全局管理、viewport自适应、无需每节点重写虚函数；缺点：需手动监听mouse信号而非复用Godot内置触发机制

## Migration Plan

1. 创建`TooltipFormatter`工具类和`tooltip_popup.tscn`场景
2. 创建`TooltipManager` autoload脚本并注册
3. 创建`RichTooltip`脚本组件（提供`set_rich_tooltip`方法，监听mouse_enter/exit调用TooltipManager）
4. 改造`buff_texture.tscn`和`debuff_texture.tscn`，挂载`RichTooltip`脚本，移除原生tooltip_text和tooltip.tres主题
5. 批量改造~40个buff脚本的tooltip赋值
6. 批量改造~20个debuff脚本的tooltip赋值
7. 改造`game_manager.gd`中~15处tooltip赋值
8. 改造`slime_small.gd`的精英tooltip（移除手动Label，改为TooltipManager）
9. 改造`buff_debug_panel.gd`
10. 改造`drop_selection_ui.gd`
11. 测试所有tooltip显示效果

Rollback：如果BBCode tooltip出现问题，移除TooltipManager autoload、移除RichTooltip脚本、恢复tooltip_text赋值即可回退到纯文本tooltip。

## Open Questions

- 数值着色的精确正则模式需在实际tooltip文本上验证，可能需要逐条调整
- 是否需要为coin_skill也添加家族/标签元数据（当前coin_skill.json无family/tags字段）
- buff_texture.tscn/debuff_texture.tscn移除tooltip.tres主题后，tooltip_popup.tscn是否需要单独的主题资源