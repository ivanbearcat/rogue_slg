## ADDED Requirements

### Requirement: drop_slot_consumed_this_turn标记


Current SHALL 维护一个`drop_slot_consumed_this_turn: bool`变量，标记本回合掉落格子骰子是否参与了骰型计分。该变量在回合开始时重置为`false`。该变量 SHALL �?post_attack buff 管线执行**之前**被设置——即�?`EventBus.emit("do_post_attack_buff")` 调用之前完成计算，确�?`drop_hunter_buff` 等依赖该标志�?post_attack buff 能正确读取到本回合的值。标志的设置逻辑 SHALL �?`_process_dropped_dice()` 中提取出来，�?`skill_attack()` �?post_attack buff 之前调用�?


#### Scenario: 回合开始时重置


- **WHEN** 新回合开始（game_manager回合初始化流程）


- **THEN** `Current.drop_slot_consumed_this_turn` SHALL 为`false`





#### Scenario: 掉落格子骰子参与计分时设为true


- **WHEN** 攻击时掉落格子骰子被包含在scored_dice（参与骰型计分的骰子）中


- **THEN** `Current.drop_slot_consumed_this_turn` SHALL 被设为`true`


- **AND** 该设�?SHALL �?post_attack buff 管线执行之前完成





#### Scenario: 掉落格子骰子未参与计分时保持false


- **WHEN** 攻击时掉落格子骰子未被包含在scored_dice中（进入了dropped_dice�?- **THEN** `Current.drop_slot_consumed_this_turn` SHALL 保持为`false`


- **AND** 该判�?SHALL �?post_attack buff 管线执行之前完成





#### Scenario: 本回合无掉落格子骰子时保持false


- **WHEN** 攻击时`Current.drop_slot_dice`为`null`


- **THEN** `Current.drop_slot_consumed_this_turn` SHALL 保持为`false`





#### Scenario: 连击场景下标记正确保�?- **WHEN** 同一回合内进行多次攻击，第一次攻击消耗了掉落格子骰子


- **THEN** `Current.drop_slot_consumed_this_turn` SHALL 在第二次攻击前仍为`true`


- **AND** 标记仅在回合切换时重置，不在攻击之间重置





#### Scenario: drop_hunter buff 能正确读取标�?- **WHEN** 掉落格子骰子参与了计分，�?`drop_hunter_buff` �?post_attack 管线中执�?`process_buff()`


- **THEN** `Current.drop_slot_consumed_this_turn` SHALL �?`true`


- **AND** `drop_hunter_buff` SHALL 成功触发 +20% 加成
