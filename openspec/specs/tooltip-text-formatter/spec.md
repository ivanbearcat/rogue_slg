## ADDED Requirements

### Requirement: Buff tooltip格式化
系统 SHALL 将buff的原始tooltip纯文本、家族、标签等元数据格式化为BBCode字符串，包含数值着色、家族名着色、标签高亮。

#### Scenario: 格式化典型buff tooltip
- **WHEN** 调用 `TooltipFormatter.format_buff_tooltip(buff_meta)`，输入为 {"buff_tooltip": "攻击后，每有1个史莱姆，额外增加2%倍率的分数", "family": "swarm", "tags": ["on_attack", "slime_count", "aggression"]}
- **THEN** 输出BBCode字符串 SHALL 包含：绿色粗体的"2%"数值、橙色粗体的"蜂群"家族名、灰色粗体的标签名"on_attack"、"slime_count"、"aggression"

#### Scenario: 格式化简单buff tooltip
- **WHEN** 调用 `TooltipFormatter.format_buff_tooltip(buff_meta)`，输入为 {"buff_tooltip": "移动力+1", "family": "combo", "tags": ["movement"]}
- **THEN** 输出BBCode字符串 SHALL 包含：绿色粗体的"+1"数值、蓝色粗体的"连击"家族名、灰色粗体的标签名"movement"

### Requirement: Debuff tooltip格式化
系统 SHALL 将debuff的原始tooltip纯文本格式化为BBCode字符串，减少类数值标注红色，debuff整体倾向红色着色。

#### Scenario: 格式化典型debuff tooltip
- **WHEN** 调用 `TooltipFormatter.format_debuff_tooltip(debuff_meta)`，输入为 {"debuff_tooltip": "每次攻击的得分-20%", "debuff_type": "post_attack_buff"}
- **THEN** 输出BBCode字符串 SHALL 包含：红色粗体的"-20%"数值

#### Scenario: 格式化无明确符号的debuff tooltip
- **WHEN** 调用 `TooltipFormatter.format_debuff_tooltip(debuff_meta)`，输入为 {"debuff_tooltip": "1点的基础分数变为0"}
- **THEN** 输出BBCode字符串 SHALL 包含：红色标注的数值"1"和"0"，因为debuff整体倾向为负面效果

### Requirement: Coin skill tooltip格式化
系统 SHALL 将coin_skill的原始tooltip纯文本格式化为BBCode字符串，数值增减着色。

#### Scenario: 格式化增加类coin skill tooltip
- **WHEN** 调用 `TooltipFormatter.format_coin_skill_tooltip(skill_meta)`，输入为 {"coin_skill_tooltip": "能量+1"}
- **THEN** 输出BBCode字符串 SHALL 包含：绿色粗体的"+1"数值

#### Scenario: 格式化减少类coin skill tooltip
- **WHEN** 调用 `TooltipFormatter.format_coin_skill_tooltip(skill_meta)`，输入为 {"coin_skill_tooltip": "骰子点数-1"}
- **THEN** 输出BBCode字符串 SHALL 包含：红色粗体的"-1"数值

### Requirement: 精英/Boss史莱姆tooltip格式化
系统 SHALL 将精英/Boss史莱姆的描述文本格式化为BBCode字符串，包含骰型门槛信息着色。

#### Scenario: 格式化精英史莱姆tooltip
- **WHEN** 调用 `TooltipFormatter.format_elite_tooltip(is_elite, gate_type, gate_count, dice_point)`
- **THEN** 输出BBCode字符串 SHALL 包含："精英史莱姆"标题、门槛类型描述、红色标注的骰型要求数量

#### Scenario: 格式化Boss史莱姆tooltip
- **WHEN** 调用 `TooltipFormatter.format_boss_tooltip(is_boss, gate_type, gate_count, dice_point)`
- **THEN** 输出BBCode字符串 SHALL 包含："BOSS史莱姆"标题、门槛类型描述、紫色标注的boss骰型要求

### Requirement: 家族名中文映射
系统 SHALL 在TooltipFormatter中定义家族英文名→中文名的映射Dictionary，用于tooltip显示。

#### Scenario: 英文家族名转中文
- **WHEN** TooltipFormatter处理 family="swarm" 的buff
- **THEN** 家族名 SHALL 显示为"蜂群"（而非"swarm"英文原值），并使用家族专属颜色

#### Scenario: 所有家族映射完整
- **THEN** 家族映射 SHALL 包含：swarm→蜂群、coin→金币、resonance→共鸣、combo→连击、desperation→绝境

### Requirement: Tooltip布局结构
格式化后的tooltip BBCode字符串 SHALL 使用统一的布局结构：描述文本行 + 家族标签行（如有）。

#### Scenario: Buff tooltip完整布局
- **WHEN** 格式化一个带有家族和标签的buff tooltip
- **THEN** BBCode输出 SHALL 格式为："[描述文本（数值已着色）]\n[color=家族色][b]家族名[/b][/color] | [b][color=#AAAAAA]标签1[/color][/b] [b][color=#AAAAAA]标签2[/color][/b]"

#### Scenario: 无家族无标签的tooltip
- **WHEN** 格式化一个无family和tags的debuff tooltip
- **THEN** BBCode输出 SHALL 仅包含描述文本行（数值已着色），不显示家族/标签行

#### Scenario: 有家族无标签的tooltip
- **WHEN** 格式化一个有family但无tags的buff tooltip
- **THEN** BBCode输出 SHALL 显示家族行但不显示标签部分