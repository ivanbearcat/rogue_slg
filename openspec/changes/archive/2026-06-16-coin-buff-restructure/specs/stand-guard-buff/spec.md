## ADDED Requirements

### Requirement: stand_guard buff effect
站岗赏金buff(coin族)SHALL在每回合结束时检测玩家是否移动过，若未移动则给予+2金币。时序为pre_enemy_turn，价格5，tags为["on_turn_end", "movement", "threshold", "economy", "common"]。

#### Scenario: 本回合未移动触发金币奖励
- **WHEN** 英雄回合结束时Current.is_moved为false
- **THEN** Current.total_coins增加2

#### Scenario: 本回合已移动不触发
- **WHEN** 英雄回合结束时Current.is_moved为true
- **THEN** Current.total_coins不变

#### Scenario: buff注册到coin族系
- **WHEN** stand_guard从buff.json加载
- **THEN** family字段为"coin"

#### Scenario: buff注册到pre_enemy_turn时序
- **WHEN** stand_guard注册到buff_system
- **THEN** 注册到pre_enemy_turn管线

#### Scenario: 视觉反馈
- **WHEN** 站岗赏金触发金币+2时
- **THEN** 播放buff_pop_effect动画

#### Scenario: 多个回合持续触发
- **WHEN** 连续多个回合Current.is_moved为false
- **THEN** 每个回合都给予+2金币
