## ADDED Requirements

### Requirement: Debuff severity field
Every debuff entry in `debuff.json` SHALL declare a `severity` field with value `"normal"` or `"boss"`. Normal debuffs are applied during regular gameplay. Boss debuffs are stronger variants applied by elite and boss slimes.

#### Scenario: Debuff with normal severity
- **WHEN** a debuff entry in `debuff.json` contains `"severity": "normal"`
- **THEN** that debuff is eligible for selection during normal stage debuff generation

#### Scenario: Debuff with boss severity
- **WHEN** a debuff entry in `debuff.json` contains `"severity": "boss"`
- **THEN** that debuff is eligible for selection by elite and boss slimes

#### Scenario: Debuff without severity field
- **WHEN** a debuff entry in `debuff.json` does not contain a `severity` field
- **THEN** the system SHALL treat it as `"severity": "normal"` by default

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

### Requirement: Unified debuff config
All debuff definitions SHALL reside in a single `debuff.json` file. The separate `boss_debuff.json` file SHALL be deleted. Boss-only debuffs (`attack_score_down`, `fragile`) SHALL be merged into `debuff.json` with `"severity": "boss"`.

#### Scenario: Boss debuffs merged into debuff.json
- **WHEN** the game loads debuff data
- **THEN** `attack_score_down` and `fragile` are present in `debuff.json` with `"severity": "boss"`
- **AND** `boss_debuff.json` does not exist

#### Scenario: Game manager loads single debuff file
- **WHEN** `game_manager.gd` initializes
- **THEN** it loads only `debuff.json`
- **AND** it does not load `boss_debuff.json`

### Requirement: Elite slime random debuff from boss pool
When an elite slime spawns, it SHALL randomly select 1 debuff from entries in `debuff.json` where `severity` is `"boss"`. The debuff SHALL be registered with ELITE lifecycle type.

#### Scenario: Elite slime applies random boss debuff
- **WHEN** an elite slime spawns
- **THEN** the system randomly selects 1 debuff from the boss severity pool
- **AND** registers it with `BuffSystem.buff_type.ELITE`

#### Scenario: No boss debuffs available
- **WHEN** an elite slime spawns but no boss debuffs exist in `debuff.json`
- **THEN** no debuff is applied (graceful skip)

### Requirement: Boss slime random debuff from boss pool
When a boss slime spawns, it SHALL randomly select 1-2 debuffs from entries in `debuff.json` where `severity` is `"boss"`. The debuff(s) SHALL be registered with ELITE lifecycle type. The hardcoded `boss_debuff_ids` from stage config SHALL no longer be used.

#### Scenario: Boss slime applies random boss debuff
- **WHEN** a boss slime spawns
- **THEN** the system randomly selects 1-2 debuffs from the boss severity pool
- **AND** registers each with `BuffSystem.buff_type.ELITE`

#### Scenario: Boss slime debuff count
- **WHEN** a boss slime spawns
- **THEN** it applies at least 1 and at most 2 boss debuffs

### Requirement: is_curse_debuff field removed
The `is_curse_debuff` boolean field SHALL be removed from all debuff entries. It is replaced by the `severity` field.

#### Scenario: No is_curse_debuff in config
- **WHEN** loading `debuff.json`
- **THEN** no entry contains the key `is_curse_debuff`

## REMOVED Requirements

### Requirement: Curse severity类型
**Reason**: "curse"分类名语义不直观，无法表达debuff来源类型，替换为"boss"
**Migration**: 将所有`severity: "curse"`改为`severity: "boss"`（attack_score_down除外，改为`severity: "normal"`），将代码中`severity == "curse"`判断改为`severity == "boss"`
