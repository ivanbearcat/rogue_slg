## ADDED Requirements

### Requirement: 铁胃(iron_stomach)

铁胃buff SHALL 在每回合扣血时，将最终伤害结果-1（最少为0）。

#### Scenario: 正常扣血减免
- **WHEN** 场上5只史莱姆(def=2)，原始伤害=ceil((5-2)/3)=1
- **THEN** 实际伤害=max(0, 1-1)=0，不扣血

#### Scenario: 高伤害仍减免1
- **WHEN** 场上8只史莱姆(def=2)，原始伤害=ceil((8-2)/3)=2
- **THEN** 实际伤害=max(0, 2-1)=1

#### Scenario: 无伤害不触发
- **WHEN** 场上2只史莱姆(def=2)，原始伤害=0
- **THEN** 实际伤害=max(0, 0-1)=0，无效果

### Requirement: 嗜血本能(blood_thirst)

嗜血本能buff SHALL 使得分回血阈值永久降低5。多个嗜血本能可叠加。

#### Scenario: 阈值降低
- **WHEN** 当前回血阈值为30，拥有1个嗜血本能
- **THEN** 实际回血阈值为25

#### Scenario: 叠加效果
- **WHEN** 当前回血阈值为30，拥有2个嗜血本能
- **THEN** 实际回血阈值为20

### Requirement: 战意高昂(battle_fury)

战意高昂buff SHALL 在得分回血触发后，对超出阈值部分的得分每10分额外回1HP。依赖嗜血本能(blood_thirst)。

#### Scenario: 超出阈值额外回血
- **WHEN** 阈值25，本回合累计得分达到75，超出阈值50分
- **THEN** 达到阈值回1HP + 超出50分额外回5HP = 共回6HP

#### Scenario: 未超阈值无额外
- **WHEN** 阈值25，本回合累计得分刚好25
- **THEN** 只回1HP，无额外回血

#### Scenario: 依赖未满足
- **WHEN** 拥有战意高昂但未拥有嗜血本能
- **THEN** 战意高昂处于沉睡(dormant)状态，不生效

### Requirement: 逆境翻盘(comeback_king)

逆境翻盘buff SHALL 在每回合回血阈值计算时，根据场上超过防御值的史莱姆数量，每只使阈值-3。

#### Scenario: 史莱姆多降低阈值
- **WHEN** 场上6只史莱姆(def=2)，超过防御值4只，基础阈值30
- **THEN** 实际阈值=30-4×3=18

#### Scenario: 史莱姆少不降低
- **WHEN** 场上2只史莱姆(def=2)，超过防御值0只
- **THEN** 阈值不变，仍为30

#### Scenario: 不影响基础阈值记录
- **WHEN** 逆境翻盘将阈值从30降至18
- **THEN** 回血后阈值上涨仍基于基础阈值（基础30+15=45，而非18+15=33）

### Requirement: 以战养战(sustain)

以战养战buff SHALL 在过关时，根据场上剩余史莱姆数量，每只回1HP。

#### Scenario: 过关时残余史莱姆回血
- **WHEN** 过关时场上剩余3只史莱姆
- **THEN** 回3HP

#### Scenario: 无残余不回血
- **WHEN** 过关时场上无残余史莱姆
- **THEN** 不回血

### Requirement: 死线行者(deadline_walker)

死线行者buff SHALL 在HP≤2时，将扣血减半（向下取整）。依赖铁胃(iron_stomach)。

#### Scenario: 低血减半
- **WHEN** HP=2，扣血2点
- **THEN** 实际扣血=floor(2/2)=1

#### Scenario: 低血奇数减半
- **WHEN** HP=1，扣血3点
- **THEN** 实际扣血=floor(3/2)=1

#### Scenario: 高血不触发
- **WHEN** HP=4，扣血2点
- **THEN** 死线行不生效，扣血2点

#### Scenario: 与铁胃叠加
- **WHEN** HP=2，原始扣血3，铁胃减1后=2，死线行者减半=floor(2/2)=1
- **THEN** 实际扣血1点

#### Scenario: 依赖未满足
- **WHEN** 拥有死线行者但未拥有铁胃
- **THEN** 死线行者处于沉睡(dormant)状态，不生效

### Requirement: 战场补给(war_supply)

战场补给buff SHALL 在每次购买商店buff后，回1HP。

#### Scenario: 购买后回血
- **WHEN** 玩家花费金币购买商店中任意buff
- **THEN** 回1HP

#### Scenario: 刷新商店不触发
- **WHEN** 玩家花费金币刷新商店
- **THEN** 不触发回血

### Requirement: 生机霸主(vitality_overlord)

生机霸主 SHALL 在vitality系已激活buff≥4个时生效，使得所有vitality系的回血量×1.5（向上取整）。增幅范围包括：得分回血、战意高昂额外回血、以战养战过关回血、战场补给购买回血、生命史莱姆击杀回血。不包括减伤类效果（铁胃、死线行者）。

#### Scenario: 霸主增幅得分回血
- **WHEN** vitality系≥4个buff已激活，触发得分回血1HP
- **THEN** 实际回血=ceil(1×1.5)=2HP

#### Scenario: 霸主增幅以战养战
- **WHEN** vitality系≥4个buff已激活，过关剩余3只史莱姆
- **THEN** 回血=ceil(3×1.5)=5HP

#### Scenario: 霸主不增幅减伤
- **WHEN** vitality系≥4个buff已激活，铁胃减伤1点
- **THEN** 减伤仍为1点，不增幅

#### Scenario: 族内buff不足4个
- **WHEN** vitality系只有3个buff已激活
- **THEN** 霸主不生效
