## ADDED Requirements

### Requirement: 参数化禁用点数debuff
disable_points debuff SHALL 从buff_meta.data.disabled_points数组中读取禁用的点数列表，将对应点数的基础分设为0。此脚本替代6个独立的disable_one~disable_six脚本。

#### Scenario: 禁用1种点数
- **WHEN** debuff的data.disabled_points = [3]
- **THEN** 3点的基础分 SHALL 变为0，其他点数不变

#### Scenario: 禁用2种点数
- **WHEN** debuff的data.disabled_points = [1, 6]
- **THEN** 1点和6点的基础分 SHALL 变为0，其他点数不变

#### Scenario: 禁用所有点数
- **WHEN** debuff的data.disabled_points = [1, 2, 3, 4, 5, 6]
- **THEN** 所有点数的基础分 SHALL 变为0

#### Scenario: 与score_shield交互
- **WHEN** 拥有score_shield标签的buff已激活，disable_points生效
- **THEN** score_shield的减半效果 SHALL 应用在disable_points之后的分数上

### Requirement: 禁用点数debuff.json数据结构
debuff.json中SHALL使用参数化条目替代6个独立条目。每个条目包含debuff_id、debuff_name、debuff_res指向disable_points_buff.gd、data字段包含disabled_points数组。severity区分normal（1-2种点数）和curse（3+种点数）。

#### Scenario: debuff.json中存在参数化条目
- **WHEN** game_manager加载debuff.json
- **THEN** 存在debuff_res指向disable_points_buff.gd的条目，data字段包含disabled_points数组

#### Scenario: normal severity禁用1-2种点数
- **WHEN** severity为"normal"的禁用点数debuff
- **THEN** disabled_points数组长度 SHALL 为1或2

#### Scenario: curse severity禁用3+种点数
- **WHEN** severity为"curse"的禁用点数debuff
- **THEN** disabled_points数组长度 SHALL >= 3
