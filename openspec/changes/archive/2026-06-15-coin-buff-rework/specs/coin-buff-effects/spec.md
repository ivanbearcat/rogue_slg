## MODIFIED Requirements

### Requirement: turn_coin_increase buff effect
回合结束金币增加buff(coin族)SHALL在3的倍数回合触发时给玩家+2金币，非3的倍数回合不触发。原效果为每回合+1金币。

#### Scenario: 3的倍数回合触发
- **WHEN** count_round为3、6、9等3的倍数且buff的process_buff被调用
- **THEN** Current.total_coins增加2

#### Scenario: 非3的倍数回合不触发
- **WHEN** count_round不是3的倍数且buff的process_buff被调用
- **THEN** Current.total_coins不变

### Requirement: coin_attack_score_increase buff effect
金币数量击杀增加分数buff(coin族)SHALL在每回合结束时给玩家增加等于Current.total_coins数量的分数。时序从post_attack改为pre_enemy_turn。

#### Scenario: 有金币时获得分数
- **WHEN** 回合结束时Current.total_coins为10
- **THEN** Current.total_score增加10

#### Scenario: 无金币时不获得分数
- **WHEN** 回合结束时Current.total_coins为0
- **THEN** Current.total_score不变

#### Scenario: 时序变更
- **WHEN** buff注册到buff_system
- **THEN** 注册到pre_enemy_turn管线而非post_attack管线

### Requirement: mint_press buff effect
铸币增压buff(coin族)SHALL在单次攻击击杀史莱姆数量≥4时给玩家+2金币，不满足条件时不触发。原效果为每击杀1只+1金币。

#### Scenario: 击杀≥4只触发
- **WHEN** Current.slime_die_sum >= 4
- **THEN** Current.total_coins增加2

#### Scenario: 击杀<4只不触发
- **WHEN** Current.slime_die_sum < 4
- **THEN** Current.total_coins不变

### Requirement: golden_touch buff effect
黄金之手buff(coin族)SHALL在关卡结束时，每有5个金币给玩家+1金币。采用被动标记模式，process_buff为空，效果在game_manager关卡结算流程中执行。

#### Scenario: 金币是5的倍数
- **WHEN** 关卡结束时Current.total_coins为10
- **THEN** Current.total_coins增加2(10/5=2)

#### Scenario: 金币不是5的倍数(向下取整)
- **WHEN** 关卡结束时Current.total_coins为12
- **THEN** Current.total_coins增加2(12/5=2，向下取整)

#### Scenario: 金币<5不触发
- **WHEN** 关卡结束时Current.total_coins为3
- **THEN** Current.total_coins不变(3/5=0)

#### Scenario: 未注册时不触发
- **WHEN** 关卡结束时golden_touch未注册到BuffSystem
- **THEN** 不执行金币增加

### Requirement: coin_storm buff effect
金币风暴buff(coin族)SHALL每回合有30%概率给玩家+2金币。

#### Scenario: 概率触发成功
- **WHEN** randf() < 0.3
- **THEN** Current.total_coins增加2

#### Scenario: 概率触发失败
- **WHEN** randf() >= 0.3
- **THEN** Current.total_coins不变

### Requirement: tax_collector buff configuration and effect
税吏buffSHALL：(1)售价改为3金币；(2)family改为""(无派系，保持原样)；(3)效果改为"下一次购买buff类商品价格-1"（一次性折扣）。

#### Scenario: 购买buff时折扣生效
- **WHEN** 税吏已注册且玩家购买一个buff
- **THEN** 实际支付价格为max(0, buff_price - Current.buff_price_discount)

#### Scenario: 折扣一次性消耗
- **WHEN** 税吏折扣已被使用一次
- **THEN** Current.buff_price_discount重置为0，后续购买恢复正常价格

#### Scenario: 折扣不影响非buff商品
- **WHEN** 税吏已注册且玩家购买消耗品(血瓶/能量瓶/经验瓶)或刷新商店
- **THEN** 不应用折扣，正常价格支付

#### Scenario: 不计入coin族
- **WHEN** BuffSystem.get_family_count("coin")被调用
- **THEN** 税吏不被计入coin族数量

### Requirement: gold_empire overlord buff effect
金元帝国领主buff(coin族)SHALL在coin系buff≥4时激活，每有5个金币给击杀得分+10%加成。计算公式：bonus = roundi(once_total_score × (total_coins / 5) × 0.10)。

#### Scenario: 有10金币时击杀加成
- **WHEN** coin系≥4且Current.total_coins为10
- **THEN** 击杀获得roundi(once_total_score × 2 × 0.10) = 20% × once_total_score的额外分数

#### Scenario: 有5金币时击杀加成
- **WHEN** coin系≥4且Current.total_coins为5
- **THEN** 击杀获得roundi(once_total_score × 1 × 0.10) = 10% × once_total_score的额外分数

#### Scenario: 金币<5时不加成
- **WHEN** coin系≥4且Current.total_coins为3
- **THEN** 不获得额外分数(3/5=0)

#### Scenario: coin系<4时不激活
- **WHEN** BuffSystem.get_family_count("coin") < 4
- **THEN** 不执行任何效果

#### Scenario: 金元帝国不计入coin族自身
- **WHEN** BuffSystem.get_family_count("coin")被调用
- **THEN** gold_empire(auto_activate=true)不计入coin族数量（领主buff不贡献族数，只消耗）
