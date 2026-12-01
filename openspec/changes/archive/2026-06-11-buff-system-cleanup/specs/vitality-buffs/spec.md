## REMOVED Requirements

### Requirement: 战意高昂(battle_fury)
**Reason**: battle_fury已与blood_thirst合并为blood_fury，消除硬依赖链。新buff blood_fury同时提供阈值降低+溢出保留功能。
**Migration**: 使用blood_fury替代，效果等同blood_thirst+battle_fury组合。

### Requirement: 嗜血本能(blood_thirst)
**Reason**: blood_thirst已与battle_fury合并为blood_fury。新buff blood_fury同时提供阈值降低+溢出保留功能。
**Migration**: 使用blood_fury替代，效果等同blood_thirst+battle_fury组合。

### Requirement: 死线行者(deadline_walker)
**Reason**: deadline_walker硬依赖iron_stomach，形成不可取的购买顺序锁定。删除后current.deadline_walker_active变量可清理。
**Migration**: 无替代。低HP减伤功能由iron_stomach单独提供。

## MODIFIED Requirements

### Requirement: 生机霸主(vitality_overlord)
生机霸主 SHALL 在vitality系已激活buff≥4个时生效，使得血瓶使用时恢复2HP（ceil(1×1.5)=2）。增幅范围包括：血瓶使用、以战养战过关回血。不包括减伤类效果（铁胃）和血瓶获取机制本身。删除deadline_walker后，减伤类效果仅剩铁胃，不影响霸主增幅逻辑。

#### Scenario: 霸主增幅血瓶使用
- **WHEN** vitality系≥4个buff已激活，使用1个血瓶
- **THEN** 恢复HP = ceil(1×1.5) = 2HP

#### Scenario: 霸主增幅以战养战
- **WHEN** vitality系≥4个buff已激活，过关剩余3只史莱姆
- **THEN** 回血 = ceil(3×1.5) = 5HP

#### Scenario: 霸主不增幅血瓶获取
- **WHEN** vitality系≥4个buff已激活，达到阈值获得血瓶
- **THEN** 获得血瓶数量仍为1，不增幅

#### Scenario: 霸主不增幅铁胃减伤
- **WHEN** vitality系≥4个buff已激活，铁胃减少1点扣血
- **THEN** 铁胃减伤仍为1，不被增幅
