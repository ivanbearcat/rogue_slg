## MODIFIED Requirements

### Requirement: Overlord buff definition
系统 SHALL 定义 6 个族主 Buff，每个对应一个家族，稀有度为 legendary（价格≥9）：

| buff_id | 名称 | family | requires | 效果 |
|---------|------|--------|----------|------|
| swarm_overlord | 潮涌霸主 | swarm | 无 | 潮涌系Buff≥4时激活 |
| gold_empire | 金元帝国 | coin | 无 | 铸币系Buff≥4时激活 |
| resonance_overlord | 共鸣霸主 | resonance | 无 | 共鸣系Buff≥4时激活 |
| combo_overlord | 连击霸主 | combo | 无 | 连击系Buff≥4时激活 |
| desperation_overlord | 绝境霸主 | desperation | 无 | 绝境系Buff≥4时激活 |
| vitality_overlord | 生机霸主 | vitality | 无 | 生机系Buff≥4时激活，过关时hp+1/满血时max_hp+1 |

#### Scenario: Overlord buff registration
- **WHEN** swarm_overlord 从 buff.json 加载并注册到 buff_system
- **THEN** 其 `buff_meta["family"]` 为 `"swarm"`，`buff_meta["tags"]` 包含 `"multiplicative"`

#### Scenario: Vitality overlord registration
- **WHEN** vitality_overlord 从 buff.json 加载并注册到 buff_system
- **THEN** 其 `buff_meta["family"]` 为 `"vitality"`，效果为过关时hp+1/满血时max_hp+1

### Requirement: Overlord activation condition
族主 Buff SHALL 仅在同族已激活 Buff 数量≥4 时激活。激活条件在每次 `do_*_buff()` 调用时检查。生机霸主的激活条件相同，但效果在过关时触发而非在do_*_buff()中。

#### Scenario: Overlord not activated
- **WHEN** swarm_overlord 已注册，但潮涌系已激活 Buff 数量为 3
- **THEN** swarm_overlord 不执行 process_buff()

#### Scenario: Overlord activated
- **WHEN** swarm_overlord 已注册，且潮涌系已激活 Buff 数量≥4
- **THEN** swarm_overlord 执行 process_buff()，施加 ×1.5 乘法奖励

#### Scenario: Vitality overlord activation
- **WHEN** vitality_overlord 已注册，且生机系已激活 Buff 数量≥4
- **THEN** 过关时触发hp+1/满血时max_hp+1效果

## REMOVED Requirements

### Requirement: 生机霸主回血×1.5增幅(Overlord multiplier effect)
**Reason**: 生机霸主效果完全替换为过关回血+满血成长，不再参与其他家族的×1.5增幅管线。
**Migration**: vitality_overlord不再执行process_buff()中的×1.5逻辑，改为在_check_stage_clear()中触发过关效果。
