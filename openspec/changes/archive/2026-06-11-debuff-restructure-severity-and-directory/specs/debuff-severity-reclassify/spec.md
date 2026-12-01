## ADDED Requirements

### Requirement: Debuff severity使用boss替代curse
系统SHALL使用"boss"作为debuff severity字段值来标识BOSS类型debuff，不再使用"curse"。

#### Scenario: 精英生成筛选BOSS debuff
- **WHEN** 精英史莱姆生成时筛选可施加的debuff
- **THEN** 系统通过`severity == "boss"`筛选debuff池，而非`severity == "curse"`

#### Scenario: BOSS生成筛选BOSS debuff
- **WHEN** BOSS史莱姆生成时筛选可施加的debuff
- **THEN** 系统通过`severity == "boss"`筛选debuff池（包括fixed_curses和随机curse池）

#### Scenario: 关卡debuff设置筛选BOSS debuff
- **WHEN** 关卡设置BOSS debuff时筛选可施加的debuff
- **THEN** 系统通过`severity == "boss"`筛选debuff池

### Requirement: attack_score_down为normal类型debuff
attack_score_down debuff SHALL被分类为severity "normal"类型，而非BOSS类型。

#### Scenario: attack_score_down不在BOSS debuff池中
- **WHEN** 系统通过`severity == "boss"`筛选debuff池
- **THEN** attack_score_down不包含在筛选结果中

#### Scenario: attack_score_down可通过fixed_curses施加
- **WHEN** stage_info.json中boss_fixed_curses包含"attack_score_down"
- **THEN** BOSS仍可通过debuff_id直接匹配施加attack_score_down

### Requirement: 非attack_score_down的原curse debuff为boss类型
原severity为"curse"的debuff（除attack_score_down外）SHALL改为severity "boss"。

#### Scenario: current_score_down curse版改为boss
- **WHEN** debuff_id为"current_score_down"且原severity为"curse"的debuff配置项
- **THEN** 其severity值改为"boss"

#### Scenario: dice_decay_curse改为boss
- **WHEN** debuff_id为"dice_decay_curse"的debuff配置项
- **THEN** 其severity值改为"boss"

#### Scenario: fragile改为boss
- **WHEN** debuff_id为"fragile"的debuff配置项
- **THEN** 其severity值改为"boss"

## REMOVED Requirements

### Requirement: Curse severity类型
**Reason**: "curse"分类名语义不直观，无法表达debuff来源类型，替换为"boss"
**Migration**: 将所有`severity: "curse"`改为`severity: "boss"`（attack_score_down除外，改为`severity: "normal"`），将代码中`severity == "curse"`判断改为`severity == "boss"`
