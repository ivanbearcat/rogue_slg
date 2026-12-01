## MODIFIED Requirements

### Requirement: Overlord buff definition

系统 SHALL 定义族主 Buff，每个对应一个家族，稀有度 legendary（auto_activate=true，不贡献族数）。8个领主定义如下：

| buff_id | 名称 | family | 效果（以代码实现为单一真相源） |
|---------|------|--------|------|
| swarm_overlord | 潮涌霸主 | swarm | 潮涌系Buff≥4时激活，每有1个史莱姆存活，以这次得分为基础额外增加3%倍率的分数 |
| gold_empire | 金元帝国 | coin | 铸币系Buff≥4时激活，每有5个金币，击杀获得1%的得分加成 |
| resonance_overlord | 共鸣霸主 | resonance | 共鸣系Buff≥4时激活，正向贡献时永久+1%叠层，下次攻击额外获得once×叠层倍率的得分 |
| desperation_overlord | 绝境霸主 | desperation | 绝境系Buff≥4时激活，获得1次全局免死，每有1个debuff绝境系得分额外+8% |
| vitality_overlord | 生机霸主 | vitality | 生机系Buff≥4时激活，过关时hp+1；若满血则max_hp+1 |
| hunt_overlord | 猎杀霸主 | hunt | 猎杀系Buff≥4时激活，猎杀系累积得分额外+50% |
| swift_overlord | 疾风霸主 | swift | 疾风系Buff≥4时激活，能量上限+1，攻击时本回合每移动过1格+5%得分 |
| evolution_overlord | 进化霸主 | evolution | 进化系Buff≥4时激活，每回合随机1个点数基础分+1，随机1个骰型倍率+1% |

#### Scenario: Overlord buff registration
- **WHEN** swarm_overlord 从 buff.json 加载并注册到 buff_system
- **THEN** 其 `buff_meta["family"]` 为 `"swarm"`，`buff_meta["auto_activate"]` 为 `true`

#### Scenario: resonance_overlord 不再使用 ≥4 门槛与 ×1.5 乘法
- **WHEN** resonance_overlord 已注册，共鸣系 buff 数量 < 4
- **THEN** resonance_overlord SHALL 仍执行 `process_buff()`（若 ramp > 0 则加分），SHALL NOT 受 ≥4 门槛阻断
- **AND** SHALL NOT 对累积加成施加 ×1.5 乘法（resonance_overlord 豁免于通用 ×1.5 规则）

## ADDED Requirements

### Requirement: Overlord tooltip effect description accuracy
`TooltipFormatter.OVERLORD_EFFECTS` 字典中每个领主的效果描述 SHALL 与对应领主 buff 脚本的 `process_buff()` 实际行为完全一致。当领主效果代码变更时，`OVERLORD_EFFECTS` 字典 SHALL 同步更新。`buff.json` 中各领主的 `buff_tooltip` 字段 SHALL 与 `OVERLORD_EFFECTS` 描述保持一致。

#### Scenario: coin 领主描述与代码一致
- **WHEN** gold_empire_buff.gd 的 process_buff 使用 `* 0.01` 倍率
- **THEN** OVERLORD_EFFECTS["coin"] SHALL 描述为"每有5个金币，击杀获得1%的得分加成"
- **AND** buff.json 中 gold_empire 的 buff_tooltip SHALL 包含"1%"而非"10%"

#### Scenario: hunt 领主描述与代码一致
- **WHEN** hunt_overlord_buff.gd 的 process_buff 使用 `accumulated * 0.50`
- **THEN** OVERLORD_EFFECTS["hunt"] SHALL 描述为"猎杀系累积得分额外+50%"

#### Scenario: swift 领主描述与代码一致
- **WHEN** swift_overlord_buff.gd 的 set_buff 增加 max_power 且 process_buff 使用 `moved * 0.05`
- **THEN** OVERLORD_EFFECTS["swift"] SHALL 描述为"能量上限+1，攻击时本回合每移动过1格+5%得分"

#### Scenario: evolution 领主描述与代码一致
- **WHEN** evolution_overlord_buff.gd 的 process_buff 随机基础分+1且随机倍率+1%
- **THEN** OVERLORD_EFFECTS["evolution"] SHALL 描述为"每回合随机1个点数基础分+1，随机1个骰型倍率+1%"
