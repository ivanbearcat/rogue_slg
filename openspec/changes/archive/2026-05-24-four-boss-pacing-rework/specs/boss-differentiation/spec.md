## ADDED Requirements

### Requirement: BOSS关卡配置包含差异化参数
stage_info.json中BOSS关的配置行MUST包含以下字段：
- `boss_id`: BOSS标识符（string，如"gatekeeper"/"chameleon"/"tyrant"/"chaos_king"）
- `boss_gate_type`: 击杀门槛骰型（string，值为"duizi"/"shunzi"/"tongse"/"tongdui"/"tongshun"之一）
- `boss_gate_count`: 击杀门槛所需骰子数（integer）
- `boss_debuff_ids`: BOSS专属debuff ID列表（array of string），从boss_debuff_json_data或debuff_json_data中查找
- `boss_extra_elites`: 同时在场的额外精英史莱姆数量（integer，默认0）

非BOSS关的配置行MUST NOT包含上述字段（或这些字段MUST被忽略）。

#### Scenario: 守门人BOSS配置
- **WHEN** 当前关卡为第3关（stage_type="BOSS", boss_id="gatekeeper"）
- **THEN** 系统生成1个BOSS史莱姆，门槛为对子3只（boss_gate_type="duizi", boss_gate_count=3），施加1个从boss_debuff_ids随机选取的debuff（禁用随机1个点数），不生成额外精英（boss_extra_elites=0）

#### Scenario: 变色龙BOSS配置
- **WHEN** 当前关卡为第6关（stage_type="BOSS", boss_id="chameleon"）
- **THEN** 系统生成1个BOSS史莱姆，门槛为同色3只（boss_gate_type="tongse", boss_gate_count=3），施加颜色混乱debuff（boss_debuff_ids=["color_chaos"]），不生成额外精英（boss_extra_elites=0）

#### Scenario: 暴君BOSS配置
- **WHEN** 当前关卡为第9关（stage_type="BOSS", boss_id="tyrant"）
- **THEN** 系统生成1个BOSS史莱姆，门槛为同对2只（boss_gate_type="tongdui", boss_gate_count=2），施加得分上限debuff（boss_debuff_ids=["score_cap"]），额外生成1个精英史莱姆（boss_extra_elites=1）

#### Scenario: 混沌王BOSS配置
- **WHEN** 当前关卡为第12关（stage_type="BOSS", boss_id="chaos_king"）
- **THEN** 系统生成1个BOSS史莱姆，门槛为同顺3只（boss_gate_type="tongshun", boss_gate_count=3），施加2个BOSS debuff（boss_debuff_ids=["attack_score_down", "dice_decay"]），额外生成2个精英史莱姆（boss_extra_elites=2）

### Requirement: BOSS生成使用配置参数而非硬编码
_spawn_boss_slime()函数MUST接受一个Dictionary参数（stage_config），从中读取boss_gate_type、boss_gate_count、boss_debuff_ids、boss_extra_elites。当配置中缺少字段时，MUST使用现有硬编码值作为fallback（Current.BOSS_GATE_TYPES.pick_random()、Current.BOSS_GATE_COUNT等）。

#### Scenario: 使用配置参数生成BOSS
- **WHEN** _spawn_boss_slime被调用且传入stage_config包含boss_gate_type="tongdui"、boss_gate_count=2
- **THEN** 生成的BOSS史莱姆的gate_type为"tongdui"，gate_count为2

#### Scenario: 配置缺失时使用fallback
- **WHEN** _spawn_boss_slime被调用且传入的stage_config为空Dictionary
- **THEN** 生成的BOSS史莱姆的gate_type使用Current.BOSS_GATE_TYPES.pick_random()，gate_count使用Current.BOSS_GATE_COUNT

### Requirement: BOSS debuff从两个JSON数据源查找
_spawn_boss_slime()在应用BOSS debuff时，MUST先在boss_debuff_json_data中按debuff_id查找，若未找到则MUST在debuff_json_data中查找。boss_debuff_ids列表中的每个ID MUST应用1个debuff。

#### Scenario: debuff在boss_debuff.json中
- **WHEN** boss_debuff_ids包含"attack_score_down"，该ID存在于boss_debuff_json_data中
- **THEN** 系统从boss_debuff_json_data中找到对应行并应用debuff

#### Scenario: debuff在debuff.json中
- **WHEN** boss_debuff_ids包含"color_chaos"，该ID不存在于boss_debuff_json_data但存在于debuff_json_data中
- **THEN** 系统从debuff_json_data中找到对应行并应用debuff

#### Scenario: 多个BOSS debuff全部应用
- **WHEN** boss_debuff_ids包含["attack_score_down", "dice_decay"]
- **THEN** 系统应用2个debuff（攻击得分-20%和骰子衰退）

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

### Requirement: 4个BOSS的分数曲线
stage_info.json中12关的target_score MUST遵循以下值：
- 关1: 200, 关2: 300, 关3: 450
- 关4: 650, 关5: 900, 关6: 1300
- 关7: 1900, 关8: 2800, 关9: 4000
- 关10: 5500, 关11: 7500, 关12: 11000

#### Scenario: Ante间分数递增约1.5x
- **WHEN** 对比Ante 1末(关3: 450)和Ante 2末(关6: 1300)
- **THEN** 关6/关3 ≈ 2.89 (2个Ante的累积递增，每Ante约1.7x)

#### Scenario: 无2倍以上单关跳跃
- **WHEN** 计算所有相邻关卡间的target_score比值
- **THEN** 最大比值MUST不超过1.5x

### Requirement: 4个BOSS的金币奖励
stage_info.json中BOSS关的reward_coin MUST为：关3=8, 关6=10, 关9=12, 关12=15。精英关reward_coin=5，普通关reward_coin=3。

#### Scenario: BOSS关金币奖励高于普通关
- **WHEN** 通关第3关（守门人BOSS）
- **THEN** 获得基础金币8（加上HP奖励等）
