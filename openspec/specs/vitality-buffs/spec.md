## MODIFIED Requirements

### Requirement: 嗜血战意(blood_fury)效果
嗜血战意buff SHALL 同时提供两个效果：(1)血瓶获取阈值永久降低5，(2)获得血瓶时溢出分数保留到新阈值条而非清零。多个blood_fury的阈值降低效果可叠加。此buff合并了原blood_thirst（阈值降低）和battle_fury（溢出保留）的功能，消除硬依赖链。

#### Scenario: 阈值降低
- **WHEN** 当前阈值为50，拥有1个blood_fury
- **THEN** 有效阈值 = 50 - 5 = 45

#### Scenario: 叠加阈值降低
- **WHEN** 当前阈值为50，拥有2个blood_fury
- **THEN** 有效阈值 = 50 - 10 = 40

#### Scenario: 溢出保留
- **WHEN** 阈值35，累计值52，拥有blood_fury
- **THEN** 获得1血瓶，阈值变为50，累计值 = 52 - 35 = 17（溢出保留）

#### Scenario: 无blood_fury时溢出丢弃
- **WHEN** 阈值35，累计值52，无blood_fury
- **THEN** 获得1血瓶，阈值变为50，累计值 = 0（溢出丢弃）

#### Scenario: 连续获得血瓶时溢出逐步保留
- **WHEN** 阈值35，累计值100，拥有blood_fury
- **THEN** 第一次：获得血瓶，累计值=100-35=65，阈值变50；第二次（65≥50）：获得血瓶，累计值=65-50=15，阈值变65

#### Scenario: 阈值最低为1
- **WHEN** 当前阈值为6，拥有2个blood_fury
- **THEN** 有效阈值 = max(1, 6 - 10) = 1

### Requirement: 战场补给(war_supply)

战场补给buff SHALL 在每次购买商店buff后，增加1个血瓶（potion_count+1，不超过potion_max），而非原来的回1HP。

#### Scenario: 购买后获得血瓶
- **WHEN** 玩家花费金币购买商店中任意buff，拥有war_supply
- **THEN** potion_count += 1（不超过potion_max）

#### Scenario: 刷新商店不触发
- **WHEN** 玩家花费金币刷新商店
- **THEN** 不触发血瓶获得

#### Scenario: 血瓶已满时不获得
- **WHEN** 购买商店buff时potion_count >= potion_max
- **THEN** 不获得血瓶（超出上限）

### Requirement: 逆境翻盘(comeback_king)

逆境翻盘buff SHALL 在每回合阈值计算时，根据场上超过防御值的史莱姆数量，每只使阈值-3。逻辑与旧机制相同，仅语义从"回血阈值"变为"血瓶获取阈值"。

#### Scenario: 史莱姆多降低阈值
- **WHEN** 场上6只史莱姆(def=2)，超过防御值4只，基础阈值50
- **THEN** 有效阈值 = 50 - 4×3 = 38

#### Scenario: 史莱姆少不降低
- **WHEN** 场上2只史莱姆(def=2)，超过防御值0只
- **THEN** 阈值不变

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
