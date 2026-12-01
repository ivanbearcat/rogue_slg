## ADDED Requirements

### Requirement: Coin overlord gold income per turn
金元帝国(gold_empire)激活时，SHALL在每个pre_enemy_turn时序中给玩家金币+2。

#### Scenario: Gold income per turn
- **WHEN** 铸币系≥4 buff已注册，当前金币=10
- **THEN** 金币变为12

#### Scenario: Gold income when overlord not active
- **WHEN** 铸币系已注册buff数量<4
- **THEN** 金币不增加

### Requirement: Coin overlord gold percent score
金元帝国激活时，SHALL在每个pre_enemy_turn时序中获得相当于当前金币量20%的分数。公式：`bonus = roundi(Current.gold × 0.20)`。注意：bonus基于加金币前的金币量计算。

#### Scenario: Gold percent score with 15 gold
- **WHEN** 铸币系≥4 buff已注册，当前金币=15
- **THEN** bonus = roundi(15 × 0.20) = 3，追加到total_score，然后金币+2

#### Scenario: Gold percent score with 8 gold
- **WHEN** 铸币系≥4 buff已注册，当前金币=8
- **THEN** bonus = roundi(8 × 0.20) = 2，追加到total_score，然后金币+2

#### Scenario: Gold percent score with 0 gold
- **WHEN** 铸币系≥4 buff已注册，当前金币=0
- **THEN** bonus = roundi(0 × 0.20) = 0，不追加分数，但金币+2

### Requirement: Gold percent score visual feedback
金币被动得分 SHALL 显示金色飘字效果，与旧领主乘法飘字一致。

#### Scenario: Gold percent score float number
- **WHEN** 金元帝国产生被动得分bonus>0
- **THEN** 弹出金色飘字显示bonus值
