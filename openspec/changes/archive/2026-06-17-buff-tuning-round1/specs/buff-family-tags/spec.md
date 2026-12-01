## MODIFIED Requirements

### Requirement: Buff tags declaration
每个 Buff SHALL 在 buff.json 配置中声明 `tags` 字段，值为字符串数组。标签维度包括：`trigger`（on_kill/on_turn_end/on_attack/on_spawn/on_buy）、`resource`（slime_count/coin/color/movement/hp）、`scaling`（linear/threshold/ramping/static/multiplicative）、`defense`（protect/aggression/economy）、`rarity`（common/rare/epic/legendary）、`functional`（score_shield）。`functional` 标签用于系统间的交互检测，而非分类描述。`free_refresh_one_times`和`tax_collector`的tags中SHALL不包含`"coin"`标签，因为它们的family为空（无族系），不属于金币系。未声明的 Buff 默认 `tags` 为空数组。

#### Scenario: free_refresh_one_times tags不含coin
- **WHEN** free_refresh_one_times从buff.json加载
- **THEN** tags SHALL 为`["on_buy", "static", "economy", "common"]`
- **AND** tags SHALL不包含`"coin"`

#### Scenario: tax_collector tags不含coin
- **WHEN** tax_collector从buff.json加载
- **THEN** tags SHALL 为`["on_buy", "ramping", "economy", "common"]`
- **AND** tags SHALL不包含`"coin"`

#### Scenario: get_buffs_by_tag("coin")不包含这两个buff
- **WHEN** 调用BuffSystem.get_buffs_by_tag("coin")
- **THEN** 结果SHALL不包含free_refresh_one_times和tax_collector

#### Scenario: Buff with functional tag
- **WHEN** buff.json 中 score_shield 条目的 tags 包含 `["score_shield", "on_turn_end", "hp", "static", "protect", "rare"]`
- **THEN** `get_buffs_by_tag("score_shield")` SHALL return the score_shield Buff instance

#### Scenario: Buff with multiple tags including functional
- **WHEN** buff.json 中某个 Buff 条目包含 `"tags": ["on_kill", "slime_count", "linear", "score_shield"]`
- **THEN** 该 Buff 同时出现在 `get_buffs_by_tag("on_kill")` 和 `get_buffs_by_tag("score_shield")` 的结果中

#### Scenario: 删除的buff tags不再存在
- **WHEN** 查询buff.json中slime_attack_score_increase/slime_base_score_increase/slime_percent_score_increase/dice_master/dice_harmony/sturdy/kill_combo/kill_multiplier
- **THEN** 这些条目SHALL不存在

#### Scenario: 新增buff的tags正确
- **WHEN** 加载slime_kill_empower条目
- **THEN** tags SHALL 包含["on_kill", "slime_count", "linear", "aggression", "rare"]
- **WHEN** 加载dice_mastery条目
- **THEN** tags SHALL 包含["on_attack", "color", "threshold", "aggression", "rare"]

#### Scenario: blood_fury的tags正确
- **WHEN** 加载blood_fury条目
- **THEN** tags SHALL 包含["on_turn_end", "hp", "ramping", "aggression", "rare"]
