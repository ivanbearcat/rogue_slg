## 1. 基础设施搭建

- [x] 1.1 创建 `tooltip_popup.tscn` 场景（PanelContainer + RichTextLabel，bbcode_enabled=true，fit_content=true，沿用tooltip.tres视觉风格）
- [x] 1.2 创建 `TooltipManager` autoload脚本（show_tooltip/hide_tooltip接口，viewport边界自适应位置，全局唯一popup实例）
- [x] 1.3 注册TooltipManager为autoload（project.godot中添加autoload配置）
- [x] 1.4 创建 `RichTooltip` 脚本组件（提供set_rich_tooltip方法，监听mouse_enter/exit信号调用TooltipManager）

## 2. TooltipFormatter工具类

- [x] 2.1 创建 `TooltipFormatter` 工具类脚本（autoload或静态类），定义颜色常量：FAMILY_COLORS（5个家族颜色映射）、FAMILY_NAMES（英→中映射）、TAG_COLOR、INCREASE_COLOR、DECREASE_COLOR
- [x] 2.2 实现数值自动着色函数 `_colorize_numbers(text, default_tendency)`：正则匹配+/-符号、增加/减少关键词，自动添加BBCode `[b][color=...]` 标签
- [x] 2.3 实现 `format_buff(buff_meta)` 函数：[增益]前缀（绿色）+ buff_name粗体 + 数值着色描述文本 + 家族行 + 标签行
- [x] 2.4 实现 `format_debuff(debuff_meta)` 函数：[减益]前缀（红色）+ debuff_name粗体 + 数值着色（倾向红色）描述文本
- [x] 2.5 实现 `format_coin_skill(coin_skill_meta)` 函数：技能名称粗体 + 数值着色描述文本（无类型前缀）
- [x] 2.6 实现 `format_elite_slime(desc_data)` 函数：精英/Boss标识 + 门槛类型描述 + 骰子信息，数值自动着色

## 3. Buff/Debuff Tooltip改造

- [x] 3.1 改造 `buff_texture.tscn`：添加RichTooltip脚本组件，移除原生tooltip_text占位符
- [x] 3.2 改造 `debuff_texture.tscn`：添加RichTooltip脚本组件，移除原生tooltip_text占位符
- [x] 3.3 批量改造所有buff脚本的tooltip赋值：`buff_texture.tooltip_text = buff_meta["buff_tooltip"]` → `buff_texture.set_rich_tooltip(TooltipFormatter.format_buff(buff_meta))`，涉及~40个buff脚本
- [x] 3.4 批量改造所有debuff脚本的tooltip赋值：`debuff_texture.tooltip_text = buff_meta["debuff_tooltip"]` → `debuff_texture.set_rich_tooltip(TooltipFormatter.format_debuff(buff_meta))`，涉及~40个debuff脚本

## 4. Game Manager Tooltip改造

- [x] 4.1 改造商店buff图标tooltip：`buff_shop_icon_1.tooltip_text = shop_buff_1["buff_tooltip"]` → `set_rich_tooltip(TooltipFormatter.format_buff(shop_buff_1))`（3处）
- [x] 4.2 改造金币技能tooltip：所有 `coin_skill.tooltip_text = coin_skill_row["coin_skill_tooltip"]` → `set_rich_tooltip(TooltipFormatter.format_coin_skill(coin_skill_row))`（~15处）
- [x] 4.3 改造技能替换tooltip：`replace_skill.tooltip_text = ...` → `set_rich_tooltip(TooltipFormatter.format_coin_skill(...))`（3处）
- [x] 4.4 改造难度图标tooltip：`difficulty_icon.tooltip_text = current_stage_info.get("stage_type", "普通")` → `set_rich_tooltip(...)`（1处）
- [x] 4.5 改造商店金币技能图标tooltip：`shop_coin_skill_icon.tooltip_text = ...` → `set_rich_tooltip(...)`（1处）

## 5. 精英/Boss史莱姆Tooltip改造

- [x] 5.1 改造 `slime_small.gd`：将手动创建Label节点（_elite_tooltip_label）的方式改为使用TooltipManager显示BBCode tooltip
- [x] 5.2 移除 `_create_elite_tooltip()` 函数中的Label创建逻辑，改为调用TooltipFormatter.format_elite_slime()
- [x] 5.3 改造鼠标hover逻辑：不再toggle Label.visible，改为调用TooltipManager.show_tooltip/hide_tooltip

## 6. Buff调试面板改造

- [x] 6.1 改造 `buff_debug_panel.gd`：将button.tooltip_text的纯文本拼接改为使用TooltipFormatter格式化，包含家族着色和标签高亮

## 7. 测试与验证

- [x] 7.1 运行游戏，hover查看各种buff tooltip，确认BBCode渲染正确（绿色增加数值、红色减少数值）
- [x] 7.2 验证家族颜色：hover查看不同家族的buff，确认每个家族名显示对应颜色
- [x] 7.3 验证标签高亮：hover查看带tags的buff，确认标签以灰色粗体显示
- [x] 7.4 验证debuff tooltip：确认[减益]前缀红色显示，数值倾向红色着色
- [x] 7.5 验证coin_skill tooltip：确认数值着色正确，无类型前缀
- [x] 7.6 验证精英/Boss tooltip：确认BBCode格式正确，门槛信息着色
- [x] 7.7 验证tooltip位置自适应：将节点移到屏幕边缘，确认tooltip不超出viewport边界