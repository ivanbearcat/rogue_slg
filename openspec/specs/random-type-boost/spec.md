## ADDED Requirements

### Requirement: random_type_boost buff registration
系统 SHALL 在buff.json中注册ID为`random_type_boost`、名称为"随机蜕变"的进化系buff，时序为pre_hero_turn，family为"evolution"。

#### Scenario: buff.json中存在random_type_boost条目
- **WHEN** 读取buff.json配置
- **THEN** 存在buff_id为"random_type_boost"的条目，family为"evolution"，buff_type为"pre_hero_turn_buff"

### Requirement: random_type_boost效果触发
random_type_boost的process_buff() SHALL 以30%概率触发，触发时随机1个骰型倍率+4%。

#### Scenario: 30%概率触发成功
- **WHEN** process_buff执行且随机数<0.3
- **THEN** 随机1个骰型(duizi/shunzi/tongse/tongdui/tongshun)的percent值+4，并调用game_manager._update_multiplier_dict同步，显示buff_pop_effect

#### Scenario: 70%概率未触发
- **WHEN** process_buff执行且随机数>=0.3
- **THEN** 不修改任何骰型倍率
