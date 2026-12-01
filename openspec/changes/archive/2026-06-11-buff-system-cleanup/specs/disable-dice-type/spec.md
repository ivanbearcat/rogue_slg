## ADDED Requirements

### Requirement: 参数化禁用骰型debuff
disable_dice_type debuff SHALL 从buff_meta.data.disabled_types数组中读取禁用的骰型列表，将对应骰型的倍率设为0。骰型名称对应：duizi（对子）、shunzi（顺子）、tongse（同色）、tongdui（同对）、tongshun（同顺）。此脚本替代5个独立的disable_duizi~disable_tongshun脚本。

#### Scenario: 禁用1种骰型
- **WHEN** debuff的data.disabled_types = ["duizi"]
- **THEN** 对子的倍率 SHALL 变为0，其他骰型不变

#### Scenario: 禁用2种骰型
- **WHEN** debuff的data.disabled_types = ["tongse", "tongshun"]
- **THEN** 同色和同顺的倍率 SHALL 变为0，其他骰型不变

#### Scenario: 禁用所有骰型
- **WHEN** debuff的data.disabled_types = ["duizi", "shunzi", "tongse", "tongdui", "tongshun"]
- **THEN** 所有骰型的倍率 SHALL 变为0

#### Scenario: 与point_guard/type_guard交互
- **WHEN** 拥有point_guard或type_guard buff，对应点数/骰型被禁用
- **THEN** guard buff的免疫效果 SHALL 优先于禁用效果

### Requirement: 禁用骰型debuff.json数据结构
debuff.json中SHALL使用参数化条目替代5个独立条目。每个条目包含debuff_id、debuff_name、debuff_res指向disable_dice_type_buff.gd、data字段包含disabled_types数组。severity区分normal（1种骰型）和curse（2+种骰型）。

#### Scenario: debuff.json中存在参数化条目
- **WHEN** game_manager加载debuff.json
- **THEN** 存在debuff_res指向disable_dice_type_buff.gd的条目，data字段包含disabled_types数组

#### Scenario: normal severity禁用1种骰型
- **WHEN** severity为"normal"的禁用骰型debuff
- **THEN** disabled_types数组长度 SHALL 为1

#### Scenario: curse severity禁用2+种骰型
- **WHEN** severity为"curse"的禁用骰型debuff
- **THEN** disabled_types数组长度 SHALL >= 2
