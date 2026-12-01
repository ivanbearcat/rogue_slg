## ADDED Requirements

### Requirement: Overlord buff definition
系统 SHALL 定义 5 个族主 Buff，每个对应一个家族，稀有度为 legendary（价格≥9）：

| buff_id | 名称 | family | requires | 效果 |
|---------|------|--------|----------|------|
| swarm_overlord | 潮涌霸主 | swarm | 无 | 潮涌系Buff≥4时激活 |
| gold_empire | 金元帝国 | coin | 无 | 铸币系Buff≥4时激活 |
| resonance_overlord | 共鸣霸主 | resonance | 无 | 共鸣系Buff≥4时激活 |
| combo_overlord | 连击霸主 | combo | 无 | 连击系Buff≥4时激活 |
| desperation_overlord | 绝境霸主 | desperation | 无 | 绝境系Buff≥4时激活 |

#### Scenario: Overlord buff registration
- **WHEN** swarm_overlord 从 buff.json 加载并注册到 buff_system
- **THEN** 其 `buff_meta["family"]` 为 `"swarm"`，`buff_meta["tags"]` 包含 `"multiplicative"`

### Requirement: Overlord activation condition
族主 Buff SHALL 仅在同族已激活 Buff 数量≥4 时激活。激活条件在每次 `do_*_buff()` 调用时检查。

#### Scenario: Overlord not activated
- **WHEN** swarm_overlord 已注册，但潮涌系已激活 Buff 数量为 3
- **THEN** swarm_overlord 不执行 process_buff()

#### Scenario: Overlord activated
- **WHEN** swarm_overlord 已注册，且潮涌系已激活 Buff 数量≥4
- **THEN** swarm_overlord 执行 process_buff()，施加 ×1.5 乘法奖励

### Requirement: Overlord multiplier effect
族主激活时，SHALL 对该族所有 Buff 在本次 `do_*_buff()` 中累积贡献的百分比加成施加 ×1.5 乘法。具体实现：在管线末尾追加 `该族累积加成 × 0.5` 的额外得分。

#### Scenario: Swarm overlord multiplier
- **WHEN** 潮涌系 4 个 Buff 在 do_post_attack_buff 中共累积贡献了 100 分
- **THEN** swarm_overlord 激活后追加 50 分（100 × 0.5），等效于所有潮涌系加成 ×1.5

#### Scenario: Multiple overlords in same timing
- **WHEN** 潮涌系和铸币系同时满足族主条件，且都在 do_post_attack_buff 中执行
- **THEN** 两个族主独立各自施加 ×1.5，不叠加（潮涌系 ×1.5 + 铸币系 ×1.5，不是 ×2.25）

### Requirement: Overlord accumulation tracking
buff_system.gd SHALL 在每个 `do_*_buff()` 方法中追踪每族 Buff 的累积得分贡献，用于族主 ×1.5 计算。

#### Scenario: Accumulation per family
- **WHEN** do_post_attack_buff 执行完毕
- **THEN** buff_system 内部记录了每个 family 在本次执行中所有 Buff 贡献的 total_score 增量

### Requirement: Overlord visual feedback
族主激活时 SHALL 触发 synergy_overlay 中该族所有 Buff 的光环效果，并弹出特殊飘字显示"×1.5"。

#### Scenario: Overlord activation visual
- **WHEN** swarm_overlord 激活
- **THEN** 所有潮涌系 buff_texture 播放 modulate 脉冲动画，且弹出 "×1.5" 飘字