## ADDED Requirements

### Requirement: BOSS关卡配置包含差异化参数
stage_info.json中BOSS关的配置行MUST包含以下字段：
- `boss_id`: BOSS标识符（string，值为"gatekeeper"/"chameleon"/"chaos_king"之一）
- `boss_gate_type`: 击杀门槛骰型（string，值为"duizi"/"shunzi"/"tongse"/"tongdui"/"tongshun"之一）
- `boss_gate_count`: 击杀门槛所需骰子数（integer）
- `boss_fixed_curses`: 固定诅咒debuff ID列表（array of string）
- `boss_curse_count`: 随机诅咒数量（integer）
- `boss_extra_elites`: 同时在场的额外精英史莱姆数量（integer，默认0）

非BOSS关的配置行MUST NOT包含上述字段（或这些字段MUST被忽略）。

#### Scenario: 守门人BOSS配置
- **WHEN** 当前关卡为第4关（stage_type="BOSS", boss_id="gatekeeper"）
- **THEN** 系统生成1个BOSS史莱姆，门槛为对子3只（boss_gate_type="duizi", boss_gate_count=3），施加0个固定诅咒+1个随机诅咒（boss_fixed_curses=[], boss_curse_count=1），不生成额外精英（boss_extra_elites=0）

#### Scenario: 变色龙BOSS配置
- **WHEN** 当前关卡为第8关（stage_type="BOSS", boss_id="chameleon"）
- **THEN** 系统生成1个BOSS史莱姆，门槛为同色3只（boss_gate_type="tongse", boss_gate_count=3），施加0个固定诅咒+2个随机诅咒（boss_fixed_curses=[], boss_curse_count=2），不生成额外精英（boss_extra_elites=0）

#### Scenario: 混沌王BOSS配置
- **WHEN** 当前关卡为第12关（stage_type="BOSS", boss_id="chaos_king"）
- **THEN** 系统生成1个BOSS史莱姆，门槛为同顺3只（boss_gate_type="tongshun", boss_gate_count=3），施加1个固定诅咒attack_score_down+2个随机诅咒（boss_fixed_curses=["attack_score_down"], boss_curse_count=2），额外生成2个精英史莱姆（boss_extra_elites=2）

### Requirement: BOSS生成使用配置参数而非硬编码
_spawn_boss_slime()函数MUST接受一个Dictionary参数（stage_config），从中读取boss_gate_type、boss_gate_count、boss_fixed_curses、boss_curse_count、boss_extra_elites。当配置中缺少字段时，MUST使用现有硬编码值作为fallback（Current.BOSS_GATE_TYPES.pick_random()、Current.BOSS_GATE_COUNT等）。诅咒逻辑MUST使用boss_fixed_curses和boss_curse_count（见boss-curse-config spec），不再使用randi_range(1,2)硬编码。

#### Scenario: 使用配置参数生成BOSS
- **WHEN** _spawn_boss_slime被调用且传入stage_config包含boss_gate_type="tongshun"、boss_gate_count=3、boss_fixed_curses=["attack_score_down"]、boss_curse_count=2
- **THEN** 生成的BOSS史莱姆的gate_type为"tongshun"，gate_count为3，施加1个固定诅咒attack_score_down+2个随机诅咒

#### Scenario: 配置缺失时使用fallback
- **WHEN** _spawn_boss_slime被调用且传入的stage_config为空Dictionary
- **THEN** 生成的BOSS史莱姆的gate_type使用Current.BOSS_GATE_TYPES.pick_random()，gate_count使用Current.BOSS_GATE_COUNT，诅咒逻辑使用fallback（boss_fixed_curses=[], boss_curse_count=1）

### Requirement: BOSS额外精英史莱姆
_spawn_boss_slime()在生成BOSS史莱姆并应用debuff后，MUST根据boss_extra_elites的值调用_spawn_elite_slime()相应次数。每次调用MUST await完成后再调用下一次。

#### Scenario: 生成1个额外精英
- **WHEN** boss_extra_elites=1
- **THEN** 系统在BOSS史莱姆生成后，额外调用1次_spawn_elite_slime()

#### Scenario: 不生成额外精英
- **WHEN** boss_extra_elites=0或字段不存在
- **THEN** 系统不调用_spawn_elite_slime()

#### Scenario: 生成2个额外精英
- **WHEN** boss_extra_elites=2
- **THEN** 系统在BOSS史莱姆生成后，依次调用2次_spawn_elite_slime()

### Requirement: 3个BOSS的分数曲线
stage_info.json中12关的target_score MUST遵循以下值：
- 关1: 150, 关2: 250, 关3: 400, 关4: 600
- 关5: 900, 关6: 1400, 关7: 2100, 关8: 3200
- 关9: 4800, 关10: 7000, 关11: 10000, 关12: 15000

#### Scenario: 周期内分数递增约1.5x
- **WHEN** 对比周期1内相邻关卡（关1:150→关2:250→关3:400→关4:600）
- **THEN** 相邻关卡比值约1.5-1.67x

#### Scenario: 周期间分数跃升约2.25x
- **WHEN** 对比周期1末BOSS(关4:600)和周期2首普通(关5:900)
- **THEN** 关5/关4 = 1.5x

#### Scenario: 无2倍以上单关跳跃
- **WHEN** 计算所有相邻关卡间的target_score比值
- **THEN** 最大比值MUST不超过1.67x

### Requirement: 3个BOSS的金币奖励
stage_info.json中BOSS关的reward_coin MUST为：关4=8, 关8=10, 关12=15。精英关reward_coin=5，普通关reward_coin=3。

#### Scenario: BOSS关金币奖励高于普通关
- **WHEN** 通关第4关（守门人BOSS）
- **THEN** 获得基础金币8（加上HP奖励等）

## REMOVED Requirements

### Requirement: 暴君BOSS配置
**Reason**: 3×4周期结构只有3个BOSS位，暴君与混沌王定位重叠（高门槛惩罚型），合并为混沌王
**Migration**: 暴君的boss_id="tyrant"及相关配置从stage_info.json中移除，混沌王继承终局BOSS角色
