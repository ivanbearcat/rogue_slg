## ADDED Requirements

### Requirement: Buff family declaration
每个 Buff SHALL 在 buff.json 配置中声明 `family` 字段，取值为以下 5 大家族之一：`swarm`（潮涌系）、`coin`（铸币系）、`resonance`（共鸣系）、`combo`（连击系）、`desperation`（绝境系）。未声明的 Buff 默认 `family` 为空字符串。

#### Scenario: Buff with family field
- **WHEN** buff.json 中某个 Buff 条目包含 `"family": "swarm"`
- **THEN** 该 Buff 实例化后 `buff_meta["family"]` 为 `"swarm"`

#### Scenario: Buff without family field
- **WHEN** buff.json 中某个 Buff 条目不包含 `family` 字段
- **THEN** 该 Buff 实例化后 `buff_meta["family"]` 为 `""`

### Requirement: Buff tags declaration
每个 Buff SHALL 在 buff.json 配置中声明 `tags` 字段，值为字符串数组。标签维度包括：`trigger`（on_kill/on_turn_end/on_attack/on_spawn/on_buy）、`resource`（slime_count/coin/color/movement/hp）、`scaling`（linear/threshold/ramping/static/multiplicative）、`defense`（protect/aggression/economy）、`rarity`（common/rare/epic/legendary）。未声明的 Buff 默认 `tags` 为空数组。

#### Scenario: Buff with multiple tags
- **WHEN** buff.json 中某个 Buff 条目包含 `"tags": ["on_kill", "slime_count", "linear"]`
- **THEN** 该 Buff 实例化后 `buff_meta["tags"]` 为 `["on_kill", "slime_count", "linear"]`

#### Scenario: Buff without tags field
- **WHEN** buff.json 中某个 Buff 条目不包含 `tags` 字段
- **THEN** 该 Buff 实例化后 `buff_meta["tags"]` 为 `[]`

### Requirement: Family count query
buff_system.gd SHALL 提供 `get_family_count(family_name: String) -> int` 方法，返回当前已注册且 family 匹配的 Buff 数量。

#### Scenario: Count buffs in a family
- **WHEN** 当前有 3 个 `family: "swarm"` 的 Buff 已注册
- **THEN** `get_family_count("swarm")` 返回 `3`

#### Scenario: Count empty family
- **WHEN** 当前没有任何 `family: "coin"` 的 Buff 已注册
- **THEN** `get_family_count("coin")` 返回 `0`

### Requirement: Tag query
buff_system.gd SHALL 提供 `get_buffs_by_tag(tag: String) -> Array` 方法，返回当前已注册且 tags 中包含指定标签的所有 Buff 实例。

#### Scenario: Query buffs by tag
- **WHEN** 当前有 5 个 Buff 的 tags 包含 `"on_kill"`
- **THEN** `get_buffs_by_tag("on_kill")` 返回包含这 5 个 Buff 的数组

### Requirement: Five family definitions
系统 SHALL 定义以下 5 大家族及其归属 Buff：

| 家族 | family 值 | 核心机制 |
|------|-----------|----------|
| 潮涌系 | swarm | 场上史莱姆越多越强 |
| 铸币系 | coin | 金币是万能燃料 |
| 共鸣系 | resonance | 颜色与骰型联动 |
| 连击系 | combo | 连续攻击越打越猛 |
| 绝境系 | desperation | 越危险越强 |

#### Scenario: All existing buffs assigned to families
- **WHEN** 遍历 buff.json 中所有 42 个现有 Buff
- **THEN** 每个拥有明确家族归属的 Buff 的 `family` 字段非空

### Requirement: Five tag dimensions
系统 SHALL 定义 5 个标签维度，每个维度的标签值和分配 Buff 数量大致均衡（每个标签 7-9 个 Buff）。

#### Scenario: Tag distribution balance
- **WHEN** 统计所有 Buff（含新增）的 tags
- **THEN** 每个标签维度内，各标签的 Buff 数量差异不超过 3