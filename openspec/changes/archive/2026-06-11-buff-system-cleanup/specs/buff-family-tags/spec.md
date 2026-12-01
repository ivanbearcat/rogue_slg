## MODIFIED Requirements

### Requirement: Buff tags declaration
每个 Buff SHALL 在 buff.json 配置中声明 `tags` 字段，值为字符串数组。标签维度包括：`trigger`（on_kill/on_turn_end/on_attack/on_spawn/on_buy）、`resource`（slime_count/coin/color/movement/hp）、`scaling`（linear/threshold/ramping/static/multiplicative）、`defense`（protect/aggression/economy）、`rarity`（common/rare/epic/legendary）、`functional`（score_shield）。`functional` 标签用于系统间的交互检测，而非分类描述。未声明的 Buff 默认 `tags` 为空数组。

删除的buff（slime_attack_score_increase、kill_combo、kill_multiplier）的tags SHALL 从buff.json中移除。新增的combo_surge和blood_fury SHALL 声明对应tags。

#### Scenario: 删除的buff tags不再存在
- **WHEN** 查询buff.json中slime_attack_score_increase/kill_combo/kill_multiplier
- **THEN** 这些条目SHALL不存在

#### Scenario: combo_surge的tags正确
- **WHEN** 加载combo_surge条目
- **THEN** tags SHALL 包含["on_turn_end", "combo", "ramping", "aggression", "rare"]

#### Scenario: blood_fury的tags正确
- **WHEN** 加载blood_fury条目
- **THEN** tags SHALL 包含["on_turn_end", "hp", "ramping", "aggression", "rare"]

## REMOVED Requirements

### Requirement: kill_combo buff tag detection
**Reason**: kill_combo buff已删除，相关标签查询不再需要。
**Migration**: 使用kill_multiplier的标签（如果仍需击杀驱动类标签查询），或使用新的combo_surge标签。

### Requirement: slime_attack_score_increase buff tag detection
**Reason**: slime_attack_score_increase buff已删除，相关标签查询不再需要。
**Migration**: 使用slime_resonance替代，同为swarm家族的史莱姆数量驱动攻击。
