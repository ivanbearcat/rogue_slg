## ADDED Requirements

### Requirement: score_shield functional tag
The `score_shield` buff SHALL include `"score_shield"` in its `tags` array. This tag SHALL be used as the primary detection mechanism for score shield presence, replacing tooltip text search.

#### Scenario: score_shield buff has functional tag
- **WHEN** `score_shield` is loaded from `buff.json`
- **THEN** its `tags` array SHALL contain `"score_shield"` alongside existing tags

#### Scenario: Tag-based detection replaces tooltip search
- **WHEN** a debuff needs to check whether score shield is active
- **THEN** it SHALL call `BuffSystem.get_buffs_by_tag("score_shield")` and check `size() > 0`
- **AND** it SHALL NOT iterate `buff_container` children or search tooltip text strings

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

## REMOVED Requirements

### Requirement: slime_base_score_increase buff tag detection
**Reason**: slime_base_score_increase已与slime_percent_score_increase合并为slime_kill_empower。
**Migration**: 使用slime_kill_empower替代，同为swarm家族的击杀驱动倍率。

### Requirement: slime_percent_score_increase buff tag detection
**Reason**: slime_percent_score_increase已与slime_base_score_increase合并为slime_kill_empower。
**Migration**: 使用slime_kill_empower替代，同为swarm家族的击杀驱动倍率。

### Requirement: dice_master buff tag detection
**Reason**: dice_master已与dice_harmony合并为dice_mastery（阶梯式≥2种+30%/≥3种+60%）。
**Migration**: 使用dice_mastery替代，同为resonance家族的骰型数量驱动。

### Requirement: dice_harmony buff tag detection
**Reason**: dice_harmony已与dice_master合并为dice_mastery（阶梯式≥2种+30%/≥3种+60%）。
**Migration**: 使用dice_mastery替代，同为resonance家族的骰型数量驱动。

### Requirement: sturdy buff tag detection
**Reason**: sturdy（防御不低于1）几乎无实际触发场景，从游戏中移除。
**Migration**: 使用iron_wall（防御+1）或life_barrier（HP≤2时防御+2）作为替代防御选项。

### Requirement: kill_combo buff tag detection
**Reason**: kill_combo buff已删除，相关标签查询不再需要。
**Migration**: 使用新的combo_surge标签。

### Requirement: slime_attack_score_increase buff tag detection
**Reason**: slime_attack_score_increase buff已删除，被slime_resonance完全覆盖。
**Migration**: 使用slime_resonance替代，同为swarm家族的史莱姆数量驱动攻击。