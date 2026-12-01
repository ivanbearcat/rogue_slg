## MODIFIED Requirements

### Requirement: 战意高昂(battle_fury)

战意高昂buff SHALL 在获得血瓶时，将溢出分数保留到新的阈值条中（accumulated -= effective_threshold），而非清零。这替代了原来的"残余分数每10分额外回1HP"效果。

#### Scenario: 有battle_fury时溢出保留到新阈值条
- **WHEN** 阈值35，累计值52，拥有battle_fury
- **THEN** 获得1血瓶，阈值变为50，累计值 = 52 - 35 = 17（溢出保留）

#### Scenario: 无battle_fury时溢出丢弃
- **WHEN** 阈值35，累计值52，无battle_fury
- **THEN** 获得1血瓶，阈值变为50，累计值 = 0（溢出丢弃）

#### Scenario: 连续获得血瓶时溢出逐步保留
- **WHEN** 阈值35，累计值100，拥有battle_fury
- **THEN** 第一次：获得血瓶，累计值=100-35=65，阈值变50；第二次（65≥50）：获得血瓶，累计值=65-50=15，阈值变65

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

### Requirement: 嗜血本能(blood_thirst)

嗜血本能buff SHALL 使得血瓶获取阈值永久降低5。多个嗜血本能可叠加。逻辑与旧机制相同，仅语义从"回血阈值"变为"血瓶获取阈值"。

#### Scenario: 阈值降低
- **WHEN** 当前阈值为50，拥有1个嗜血本能
- **THEN** 有效阈值 = 50 - 5 = 45

#### Scenario: 叠加效果
- **WHEN** 当前阈值为50，拥有2个嗜血本能
- **THEN** 有效阈值 = 50 - 10 = 40

#### Scenario: 阈值最低为1
- **WHEN** 当前阈值为6，拥有2个嗜血本能
- **THEN** 有效阈值 = max(1, 6 - 10) = 1

### Requirement: 逆境翻盘(comeback_king)

逆境翻盘buff SHALL 在每回合阈值计算时，根据场上超过防御值的史莱姆数量，每只使阈值-3。逻辑与旧机制相同，仅语义从"回血阈值"变为"血瓶获取阈值"。

#### Scenario: 史莱姆多降低阈值
- **WHEN** 场上6只史莱姆(def=2)，超过防御值4只，基础阈值50
- **THEN** 有效阈值 = 50 - 4×3 = 38

#### Scenario: 史莱姆少不降低
- **WHEN** 场上2只史莱姆(def=2)，超过防御值0只
- **THEN** 阈值不变

### Requirement: 生机霸主(vitality_overlord)

生机霸主 SHALL 在vitality系已激活buff≥4个时生效，使得血瓶使用时恢复2HP（ceil(1×1.5)=2）。增幅范围包括：血瓶使用、以战养战过关回血、生命史莱姆击杀回血。不包括减伤类效果（铁胃、死线行者）和血瓶获取机制本身。

#### Scenario: 霸主增幅血瓶使用
- **WHEN** vitality系≥4个buff已激活，使用1个血瓶
- **THEN** 恢复HP = ceil(1×1.5) = 2HP

#### Scenario: 霸主增幅以战养战
- **WHEN** vitality系≥4个buff已激活，过关剩余3只史莱姆
- **THEN** 回血 = ceil(3×1.5) = 5HP

#### Scenario: 霸主不增幅血瓶获取
- **WHEN** vitality系≥4个buff已激活，达到阈值获得血瓶
- **THEN** 获得血瓶数量仍为1，不增幅