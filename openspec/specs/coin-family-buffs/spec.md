## MODIFIED Requirements

### Requirement: free_refresh_one_times family change
免费刷新商店一次buff SHALL为无族系。family字段为""。tags中SHALL不包含"coin"。buff_id、效果、价格不变。

#### Scenario: 不计入coin族
- **WHEN** BuffSystem.get_family_count("coin")被调用
- **THEN** free_refresh_one_times不被计入coin族数量

#### Scenario: 无族系buff
- **WHEN** free_refresh_one_times从buff.json加载
- **THEN** family字段为""
- **AND** tags不包含"coin"

#### Scenario: 不被coin tag查询命中
- **WHEN** BuffSystem.get_buffs_by_tag("coin")被调用
- **THEN** 结果中不包含free_refresh_one_times

### Requirement: tax_collector family change
税吏buff SHALL为无族系。family字段为""。tags中SHALL不包含"coin"。buff_id、效果、价格不变。

#### Scenario: 不计入coin族
- **WHEN** BuffSystem.get_family_count("coin")被调用
- **THEN** tax_collector不被计入coin族数量

#### Scenario: 无族系buff
- **WHEN** tax_collector从buff.json加载
- **THEN** family字段为""
- **AND** tags不包含"coin"

#### Scenario: 不被coin tag查询命中
- **WHEN** BuffSystem.get_buffs_by_tag("coin")被调用
- **THEN** 结果中不包含tax_collector

### Requirement: turn_coin_increase renamed to triple_round_toll
turn_coin_increase buff SHALL重命名为triple_round_toll（三合税）。buff_id从"turn_coin_increase"改为"triple_round_toll"，buff_name从"回合结束金币增加"改为"三合税"。效果、价格、族系、tags不变。脚本文件从turn_coin_increase_buff.gd重命名为triple_round_toll_buff.gd。

#### Scenario: buff.json配置更新
- **WHEN** 加载buff.json
- **THEN** triple_round_toll条目的buff_id为"triple_round_toll"，buff_name为"三合税"

#### Scenario: 脚本文件名更新
- **WHEN** 加载buff脚本
- **THEN** 文件路径为res://scripts/buff/triple_round_toll_buff.gd

#### Scenario: 原脚本文件不存在
- **WHEN** 检查res://scripts/buff/turn_coin_increase_buff.gd
- **THEN** 该文件不存在

### Requirement: coin_attack_score_increase renamed to coin_mirror_score
coin_attack_score_increase buff SHALL重命名为coin_mirror_score（金币镜像）。buff_id从"coin_attack_score_increase"改为"coin_mirror_score"，buff_name从"金币数量击杀增加分数"改为"金币镜像"。效果、价格、族系、tags不变。脚本文件从coin_attack_score_increase_buff.gd重命名为coin_mirror_score_buff.gd。

#### Scenario: buff.json配置更新
- **WHEN** 加载buff.json
- **THEN** coin_mirror_score条目的buff_id为"coin_mirror_score"，buff_name为"金币镜像"

#### Scenario: 脚本文件名更新
- **WHEN** 加载buff脚本
- **THEN** 文件路径为res://scripts/buff/coin_mirror_score_buff.gd

#### Scenario: 原脚本文件不存在
- **WHEN** 检查res://scripts/buff/coin_attack_score_increase_buff.gd
- **THEN** 该文件不存在

### Requirement: gold_empire overlord activation unchanged
金元帝国霸主buff(coin族)SHALL在coin系buff≥4时激活。由于移出free_refresh_one_times和tax_collector后coin系仍有7个buff（含stand_guard），激活条件不受影响。

#### Scenario: 移出后coin系仍≥4
- **WHEN** BuffSystem.get_family_count("coin")被调用
- **THEN** 返回值≥4（包含triple_round_toll、coin_mirror_score、mint_press、golden_touch、coin_storm、stand_guard）
