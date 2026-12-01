## ADDED Requirements

### Requirement: hunt_pursuit buff registration
hunt_pursuit（猎杀追击）SHALL 在 config/buff.json 中注册，buff_id 为 "hunt_pursuit"，buff_name 为 "猎杀追击"，family 为 "hunt"，buff_type 为 "post_attack_buff"，buff_price 为 7，tags 为 ["on_attack", "slime_count", "threshold", "aggression", "rare"]。

#### Scenario: buff.json 包含 hunt_pursuit 条目
- **WHEN** 读取 config/buff.json
- **THEN** 存在 buff_id 为 "hunt_pursuit" 的条目，family 为 "hunt"，buff_price 为 7

### Requirement: hunt_pursuit 击杀阈值得分加成
hunt_pursuit buff 在 post_attack 时触发，当 Current.slime_die_sum >= 3 时，以 Current.once_total_score 为基础，额外增加 25% 倍率的分数。

#### Scenario: 击杀3只史莱姆触发加成
- **WHEN** 玩家攻击后 slime_die_sum 为 3，once_total_score 为 100
- **THEN** total_score 额外增加 25

#### Scenario: 击杀2只不触发
- **WHEN** 玩家攻击后 slime_die_sum 为 2
- **THEN** hunt_pursuit 不触发任何效果

#### Scenario: 击杀5只触发加成
- **WHEN** 玩家攻击后 slime_die_sum 为 5，once_total_score 为 100
- **THEN** total_score 额外增加 25（阈值触发，非按只叠加）

### Requirement: hunt_pursuit buff 脚本
hunt_pursuit 对应脚本 SHALL 为 res://scripts/buff/hunt_pursuit_buff.gd，继承 Buff 基类，实现 set_buff（创建图标）、process_buff（击杀阈值检查+分数加成）、clear_buff 三个方法。

#### Scenario: 脚本存在且可加载
- **WHEN** 加载 res://scripts/buff/hunt_pursuit_buff.gd
- **THEN** 脚本可正常加载且继承 Buff 类
