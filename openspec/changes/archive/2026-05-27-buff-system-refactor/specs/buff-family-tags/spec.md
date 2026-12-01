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
每个 Buff SHALL 在 buff.json 配置中声明 `tags` 字段，值为字符串数组。标签维度包括：`trigger`（on_kill/on_turn_end/on_attack/on_spawn/on_buy）、`resource`（slime_count/coin/color/movement/hp）、`scaling`（linear/threshold/ramping/static/multiplicative）、`defense`（protect/aggression/economy）、`rarity`（common/rare/epic/legendary）、`functional`（score_shield）。`functional` 标签用于系统间的交互检测，而非分类描述。未声明的 Buff 默认 `tags` 为空数组。

#### Scenario: Buff with functional tag
- **WHEN** buff.json 中 score_shield 条目的 tags 包含 `["score_shield", "on_turn_end", "hp", "static", "protect", "rare"]`
- **THEN** `get_buffs_by_tag("score_shield")` SHALL return the score_shield Buff instance

#### Scenario: Buff with multiple tags including functional
- **WHEN** buff.json 中某个 Buff 条目包含 `"tags": ["on_kill", "slime_count", "linear", "score_shield"]`
- **THEN** 该 Buff 同时出现在 `get_buffs_by_tag("on_kill")` 和 `get_buffs_by_tag("score_shield")` 的结果中