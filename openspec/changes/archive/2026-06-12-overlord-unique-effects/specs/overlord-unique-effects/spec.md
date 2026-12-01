## ADDED Requirements

### Requirement: Swarm overlord - 数量压制
潮涌霸主(swarm_overlord)激活时，SHALL对蜂群系得分贡献施加基于存活史莱姆数量的增幅：每有1个存活史莱姆，蜂群系得分贡献额外+5%。公式：`bonus = roundi(accumulated × slime_count × 0.05)`。无上限。

#### Scenario: Swarm overlord with 10 slimes
- **WHEN** 蜂群系≥4 buff已注册，存活史莱姆=10，蜂群系accumulated=25
- **THEN** bonus = roundi(25 × 10 × 0.05) = 13，追加到total_score

#### Scenario: Swarm overlord with 6 slimes (early game)
- **WHEN** 蜂群系≥4 buff已注册，存活史莱姆=6，蜂群系accumulated=15
- **THEN** bonus = roundi(15 × 6 × 0.05) = 5，追加到total_score

#### Scenario: Swarm overlord not activated
- **WHEN** 蜂群系已注册buff数量<4
- **THEN** 不施加数量压制效果

### Requirement: Coin overlord - 金元洪流
金元帝国(gold_empire)激活时，SHALL在每回合(pre_enemy_turn时序)执行：1) 金币+2；2) 获得当前金币量20%的分数。公式：`bonus = roundi(Current.gold × 0.20)`。

#### Scenario: Coin overlord with 15 gold
- **WHEN** 铸币系≥4 buff已注册，当前金币=15
- **THEN** 金币+2(变为17)，bonus = roundi(15 × 0.20) = 3，追加到total_score

#### Scenario: Coin overlord with 8 gold (early game)
- **WHEN** 铸币系≥4 buff已注册，当前金币=8
- **THEN** 金币+2(变为10)，bonus = roundi(8 × 0.20) = 2，追加到total_score

#### Scenario: Coin overlord not activated
- **WHEN** 铸币系已注册buff数量<4
- **THEN** 不施加金元洪流效果

### Requirement: Resonance overlord - 共鸣叠加
共鸣霸主(resonance_overlord)激活时，SHALL对共鸣系得分贡献施加共鸣叠层倍率。每有1个共鸣系buff成功触发得分(使family_accumulation["resonance"]增加>0)，共鸣叠层+5%。叠层每关上限50%，每关开始重置为0。公式：`bonus = roundi(accumulated × resonance_ramp)`。

#### Scenario: Resonance overlord with 30% ramp
- **WHEN** 共鸣系≥4 buff已注册，resonance_ramp=0.30，共鸣系accumulated=22
- **THEN** bonus = roundi(22 × 0.30) = 7，追加到total_score

#### Scenario: Resonance ramp increment on buff trigger
- **WHEN** 共鸣系≥4 buff已注册，1个共鸣系buff成功触发得分
- **THEN** resonance_ramp += 0.05

#### Scenario: Resonance ramp capped at 50%
- **WHEN** resonance_ramp = 0.48，1个共鸣系buff成功触发得分
- **THEN** resonance_ramp = min(0.48 + 0.05, 0.50) = 0.50

#### Scenario: Resonance ramp reset on new stage
- **WHEN** 新关卡开始
- **THEN** resonance_ramp = 0

### Requirement: Combo overlord - 连击惯性
连击霸主(combo_overlord)激活时，SHALL：1) 移动力+1；2) 对连击系得分贡献施加连击叠层倍率。每消耗1点移动力(每实际移动1格)，连击叠层+3%。叠层每关上限50%，每关开始重置为0。公式：`bonus = roundi(accumulated × combo_ramp)`。

#### Scenario: Combo overlord with 30% ramp
- **WHEN** 连击系≥4 buff已注册，combo_ramp=0.30，连击系accumulated=11
- **THEN** bonus = roundi(11 × 0.30) = 3，追加到total_score

#### Scenario: Combo ramp increment on movement
- **WHEN** 连击系≥4 buff已注册，玩家实际移动1格
- **THEN** combo_ramp += 0.03

#### Scenario: Combo ramp capped at 50%
- **WHEN** combo_ramp = 0.49，玩家实际移动1格
- **THEN** combo_ramp = min(0.49 + 0.03, 0.50) = 0.50

#### Scenario: Combo ramp reset on new stage
- **WHEN** 新关卡开始
- **THEN** combo_ramp = 0

#### Scenario: Combo overlord movement bonus
- **WHEN** 连击系≥4 buff已注册
- **THEN** 玩家移动力+1

### Requirement: Desperation overlord - 绝境求生
绝境霸主(desperation_overlord)激活时，SHALL：1) 获得1次全局免死(整个run有效)；2) 每有1个debuff，绝境系得分贡献额外+8%(无上限)。公式：`bonus = roundi(accumulated × debuff_count × 0.08)`。

#### Scenario: Desperation overlord with 4 debuffs
- **WHEN** 绝境系≥4 buff已注册，debuff数=4，绝境系accumulated=17
- **THEN** bonus = roundi(17 × 4 × 0.08) = 5，追加到total_score

#### Scenario: Desperation overlord grants death immunity
- **WHEN** 绝境系≥4 buff已注册，领主首次激活
- **THEN** Current.has_death_immunity = true，Current.death_immunity_used = false

#### Scenario: Desperation overlord not activated
- **WHEN** 绝境系已注册buff数量<4
- **THEN** 不施加绝境求生效果，不授予免死

### Requirement: Vitality overlord - 生机繁衍
生机霸主(vitality_overlord)激活时，SHALL在每次回血事件中将最大生命值+2。不施加回血×1.5增幅。

#### Scenario: Vitality overlord on heal
- **WHEN** 生机系≥4 buff已注册，发生1次回血事件
- **THEN** 最大生命值+2

#### Scenario: Vitality overlord no score multiplier
- **WHEN** 生机系≥4 buff已注册，生机系buff贡献得分
- **THEN** 不施加任何得分乘法效果(生机领主不参与得分维度)

#### Scenario: Vitality overlord not activated
- **WHEN** 生机系已注册buff数量<4
- **THEN** 回血时不增加最大生命值

### Requirement: Overlord unified multiplier removed
`buff_system._apply_overlord_multiplier()` SHALL 从buff_system中移除。领主效果由各自领主buff脚本的process_buff()实现。

#### Scenario: No unified ×1.5 multiplier
- **WHEN** 任意家族≥4 buff已注册，该族accumulated>0
- **THEN** 不再追加`int(accumulated × 0.5)`的统一乘法bonus
