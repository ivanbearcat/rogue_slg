## MODIFIED Requirements

### Requirement: Overlord buff definition
系统 SHALL 定义 5 个族主 Buff，每个对应一个家族，稀有度为 legendary（价格≥9）：

| buff_id | 名称 | family | requires | 效果 |
|---------|------|--------|----------|------|
| swarm_overlord | 潮涌霸主 | swarm | 无 | 潮涌系Buff≥4时激活，每有1个史莱姆存活，以这次得分为基础，额外增加3%倍率的分数 |
| gold_empire | 金元帝国 | coin | 无 | 铸币系Buff≥4时激活 |
| resonance_overlord | 共鸣霸主 | resonance | 无 | 共鸣系Buff≥4时激活 |
| combo_overlord | 连击霸主 | combo | 无 | 连击系Buff≥4时激活 |
| desperation_overlord | 绝境霸主 | desperation | 无 | 绝境系Buff≥4时激活 |

#### Scenario: Overlord buff registration
- **WHEN** swarm_overlord 从 buff.json 加载并注册到 buff_system
- **THEN** 其 `buff_meta["family"]` 为 `"swarm"`，`buff_meta["tags"]` 包含 `"multiplicative"`

### Requirement: Swarm overlord effect changed to once_total_score based
The `swarm_overlord` buff SHALL calculate its bonus as `roundi(Current.once_total_score × slime_count × 0.03)` where `slime_count` is the number of valid slimes in `Current.all_enemy_array`. The bonus SHALL be added to `Current.total_score` and a gold float number effect SHALL be displayed. This replaces the previous `accumulated × slime_count × 0.05` formula.

#### Scenario: Swarm overlord with 5 slimes and once_total_score 1000
- **WHEN** `process_buff()` is called, swarm family count ≥ 4, `Current.all_enemy_array` has 5 valid slimes, and `Current.once_total_score` is 1000
- **THEN** the buff SHALL add `roundi(1000 × 5 × 0.03) = 150` to `Current.total_score`
- **AND** a gold float number effect SHALL display "150"

#### Scenario: Swarm overlord with 0 slimes
- **WHEN** `process_buff()` is called and `Current.all_enemy_array` has 0 valid slimes
- **THEN** the buff SHALL NOT modify `Current.total_score`

#### Scenario: Swarm overlord not activated
- **WHEN** swarm_overlord 已注册，但潮涌系已激活 Buff 数量为 3
- **THEN** swarm_overlord 不执行 process_buff()

### Requirement: Swarm family display name is 潮涌
The `swarm` family SHALL display as "潮涌" and "潮涌系" in all user-facing text, including tooltip formatter FAMILY_NAMES, OVERLORD_EFFECTS, buff.json tooltips, and test comments. The string "蜂群" SHALL NOT appear in any user-facing text for the swarm family.

#### Scenario: Tooltip shows 潮涌系
- **WHEN** a swarm-family buff tooltip is rendered
- **THEN** the family line SHALL display "潮涌系" (not "蜂群系")

#### Scenario: Overlord effect description uses 潮涌
- **WHEN** the swarm overlord effect is displayed in tooltip
- **THEN** the description SHALL contain "潮涌系" (not "蜂群系")
