## MODIFIED Requirements

### Requirement: 新关卡类型分布
stage_info.json中12关的stage_type MUST为：
- 关1: "普通", 关2: "普通", 关3: "精英", 关4: "BOSS"
- 关5: "普通", 关6: "普通", 关7: "精英", 关8: "BOSS"
- 关9: "普通", 关10: "精英", 关11: "精英", 关12: "BOSS"

#### Scenario: 3个周期各以BOSS收尾
- **WHEN** 查看stage_info.json的stage_type分布
- **THEN** 关4/8/12的stage_type均为"BOSS"

#### Scenario: 周期1和2各有2关普通
- **WHEN** 查看关1-4的stage_type
- **THEN** 关1="普通", 关2="普通", 关3="精英", 关4="BOSS"

#### Scenario: 周期3末尾全程高压
- **WHEN** 查看关9-12的stage_type
- **THEN** 关9="普通", 关10="精英", 关11="精英", 关12="BOSS"（4关中仅1关普通）

### Requirement: 精英关仍使用现有_spawn_elite_slime逻辑
精英关的精英史莱姆生成MUST继续使用现有的_spawn_elite_slime()函数，包括：随机门槛类型、从severity="curse"的debuff中随机选取1个诅咒、红色轮廓。不做改动。

#### Scenario: 精英关生成逻辑不变
- **WHEN** 当前关卡stage_type为"精英"（如关3）
- **THEN** 系统调用现有_spawn_elite_slime()，行为与之前完全一致
