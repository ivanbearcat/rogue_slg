## MODIFIED Requirements

### Requirement: swift_overlord 效果改为每移动1格+5%得分
swift_overlord（疾风霸主）SHALL 在疾风系 buff 数量 >= 4 时激活，效果为：①移动力+1（不变）；②攻击时（post_attack），以 Current.once_total_score 为基础，每移动过1格（Current.grids_moved_this_turn）额外增加5%倍率的分数。原"疾风系得分额外+5%"效果移除。

#### Scenario: 移动2格后攻击加成
- **WHEN** swift_overlord 激活，grids_moved_this_turn 为 2，once_total_score 为 100
- **THEN** 额外增加 10 分（2 × 5% × 100）

#### Scenario: 未移动攻击无加成
- **WHEN** swift_overlord 激活，grids_moved_this_turn 为 0
- **THEN** 得分加成为 0

#### Scenario: 移动4格后攻击加成
- **WHEN** swift_overlord 激活，grids_moved_this_turn 为 4，once_total_score 为 100
- **THEN** 额外增加 20 分（4 × 5% × 100）

#### Scenario: 疾风系不足4个不激活
- **WHEN** 疾风系 buff 数量为 3
- **THEN** swift_overlord 不触发任何效果
