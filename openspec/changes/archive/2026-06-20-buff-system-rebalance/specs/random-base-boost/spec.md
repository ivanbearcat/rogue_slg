## ADDED Requirements

### Requirement: random_base_boost buff registration
系统 SHALL 在buff.json中注册ID为`random_base_boost`、名称为"随机强化"的进化系buff，时序为pre_hero_turn，family为"evolution"。

#### Scenario: buff.json中存在random_base_boost条目
- **WHEN** 读取buff.json配置
- **THEN** 存在buff_id为"random_base_boost"的条目，family为"evolution"，buff_type为"pre_hero_turn_buff"

### Requirement: random_base_boost效果触发
random_base_boost的process_buff() SHALL 以30%概率触发，触发时随机1个点数(1-6)的基础分+2。

#### Scenario: 30%概率触发成功
- **WHEN** process_buff执行且随机数<0.3
- **THEN** 随机1个点数(one_score~six_score)的值+2，并显示buff_pop_effect

#### Scenario: 70%概率未触发
- **WHEN** process_buff执行且随机数>=0.3
- **THEN** 不修改任何点数基础分
