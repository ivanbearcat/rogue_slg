## MODIFIED Requirements

### Requirement: 生机霸主(vitality_overlord)

生机霸主 SHALL 在vitality系已激活buff≥4个时生效，使得血瓶使用时恢复2HP（ceil(1×1.5)=2）。增幅范围包括：血瓶使用、以战养战过关回血。不包括减伤类效果（铁胃、死线行者）和血瓶获取机制本身。

#### Scenario: 霸主增幅血瓶使用
- **WHEN** vitality系≥4个buff已激活，使用1个血瓶
- **THEN** 恢复HP = ceil(1×1.5) = 2HP

#### Scenario: 霸主增幅以战养战
- **WHEN** vitality系≥4个buff已激活，过关剩余3只史莱姆
- **THEN** 回血 = ceil(3×1.5) = 5HP

#### Scenario: 霸主不增幅血瓶获取
- **WHEN** vitality系≥4个buff已激活，达到阈值获得血瓶
- **THEN** 获得血瓶数量仍为1，不增幅

## REMOVED Requirements

### Requirement: 生命史莱姆低血量触发
**Reason**: 生命史莱姆机制存在结构性设计缺陷——前期可故意掉血循环回满血，后期每关自动触发变成白送+3HP，与绝境系BUFF哲学冲突。血瓶系统已完整覆盖回血需求。
**Migration**: 低血量时使用血瓶（主动、可控、有策略性）替代生命史莱姆的被动回血。

### Requirement: 生命史莱姆击杀回血
**Reason**: 同上。生命史莱姆整体机制删除，击杀回血随之删除。
**Migration**: 无需替代，血瓶系统已提供回血手段。

### Requirement: 生命史莱姆不计入扣血数量
**Reason**: 同上。生命史莱姆整体机制删除，排除逻辑随之删除。
**Migration**: 所有史莱姆统一计入扣血数量，无需排除。
