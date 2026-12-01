## ADDED Requirements

### Requirement: Rainbow Surge渐进式颜色奖励
rainbow_surge_buff SHALL改为渐进式颜色奖励机制：攻击后，统计击杀范围内存在的颜色种类数，每有1种颜色，以这次得分为基础，额外增加10%倍率的分数。1色=+10%，2色=+20%，3色=+30%，4色=+40%。不再要求4色全齐才触发。

#### Scenario: 1色触发
- **WHEN** 击杀范围内仅有1种颜色史莱姆
- **THEN** 以once_total_score为基础，额外增加10%倍率的分数

#### Scenario: 2色触发
- **WHEN** 击杀范围内有2种颜色史莱姆
- **THEN** 以once_total_score为基础，额外增加20%倍率的分数

#### Scenario: 3色触发
- **WHEN** 击杀范围内有3种颜色史莱姆
- **THEN** 以once_total_score为基础，额外增加30%倍率的分数

#### Scenario: 4色全齐
- **WHEN** 击杀范围内4种颜色史莱姆均存在
- **THEN** 以once_total_score为基础，额外增加40%倍率的分数

#### Scenario: 无色不触发
- **WHEN** 击杀范围内无史莱姆（无法统计颜色）
- **THEN** 不触发任何加分效果
