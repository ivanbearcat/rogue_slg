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

### Requirement: gold_empire overlord activation unchanged
金元帝国霸主buff(coin族)SHALL在coin系buff≥4时激活。由于移出free_refresh_one_times和tax_collector后coin系仍有7个buff（含stand_guard），激活条件不受影响。

#### Scenario: 移出后coin系仍≥4
- **WHEN** BuffSystem.get_family_count("coin")被调用
- **THEN** 返回值≥4（包含triple_round_toll、coin_mirror_score、mint_press、golden_touch、coin_storm、stand_guard）
