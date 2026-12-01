## ADDED Requirements

### Requirement: 破釜沉舟得分加成不截断
破釜沉舟的得分加成计算 SHALL 使用 `roundi()` 而非 `int()`，避免低分时加成被截断为 0。

#### Scenario: 低分时加成生效
- **WHEN** 破釜沉舟激活（`scorched_earth_bonus = 0.35`）且 `once_total_score = 2`
- **THEN** 得分加成 SHALL 为 `roundi(2 * 0.35) = 1`，加成生效

#### Scenario: 极低分时不加成
- **WHEN** 破釜沉舟激活且 `once_total_score = 1`
- **THEN** 得分加成 SHALL 为 `roundi(1 * 0.35) = 0`，加成不生效（HP已扣除但分数太低无法加成）

#### Scenario: 正常分数加成
- **WHEN** 破釜沉舟激活且 `once_total_score = 100`
- **THEN** 得分加成 SHALL 为 `roundi(100 * 0.35) = 35`

### Requirement: 破釜沉舟加成飘字特效
当破釜沉舟的得分加成生效时，系统 SHALL 在英雄位置显示飘字特效，让玩家能感知到加成。

#### Scenario: 加成生效时显示飘字
- **WHEN** 破釜沉舟加成计算结果 > 0
- **THEN** 系统 SHALL 在英雄位置显示金色飘字特效，内容为加成数值

#### Scenario: 加成为0时不显示飘字
- **WHEN** 破釜沉舟加成计算结果 = 0
- **THEN** 系统 SHALL NOT 显示飘字特效
