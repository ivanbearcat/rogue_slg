## Purpose

���ϵbuffЧ�����壬�����ؿ������Ҽӳɵ�
## Requirements
### Requirement: triple_round_toll buff effect
三合税buff(coin�?SHALL�?的倍数回合触发时给玩家+2金币，非3的倍数回合不触发。buff_id为triple_round_toll，脚本为triple_round_toll_buff.gd�?
#### Scenario: 3的倍数回合触发
- **WHEN** count_round�?�?�?�?的倍数且buff的process_buff被调�?- **THEN** Current.total_coins增加2

#### Scenario: �?的倍数回合不触�?- **WHEN** count_round不是3的倍数且buff的process_buff被调�?- **THEN** Current.total_coins不变

### Requirement: coin_mirror_score buff effect
金币镜像buff(coin�?SHALL在每回合结束时给玩家增加等于Current.total_coins数量的分数。buff_id为coin_mirror_score，脚本为coin_mirror_score_buff.gd�?
#### Scenario: 有金币时获得分数
- **WHEN** 回合结束时Current.total_coins�?0
- **THEN** Current.total_score增加10

#### Scenario: 无金币时不获得分�?- **WHEN** 回合结束时Current.total_coins�?
- **THEN** Current.total_score不变

#### Scenario: 时序变更
- **WHEN** buff注册到buff_system
- **THEN** 注册到pre_enemy_turn管线而非post_attack管线

### Requirement: mint_press buff effect
铸币增压buff(coin�?SHALL在单次攻击击杀史莱姆数量≥4时给玩家+2金币，不满足条件时不触发。原效果为每击杀1�?1金币�?
#### Scenario: 击杀�?只触�?- **WHEN** Current.slime_die_sum >= 4
- **THEN** Current.total_coins增加2

#### Scenario: 击杀<4只不触发
- **WHEN** Current.slime_die_sum < 4
- **THEN** Current.total_coins不变

### Requirement: golden_touch buff effect
黄金之手buff(coin族)SHALL在关卡结束时，每有10个金币给玩家+1金币。效果逻辑由`golden_touch_buff.gd`的`process_stage_clear()`方法自身拥有，`process_buff()` SHALL 保持为空（不执行任何逻辑），避免被 post_attack 管线误触发。`game_manager._on_stage_clear_button_pressed()`SHALL通过`BuffSystem`查找到golden_touch实例后委托调用其`process_stage_clear()`。计算公式：`golden_touch_add = int(Current.total_coins / 10)`。

#### Scenario: 金币是10的倍数
- **WHEN** 关卡结束时Current.total_coins为20
- **THEN** Current.total_coins增加2(20/10=2)

#### Scenario: 金币不是10的倍数(向下取整)
- **WHEN** 关卡结束时Current.total_coins为25
- **THEN** Current.total_coins增加2(25/10=2，向下取整)

#### Scenario: 金币<10不触发
- **WHEN** 关卡结束时Current.total_coins为8
- **THEN** Current.total_coins不变(8/10=0)

#### Scenario: 未注册时不触发
- **WHEN** 关卡结束时golden_touch未注册到BuffSystem
- **THEN** 不执行金币增加

#### Scenario: 效果逻辑由process_stage_clear拥有
- **WHEN** golden_touch的process_stage_clear()被调用
- **THEN** SHALL执行 int(total_coins / 10) 的金币增加、飘字效果与await阻塞
- **AND** process_buff() SHALL NOT执行任何逻辑（保持空pass）
- **AND** game_manager SHALL NOT包含/10的硬编码结算逻辑，仅委托调用process_stage_clear()

#### Scenario: post_attack管线调用不触发金币增加
- **WHEN** post_attack时序被触发（每回合攻击后），golden_touch已注册
- **THEN** golden_touch.process_buff() SHALL 被调用但不执行任何逻辑
- **AND** SHALL NOT增加金币

#### Scenario: 委托调用保持阻塞语义
- **WHEN** _on_stage_clear_button_pressed委托调用golden_touch.process_stage_clear()
- **THEN** SHALL await该调用完成后再继续关卡切换逻辑

### Requirement: coin_storm buff effect
金币风暴buff(coin�?SHALL每回合有30%概率给玩�?2金币�?
#### Scenario: 概率触发成功
- **WHEN** randf() < 0.3
- **THEN** Current.total_coins增加2

#### Scenario: 概率触发失败
- **WHEN** randf() >= 0.3
- **THEN** Current.total_coins不变

### Requirement: tax_collector buff configuration and effect
税吏buffSHALL�?1)售价改为3金币�?2)family改为""(无派系，保持原样)�?3)效果改为"下一次购买buff类商品价�?1"（一次性折扣）�?
#### Scenario: 购买buff时折扣生�?- **WHEN** 税吏已注册且玩家购买一个buff
- **THEN** 实际支付价格为max(0, buff_price - Current.buff_price_discount)

#### Scenario: 折扣一次性消�?- **WHEN** 税吏折扣已被使用一�?- **THEN** Current.buff_price_discount重置�?，后续购买恢复正常价�?
#### Scenario: 折扣不影响非buff商品
- **WHEN** 税吏已注册且玩家购买消耗品(血�?能量�?经验�?或刷新商�?- **THEN** 不应用折扣，正常价格支付

#### Scenario: 不计入coin�?- **WHEN** BuffSystem.get_family_count("coin")被调�?- **THEN** 税吏不被计入coin族数�?

### Requirement: gold_empire overlord buff effect
金元帝国领主buff(coin族)SHALL在coin系buff≥4时激活，每有5个金币给击杀得分+1%加成。计算公式：bonus = roundi(once_total_score × (total_coins / 5) × 0.01)。

#### Scenario: 有10金币时击杀加成
- **WHEN** coin系≥4且Current.total_coins为10
- **THEN** 击杀获得roundi(once_total_score × 2 × 0.01) = 2% × once_total_score的额外分数

#### Scenario: 有5金币时击杀加成
- **WHEN** coin系≥4且Current.total_coins为5
- **THEN** 击杀获得roundi(once_total_score × 1 × 0.01) = 1% × once_total_score的额外分数

#### Scenario: 金币<5时不加成
- **WHEN** coin系≥4且Current.total_coins为3
- **THEN** 不获得额外分数(3/5=0)

#### Scenario: coin系<4时不激活
- **WHEN** BuffSystem.get_family_count("coin") < 4
- **THEN** 不执行任何效果

#### Scenario: 金元帝国不计入coin族自身
- **WHEN** BuffSystem.get_family_count("coin")被调用
- **THEN** gold_empire(auto_activate=true)不计入coin族数量（领主buff不贡献族数，只消耗）

### Requirement: Buff基类process_stage_clear虚方法
`Buff`基类SHALL定义`process_stage_clear()`虚方法，默认实现为`pass`（空）。该方法SHALL被game_manager在关卡结算时通过委托调用方式调用，SHALL NOT被BuffSystem管线在任意时序中调用。

#### Scenario: 基类默认实现
- **WHEN** 一个未覆写process_stage_clear()的buff实例的该方法被调用
- **THEN** SHALL不执行任何逻辑（等同于pass）

#### Scenario: golden_touch覆写
- **WHEN** golden_touch_buff.gd的process_stage_clear()被调用
- **THEN** SHALL执行/10金币结算逻辑

