## MODIFIED Requirements

### Requirement: Overlord buff definition
系统 SHALL 定义 6 个族主 Buff，每个对应一个家族，稀有度为 legendary：

| buff_id | 名称 | family | 效果描述 |
|---------|------|--------|----------|
| swarm_overlord | 潮涌霸主 | swarm | 每有1个存活史莱姆，蜂群系得分贡献额外+5% |
| gold_empire | 金元帝国 | coin | 每回合+2金币，且获得当前金币量20%的分数 |
| resonance_overlord | 共鸣霸主 | resonance | 每有1个共鸣系buff成功触发得分，共鸣倍率+5%（叠层，每关上限50%，每关重置） |
| combo_overlord | 连击霸主 | combo | 移动力+1，每消耗1点移动力连击倍率+3%（叠层，每关上限50%，每关重置） |
| desperation_overlord | 绝境霸主 | desperation | 获得1次全局免死，每有1个debuff绝境系得分贡献额外+8% |
| vitality_overlord | 生机霸主 | vitality | 每次回血时最大生命值+2 |

#### Scenario: Overlord buff registration
- **WHEN** swarm_overlord 从 buff.json 加载并注册到 buff_system
- **THEN** 其 `buff_meta["family"]` 为 `"swarm"`，`buff_meta["tags"]` 包含 `"legendary"`

### Requirement: Overlord activation condition
族主 Buff SHALL 仅在同族已激活 Buff 数量≥4 时激活效果。激活条件在每次领主buff的`process_buff()`中检查。

#### Scenario: Overlord not activated
- **WHEN** swarm_overlord 已注册，但潮涌系已激活 Buff 数量为 3
- **THEN** swarm_overlord process_buff()中跳过效果逻辑

#### Scenario: Overlord activated
- **WHEN** swarm_overlord 已注册，且潮涌系已激活 Buff 数量≥4
- **THEN** swarm_overlord process_buff()中执行数量压制效果

## REMOVED Requirements

### Requirement: Overlord multiplier effect
**Reason**: 统一×1.5乘法被移除，改为6个领主各自独特的被动效果。每个领主在process_buff()中实现自己的效果逻辑。
**Migration**: swarm→数量压制(+5%/史莱姆), coin→金元洪流(+2金+20%分数), resonance→共鸣叠加(+5%叠层), combo→连击惯性(+3%/移动), desperation→绝境求生(免死+8%/debuff), vitality→生机繁衍(HP+2/回血)

### Requirement: Overlord accumulation tracking for ×1.5
**Reason**: family_accumulation不再用于统一×1.5乘法，但保留用于swarm/coin/desperation领主计算bonus(查询本族accumulated值)和resonance叠层驱动。
**Migration**: _track_family_contribution()保留，_apply_overlord_multiplier()移除。各领主在process_buff()中直接查询family_accumulation或使用ramp变量计算bonus。

### Requirement: Overlord visual feedback for ×1.5
**Reason**: ×1.5飘字反馈不再适用。各领主效果触发时使用各自的飘字效果(swarm金色、coin金色等)。
**Migration**: 各领主process_buff()中在产生bonus时调用EffectManager.float_number_effect显示飘字。
