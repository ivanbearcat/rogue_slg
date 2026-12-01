## ADDED Requirements

### Requirement: 数值增加颜色标注
系统 SHALL 将tooltip文本中的增加类数值标注为绿色(#00ff00)，使玩家一眼识别增益效果。

#### Scenario: 明确增加符号着色
- **WHEN** tooltip文本包含 "+N" 或 "+N%" 模式（如"+1"、"+20%"）
- **THEN** 该数值 SHALL 被BBCode `[color=#00ff00]` 标签包裹显示为绿色

#### Scenario: 增加关键词着色
- **WHEN** tooltip文本包含"增加"、"加分"、"提升"、"强化"、"额外增加"等关键词后紧跟数值（如"增加2%"、"额外增加40%倍率"）
- **THEN** 该数值 SHALL 被标注为绿色

#### Scenario: 增加类数值粗体显示
- **WHEN** 增加类数值被着色
- **THEN** 该数值 SHALL 同时被 `[b]` 标签包裹，显示为绿色粗体

### Requirement: 数值减少颜色标注
系统 SHALL 将tooltip文本中的减少类数值标注为红色(#ff0000)，使玩家一眼识别负面效果。

#### Scenario: 明确减少符号着色
- **WHEN** tooltip文本包含 "-N" 或 "-N%" 模式（如"-1"、"-20%"）
- **THEN** 该数值 SHALL 被BBCode `[color=#ff0000]` 标签包裹显示为红色

#### Scenario: 减少关键词着色
- **WHEN** tooltip文本包含"减少"、"下降"、"损失"、"禁用"等关键词后紧跟数值（如"分数下降20%"、"防御-1"）
- **THEN** 该数值 SHALL 被标注为红色

#### Scenario: 减少类数值粗体显示
- **WHEN** 减少类数值被着色
- **THEN** 该数值 SHALL 同时被 `[b]` 标签包裹，显示为红色粗体

### Requirement: Debuff整体着色倾向
系统 SHALL 对debuff类tooltip默认使用红色着色倾向，buff类tooltip默认使用绿色着色倾向，当文本中无明确增减符号时提供上下文推断。

#### Scenario: Debuff纯数值文本
- **WHEN** debuff tooltip文本为"1点的基础分数变为0"（无明确的+/-符号）
- **THEN** 该数值"1"和"0" SHALL 被标注为红色，因为debuff整体倾向为负面效果

#### Scenario: Buff纯数值文本
- **WHEN** buff tooltip文本为"移动力+1"（含明确增加符号）
- **THEN** "+1" SHALL 被标注为绿色

### Requirement: 家族颜色映射
系统 SHALL 为5个家族定义固定颜色映射，tooltip中显示家族名时使用对应的家族颜色。

#### Scenario: 蜂群家族着色
- **WHEN** tooltip显示"家族: swarm"或"蜂群"
- **THEN** 家族名 SHALL 使用橙色(#e67e22)显示

#### Scenario: 金币家族着色
- **WHEN** tooltip显示"家族: coin"或"金币"
- **THEN** 家族名 SHALL 使用金色(#f1c40f)显示

#### Scenario: 共鸣家族着色
- **WHEN** tooltip显示"家族: resonance"或"共鸣"
- **THEN** 家族名 SHALL 使用紫色(#9b59b6)显示

#### Scenario: 连击家族着色
- **WHEN** tooltip显示"家族: combo"或"连击"
- **THEN** 家族名 SHALL 使用蓝色(#3498db)显示

#### Scenario: 绝境家族着色
- **WHEN** tooltip显示"家族: desperation"或"绝境"
- **THEN** 家族名 SHALL 使用红色(#e74c3c)显示

### Requirement: 标签高亮格式
系统 SHALL 将标签(tags)以灰色(#AAAAAA)粗体方式高亮显示，与正文视觉区分但不抢焦点。

#### Scenario: 标签着色显示
- **WHEN** tooltip显示标签列表（如"标签: on_spawn, slime_count, common"）
- **THEN** 每个标签名 SHALL 被 `[b][color=#AAAAAA]` 包裹显示为灰色粗体

#### Scenario: 标签与家族颜色不混用
- **WHEN** 标签同时是家族名（如"swarm"出现在tags数组中）
- **THEN** 该标签 SHALL 使用标签灰色颜色(#AAAAAA)，而非家族专属颜色；家族名仅在"家族:"行中使用家族颜色

### Requirement: 颜色常量集中管理
系统 SHALL 在TooltipFormatter中集中定义所有颜色常量，而非散落在各脚本文件中，确保颜色一致性。

#### Scenario: 修改家族颜色只需一处改动
- **WHEN** 需要将"蜂群"家族颜色从橙色改为其他颜色
- **THEN** 只需修改TooltipFormatter中的FAMILY_COLORS字典一处，所有tooltip中的蜂群家族名 SHALL 自动更新为新颜色