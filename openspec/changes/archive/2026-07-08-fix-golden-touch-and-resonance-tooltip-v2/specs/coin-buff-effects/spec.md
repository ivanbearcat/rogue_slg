## MODIFIED Requirements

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

## ADDED Requirements

### Requirement: Buff基类process_stage_clear虚方法
`Buff`基类SHALL定义`process_stage_clear()`虚方法，默认实现为`pass`（空）。该方法SHALL被game_manager在关卡结算时通过委托调用方式调用，SHALL NOT被BuffSystem管线在任意时序中调用。

#### Scenario: 基类默认实现
- **WHEN** 一个未覆写process_stage_clear()的buff实例的该方法被调用
- **THEN** SHALL不执行任何逻辑（等同于pass）

#### Scenario: golden_touch覆写
- **WHEN** golden_touch_buff.gd的process_stage_clear()被调用
- **THEN** SHALL执行/10金币结算逻辑
