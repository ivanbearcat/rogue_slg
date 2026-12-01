## ADDED Requirements

### Requirement: Buff tooltip格式化
系统 SHALL 将buff的原始tooltip纯文本、家族、标签等元数据格式化为BBCode字符串，包含icon图标、名称粗体、数值着色、家族名着色、标签高亮。

#### Scenario: 格式化典型buff tooltip
- **WHEN** 调用 `TooltipFormatter.format_buff(buff_meta)`，输入为 {"buff_name": "史莱姆数量攻击加分", "buff_icon": "res://images/buff_icon/slime_attack_score_increase.png", "buff_tooltip": "攻击后，每有1个史莱姆，额外增加2%倍率的分数", "family": "swarm", "tags": ["on_attack", "slime_count", "aggression"]}
- **THEN** 输出BBCode字符串 SHALL 包含：`[img=24]`图标路径、粗体名称、绿色(#0fff5b)粗体的"2%"数值、浅绿(#8BC34A)粗体的"蜂群"家族名、灰色(#AAAAAA)粗体的标签名

#### Scenario: 格式化简单buff tooltip
- **WHEN** 调用 `TooltipFormatter.format_buff(buff_meta)`，输入为 {"buff_name": "移动力+1", "buff_icon": "res://images/buff_icon/movement_plus_one.png", "buff_tooltip": "移动力+1", "family": "combo", "tags": ["movement"]}
- **THEN** 输出BBCode字符串 SHALL 包含：图标、粗体名称、绿色(#0fff5b)粗体的"+1"数值、橙红(#FF7043)粗体的"连击"家族名、灰色粗体标签名"movement"

### Requirement: Debuff tooltip格式化
系统 SHALL 将debuff的原始tooltip纯文本格式化为BBCode字符串，包含icon图标、减益标识、数值倾向红色着色。

#### Scenario: 格式化典型debuff tooltip
- **WHEN** 调用 `TooltipFormatter.format_debuff(debuff_meta)`，输入为 {"debuff_name": "攻击得分下降", "debuff_icon": "res://images/enemy_icon/attack_score_down.png", "debuff_tooltip": "每次攻击的得分-20%"}
- **THEN** 输出BBCode字符串 SHALL 包含：图标、红色(#cc0808)"▼ 减益"标识、粗体名称、红色(#cc0808)粗体的"-20%"数值

#### Scenario: 格式化无明确符号的debuff tooltip
- **WHEN** 调用 `TooltipFormatter.format_debuff(debuff_meta)`，输入为 {"debuff_name": "禁用1点", "debuff_icon": "res://images/enemy_icon/disable_one.png", "debuff_tooltip": "1点的基础分数变为0"}
- **THEN** 输出BBCode字符串 SHALL 包含：红色标注的数值"1"和"0"，因为debuff整体倾向为负面效果

### Requirement: 家族名中文映射
系统 SHALL 在TooltipFormatter中定义家族英文名→中文名的映射Dictionary，用于tooltip显示。

#### Scenario: 英文家族名转中文
- **WHEN** TooltipFormatter处理 family="swarm" 的buff
- **THEN** 家族名 SHALL 显示为"蜂群"（而非"swarm"英文原值），并使用家族专属颜色

#### Scenario: 所有家族映射完整
- **THEN** 家族映射 SHALL 包含：swarm→蜂群、coin→铸币、resonance→共鸣、combo→连击、desperation→绝境

### Requirement: 家族颜色映射
系统 SHALL 为5个家族定义固定颜色映射，tooltip中显示家族名时使用对应的家族颜色。

#### Scenario: 蜂群家族着色
- **WHEN** tooltip显示蜂群家族名
- **THEN** 家族名 SHALL 使用浅绿色(#8BC34A)显示

#### Scenario: 铸币家族着色
- **WHEN** tooltip显示铸币家族名
- **THEN** 家族名 SHALL 使用金色(#FFD700)显示

#### Scenario: 共鸣家族着色
- **WHEN** tooltip显示共鸣家族名
- **THEN** 家族名 SHALL 使用蓝色(#42A5F5)显示

#### Scenario: 连击家族着色
- **WHEN** tooltip显示连击家族名
- **THEN** 家族名 SHALL 使用橙红色(#FF7043)显示

#### Scenario: 绝境家族着色
- **WHEN** tooltip显示绝境家族名
- **THEN** 家族名 SHALL 使用紫色(#AB47BC)显示

### Requirement: 数值增加颜色标注
系统 SHALL 将tooltip文本中的增加类数值标注为绿色(#0fff5b)粗体，使玩家一眼识别增益效果。

#### Scenario: 明确增加符号着色
- **WHEN** tooltip文本包含 "+N" 或 "+N%" 模式（如"+1"、"+20%"）
- **THEN** 该数值 SHALL 被 `[b][color=#0fff5b]` 标签包裹显示为绿色粗体

#### Scenario: 增加关键词着色
- **WHEN** tooltip文本包含"增加"、"加分"、"提升"、"强化"、"额外增加"等关键词后紧跟数值
- **THEN** 该数值 SHALL 被标注为绿色粗体

### Requirement: 数值减少颜色标注
系统 SHALL 将tooltip文本中的减少类数值标注为红色(#cc0808)粗体，使玩家一眼识别负面效果。

#### Scenario: 明确减少符号着色
- **WHEN** tooltip文本包含 "-N" 或 "-N%" 模式（如"-1"、"-20%"）
- **THEN** 该数值 SHALL 被 `[b][color=#cc0808]` 标签包裹显示为红色粗体

#### Scenario: 减少关键词着色
- **WHEN** tooltip文本包含"减少"、"下降"、"损失"、"禁用"等关键词后紧跟数值
- **THEN** 该数值 SHALL 被标注为红色粗体

### Requirement: Debuff整体着色倾向
系统 SHALL 对debuff类tooltip默认使用红色着色倾向，buff类tooltip默认使用绿色着色倾向，当文本中无明确增减符号时提供上下文推断。

#### Scenario: Debuff纯数值文本
- **WHEN** debuff tooltip文本为"1点的基础分数变为0"（无明确的+/-符号）
- **THEN** 该数值"1"和"0" SHALL 被标注为红色，因为debuff整体倾向为负面效果

### Requirement: 标签高亮格式
系统 SHALL 将标签(tags)以灰色(#AAAAAA)粗体方式高亮显示，与正文视觉区分但不抢焦点。

#### Scenario: 标签着色显示
- **WHEN** tooltip显示标签列表
- **THEN** 每个标签名 SHALL 被 `[b][color=#AAAAAA]` 包裹显示为灰色粗体

### Requirement: Buff tooltip布局结构
格式化后的buff tooltip BBCode字符串 SHALL 使用统一的布局结构：图标+名称行 → 家族行 → 描述文本行 → 标签行。

#### Scenario: Buff tooltip完整布局
- **WHEN** 格式化一个带有家族和标签的buff tooltip
- **THEN** BBCode输出 SHALL 格式为：`[img=24]{icon}[/img] [b][font_size=18]{name}[/font_size][/b]\n[color={family_color}]{family_cn}系[/color]\n{描述文本（数值已着色）}\n[color=#AAAAAA][b]{tag1}[/b] [b]{tag2}[/b][/color]`

#### Scenario: 无家族无标签的tooltip
- **WHEN** 格式化一个无family和tags的debuff tooltip
- **THEN** BBCode输出 SHALL 仅包含图标+名称行和描述文本行，不显示家族/标签行

#### Scenario: Debuff tooltip布局
- **WHEN** 格式化一个debuff tooltip
- **THEN** BBCode输出 SHALL 格式为：`[img=24]{icon}[/img] [color=#cc0808]▼ 减益[/color] [b][font_size=18]{name}[/font_size][/b]\n{描述文本（数值倾向红色着色）}`

## MODIFIED Requirements

### Requirement: Buff脚本tooltip赋值方式
所有buff脚本的tooltip赋值 SHALL 从设置Godot原生`tooltip_text`属性改为调用`set_rich_tooltip()`方法传入BBCode格式化后的字符串。

#### Scenario: Buff脚本设置BBCode tooltip
- **WHEN** buff脚本的`set_buff()`方法执行
- **THEN** tooltip赋值 SHALL 从 `buff_texture.tooltip_text = buff_meta["buff_tooltip"]` 改为 `buff_texture.set_rich_tooltip(TooltipFormatter.format_buff(buff_meta))`

#### Scenario: Debuff脚本设置BBCode tooltip
- **WHEN** debuff脚本的`set_buff()`方法执行
- **THEN** tooltip赋值 SHALL 从 `debuff_texture.tooltip_text = buff_meta["debuff_tooltip"]` 改为 `debuff_texture.set_rich_tooltip(TooltipFormatter.format_debuff(buff_meta))`

#### Scenario: 特殊buff动态tooltip
- **WHEN** type_guard_buff或point_guard_buff脚本需追加动态文本（如"（免疫X）"）
- **THEN** 格式化器 SHALL 支持额外参数传入，将动态追加的文本也纳入BBCode格式化
