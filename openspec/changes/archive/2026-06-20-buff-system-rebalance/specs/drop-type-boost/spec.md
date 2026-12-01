## ADDED Requirements

### Requirement: drop_type_boost buff registration
系统 SHALL 在buff.json中注册ID为`drop_type_boost`、名称为"掉落进化"的进化系buff，时序为post_attack，family为"evolution"。

#### Scenario: buff.json中存在drop_type_boost条目
- **WHEN** 读取buff.json配置
- **THEN** 存在buff_id为"drop_type_boost"的条目，family为"evolution"，buff_type为"post_attack_buff"

### Requirement: drop_type_boost效果触发
drop_type_boost的process_buff() SHALL 检查本回合掉落骰子数量，每掉落1个骰子，随机1个骰型倍率+6%。

#### Scenario: 掉落1个骰子时触发
- **WHEN** process_buff执行且Current.dropped_dice_count为1
- **THEN** 随机1个骰型(duizi/shunzi/tongse/tongdui/tongshun)的percent值+6，并调用game_manager._update_multiplier_dict同步

#### Scenario: 掉落3个骰子时触发3次
- **WHEN** process_buff执行且Current.dropped_dice_count为3
- **THEN** 随机3个骰型的percent值各+6（可能重复选同一骰型），每次调用game_manager._update_multiplier_dict同步

#### Scenario: 未掉落骰子时不触发
- **WHEN** process_buff执行且Current.dropped_dice_count为0
- **THEN** 不修改任何骰型倍率
