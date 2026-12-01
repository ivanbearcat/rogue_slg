## ADDED Requirements

### Requirement: Coin skill tooltip格式化
系统 SHALL 将coin_skill的原始tooltip纯文本格式化为BBCode字符串，包含icon图标、名称粗体、数值增减着色。

#### Scenario: 格式化增加类coin skill tooltip
- **WHEN** 调用 `TooltipFormatter.format_coin_skill(skill_meta)`，输入为 {"coin_skill_name": "能量+1", "coin_skill_icon": "res://images/coin_skill_icon/add_power.png", "coin_skill_tooltip": "能量+1"}
- **THEN** 输出BBCode字符串 SHALL 包含：`[img=24]`图标路径、粗体名称、绿色(#0fff5b)粗体的"+1"数值

#### Scenario: 格式化减少类coin skill tooltip
- **WHEN** 调用 `TooltipFormatter.format_coin_skill(skill_meta)`，输入为 {"coin_skill_name": "骰子-1", "coin_skill_icon": "res://images/coin_skill_icon/dice-1.png", "coin_skill_tooltip": "骰子点数-1"}
- **THEN** 输出BBCode字符串 SHALL 包含：红色(#cc0808)粗体的"-1"数值

#### Scenario: 格式化纯描述类coin skill tooltip
- **WHEN** 调用 `TooltipFormatter.format_coin_skill(skill_meta)`，输入为 {"coin_skill_name": "重掷所有", "coin_skill_icon": "res://images/coin_skill_icon/reroll_all.png", "coin_skill_tooltip": "重掷全场所有史莱姆"}
- **THEN** 输出BBCode字符串 SHALL 包含：图标、粗体名称、描述文本（无数值则不着色）

## MODIFIED Requirements

### Requirement: 商店金币技能tooltip赋值
game_manager.gd中商店金币技能图标的tooltip赋值 SHALL 从设置Godot原生`tooltip_text`属性改为调用TooltipManager显示BBCode格式化后的字符串。

#### Scenario: 商店金币技能图标tooltip
- **WHEN** game_manager设置商店金币技能图标的tooltip
- **THEN** 赋值 SHALL 从 `shop_coin_skill_icon.tooltip_text = shop_coin_skill_row["coin_skill_tooltip"]` 改为 `TooltipManager.set_tooltip(shop_coin_skill_icon, TooltipFormatter.format_coin_skill(shop_coin_skill_row))`

### Requirement: 技能替换按钮tooltip赋值
game_manager.gd中技能替换按钮的tooltip赋值 SHALL 从拼接纯文本改为BBCode格式化。

#### Scenario: 技能替换按钮tooltip
- **WHEN** game_manager设置技能替换按钮的tooltip
- **THEN** 赋值 SHALL 从 `replace_skill_1.tooltip_text = name + ": " + tooltip` 改为 `TooltipManager.set_tooltip(replace_skill_1, TooltipFormatter.format_coin_skill(skill_data))`

### Requirement: 金币技能按钮tooltip赋值
game_manager.gd中金币技能按钮的tooltip赋值 SHALL 从设置纯文本改为BBCode格式化。

#### Scenario: 金币技能按钮tooltip
- **WHEN** game_manager设置金币技能按钮的tooltip
- **THEN** 赋值 SHALL 从 `coin_skill_1.tooltip_text = coin_skill_row["coin_skill_tooltip"]` 改为 `TooltipManager.set_tooltip(coin_skill_1, TooltipFormatter.format_coin_skill(coin_skill_row))`

### Requirement: Coin skill tooltip布局结构
格式化后的coin_skill tooltip BBCode字符串 SHALL 使用统一的布局结构：图标+名称行 → 描述文本行。

#### Scenario: Coin skill tooltip完整布局
- **WHEN** 格式化一个coin_skill tooltip
- **THEN** BBCode输出 SHALL 格式为：`[img=24]{icon}[/img] [b][font_size=18]{name}[/font_size][/b]\n{描述文本（数值已着色）}`
