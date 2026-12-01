## MODIFIED Requirements

### Requirement: BuffSystem管线数据驱动架构
BuffSystem SHALL 使用数据驱动的管线字典替代20个独立数组。管线结构为 `var pipelines: Dictionary`，key为时序名称（"pre_attack"/"post_attack"/"pre_enemy_turn"/"pre_hero_turn"/"post_hero_move"），value为生命周期字典 `{ONCE: [], STAGE: [], ALWAYS: [], ELITE: []}`。slime_explosion buff SHALL 注册到`post_attack`时序、`swarm`族系。

#### Scenario: 初始化5个管线
- **WHEN** BuffSystem._ready()执行
- **THEN** pipelines字典SHALL包含5个key，每个value包含ONCE/STAGE/ALWAYS/ELITE四个空数组

#### Scenario: 注册buff到指定管线
- **WHEN** 调用set_buff("pre_attack", buff, BuffSystem.buff_type.ALWAYS)
- **THEN** pipelines["pre_attack"][ALWAYS] SHALL 包含该buff，且buff.set_buff() SHALL 被调用

#### Scenario: 执行指定管线
- **WHEN** 调用do_buff("pre_attack")
- **THEN** 按ONCE→STAGE→ALWAYS→ELITE顺序处理，ONCE类buff处理后clear并移除，其他类型仅process

#### Scenario: slime_explosion归入swarm族系
- **WHEN** slime_explosion从buff.json加载
- **THEN** 其family SHALL为"swarm"
- **AND** get_family_count("swarm") SHALL将其计入

#### Scenario: slime_explosion不归入hunt族系
- **WHEN** 调用get_family_count("hunt")
- **THEN** slime_explosion SHALL不被计入hunt族数量

### Requirement: 向后兼容的public API wrapper
BuffSystem SHALL 保留原有public API（set_pre_attack_buff/set_post_attack_buff等、do_pre_attack_buff/do_post_attack_buff等）作为wrapper，内部委托到通用方法 set_buff(timing, buff, lifecycle) 和 do_buff(timing)。

#### Scenario: set_pre_attack_buff委托到set_buff
- **WHEN** 调用set_pre_attack_buff(buff, type)
- **THEN** 内部SHALL调用set_buff("pre_attack", buff, type)

#### Scenario: do_pre_attack_buff委托到do_buff
- **WHEN** 调用do_pre_attack_buff()
- **THEN** 内部SHALL调用do_buff("pre_attack")

#### Scenario: clear_stage_buff清理所有管线的STAGE
- **WHEN** 调用clear_stage_buff()
- **THEN** pipelines中所有时序的STAGE数组SHALL被清空，每个buff的clear_buff()SHALL被调用

## ADDED Requirements

### Requirement: slime_explosion算法改为每3只史莱姆+10%
slime_explosion buff SHALL在post_attack时序触发，效果为：攻击后，场上每有3只存活史莱姆，以本次得分为基础，额外增加10%倍率的分数。计算公式为 `int(Current.once_total_score * floor(slime_count / 3) * 0.10)`。family为"swarm"，tags为`["on_attack", "slime_count", "linear", "aggression", "rare"]`。

#### Scenario: 0-2只史莱姆不触发
- **WHEN** 攻击后存活史莱姆数为0、1或2
- **THEN** slime_explosion SHALL不触发，不增加分数

#### Scenario: 3-5只史莱姆+10%
- **WHEN** 攻击后存活史莱姆数为3
- **THEN** 分数 SHALL 增加 `int(once_total_score * 1 * 0.10)`

#### Scenario: 6-8只史莱姆+20%
- **WHEN** 攻击后存活史莱姆数为6
- **THEN** 分数 SHALL 增加 `int(once_total_score * 2 * 0.10)`

#### Scenario: 9-11只史莱姆+30%
- **WHEN** 攻击后存活史莱姆数为9
- **THEN** 分数 SHALL 增加 `int(once_total_score * 3 * 0.10)`

#### Scenario: 12只史莱姆+40%
- **WHEN** 攻击后存活史莱姆数为12
- **THEN** 分数 SHALL 增加 `int(once_total_score * 4 * 0.10)`
