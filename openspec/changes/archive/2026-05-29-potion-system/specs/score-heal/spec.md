## MODIFIED Requirements

### Requirement: 得分累计回血核心机制

系统 SHALL 在每回合攻击结算后，将本回合得分累加到阈值条累计值中。当累计值达到当前有效阈值时，玩家获得1个血瓶（potion_count+1，不超过potion_max），阈值上涨+15。默认情况下累计值清零（溢出分数丢弃），有battle_fury时溢出保留。阈值和累计值全局保留，不再每关重置。

#### Scenario: 达到阈值获得血瓶
- **WHEN** 本回合得分使累计值≥当前有效阈值，且potion_count < potion_max
- **THEN** 获得血瓶（potion_count+1），阈值+15，无battle_fury时累计值清零，有battle_fury时累计值减去已消耗的阈值部分

#### Scenario: 未达到阈值不获得血瓶
- **WHEN** 本回合得分使累计值仍<当前有效阈值
- **THEN** 不获得血瓶，累计值保留继续累积

#### Scenario: 连续获得血瓶
- **WHEN** 单回合得分使累计值同时跨越2个阈值
- **THEN** 连续获得2个血瓶，阈值连续+15两次

#### Scenario: 血瓶满时储备触发
- **WHEN** potion_count >= potion_max 且累计值≥有效阈值
- **THEN** 不消耗累计值，累计值保留在阈值以上（等用掉血瓶后自然触发）

#### Scenario: 满血不触发自动回血
- **WHEN** 玩家HP已满，累计值达到阈值
- **THEN** 仍可获得血瓶（与旧机制不同，旧机制满血时while循环跳过但不消耗accumulated）

#### Scenario: 阈值全局累计不再每关重置
- **WHEN** 过关结算完成进入新关卡
- **THEN** 阈值和累计值保留，不重置

### Requirement: 关卡起步阈值递增

此需求被移除。阈值改为全局累计增长，不再有每关起步阈值公式。

### Requirement: 得分回血时序

得分回血（获得血瓶） SHALL 仍在扣血之前结算，保持先处理后承受的时序。

#### Scenario: 获得血瓶后扣血
- **WHEN** 回合结算：得分累计触发获得1血瓶，同时残余史莱姆扣2HP
- **THEN** 先获得血瓶再扣血，玩家可选择在扣血后使用血瓶

### Requirement: 得分回血进度显示

系统 SHALL 在回合结算区域显示当前阈值条累计值和有效阈值，以及血瓶数量/上限。

#### Scenario: 进度显示
- **WHEN** 累计值15，有效阈值35，血瓶1/3
- **THEN** 显示"回血: 15/35"和血瓶"1/3"

### Requirement: 生机霸主对得分回血的增幅

生机霸主 SHALL 使得血瓶使用时恢复2HP（ceil(1×1.5)=2），而非原来的回血量×1.5。增幅范围扩展到血瓶使用，不再限于自动回血。

#### Scenario: 霸主增幅血瓶使用
- **WHEN** 使用血瓶，且vitality系buff≥4个已激活（霸主已注册）
- **THEN** 恢复HP = ceil(1×1.5) = 2HP