## MODIFIED Requirements

### Requirement: 负收益buff惩罚减半
有负收益风险的buff SHALL将其惩罚幅度减半，保留风险-收益博弈但降低不对称性。

| buff_id | 原负收益 | 新负收益 | 修改文件 |
|---------|---------|---------|---------|
| chromatic_frenzy | ≤1色 -10% | ≤1色 -5% | chromatic_frenzy_buff.gd |
| resonance_echo | ≤1色 -2金 | ≤1色 -1金 | resonance_echo_buff.gd |

#### Scenario: chromatic_frenzy单色减分降低
- **WHEN** chromatic_frenzy_buff执行且场上颜色种类≤1
- **THEN** 得分变化SHALL为int(once_total_score × -0.05)

#### Scenario: resonance_echo单色扣金降低
- **WHEN** resonance_echo_buff执行且场上颜色种类≤1
- **THEN** 金币变化SHALL为-1（原-2）
