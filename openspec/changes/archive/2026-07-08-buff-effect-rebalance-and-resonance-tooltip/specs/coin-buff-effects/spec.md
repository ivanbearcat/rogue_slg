## MODIFIED Requirements

### Requirement: golden_touch buff effect
黄金之手buff(coin族)SHALL在关卡结束时，每有10个金币给玩家+1金币。效果逻辑由`golden_touch_buff.gd`的`process_buff()`自身拥有（不再为空pass），`game_manager._on_stage_clear_button_pressed()`SHALL通过`BuffSystem`查找到golden_touch实例后委托调用其`process_buff()`，不再硬编码结算逻辑。计算公式：`golden_touch_add = int(Current.total_coins / 10)`。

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

#### Scenario: 效果逻辑由buff自身拥有
- **WHEN** golden_touch的process_buff()被调用
- **THEN** SHALL执行 int(total_coins / 10) 的金币增加、飘字效果与await阻塞
- **AND** game_manager SHALL NOT包含/3或/10的硬编码结算逻辑，仅委托调用

#### Scenario: 委托调用保持阻塞语义
- **WHEN** _on_stage_clear_button_pressed委托调用golden_touch.process_buff()
- **THEN** SHALL await该调用完成后再继续关卡切换逻辑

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
