## MODIFIED Requirements

### Requirement: 得分累计回血核心机制

系统 SHALL 在每回合攻击结算后，将本回合得分累加到阈值条累计值中。当累计值达到当前有效阈值时，玩家获得1个血瓶（potion_count+1，不超过potion_max），阈值上涨+15。默认情况下累计值清零（溢出分数丢弃），有blood_fury时溢出保留。有blood_fury且血瓶已满时，累计值封顶在effective_threshold。阈值和累计值全局保留，不再每关重置。

#### Scenario: 达到阈值获得血瓶
- **WHEN** 本回合得分使累计值≥当前有效阈值，且potion_count < potion_max
- **THEN** 获得血瓶（potion_count+1），阈值+15，无blood_fury时累计值清零，有blood_fury时累计值减去已消耗的阈值部分

#### Scenario: 未达到阈值不获得血瓶
- **WHEN** 本回合得分使累计值仍<当前有效阈值
- **THEN** 不获得血瓶，累计值保留继续累积

#### Scenario: 连续获得血瓶
- **WHEN** 单回合得分使累计值同时跨越2个阈值
- **THEN** 连续获得2个血瓶，阈值连续+15两次

#### Scenario: 血瓶满时储备触发(无blood_fury)
- **WHEN** potion_count >= potion_max 且累计值≥有效阈值，无blood_fury
- **THEN** 不消耗累计值，累计值保留在阈值以上

#### Scenario: 血瓶满时储备封顶(有blood_fury)
- **WHEN** potion_count >= potion_max 且累计值>有效阈值，有blood_fury
- **THEN** 累计值截断为effective_threshold（封顶）

#### Scenario: 阈值全局累计不再每关重置
- **WHEN** 过关结算完成进入新关卡
- **THEN** 阈值和累计值保留，不重置

### Requirement: 生机霸主对得分回血的增幅

此需求已移除。生机霸主不再提供回血×1.5增幅。霸主新效果为过关时hp+1/满血时max_hp+1，与得分回血无关。
