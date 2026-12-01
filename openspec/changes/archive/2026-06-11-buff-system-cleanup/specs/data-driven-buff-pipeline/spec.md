## ADDED Requirements

### Requirement: BuffSystem管线数据驱动架构
BuffSystem SHALL 使用数据驱动的管线字典替代20个独立数组。管线结构为 `var pipelines: Dictionary`，key为时序名称（"pre_attack"/"post_attack"/"pre_enemy_turn"/"pre_hero_turn"/"post_hero_move"），value为生命周期字典 `{ONCE: [], STAGE: [], ALWAYS: [], ELITE: []}`。

#### Scenario: 初始化5个管线
- **WHEN** BuffSystem._ready()执行
- **THEN** pipelines字典SHALL包含5个key，每个value包含ONCE/STAGE/ALWAYS/ELITE四个空数组

#### Scenario: 注册buff到指定管线
- **WHEN** 调用set_buff("pre_attack", buff, BuffSystem.buff_type.ALWAYS)
- **THEN** pipelines["pre_attack"][ALWAYS] SHALL 包含该buff，且buff.set_buff() SHALL 被调用

#### Scenario: 执行指定管线
- **WHEN** 调用do_buff("pre_attack")
- **THEN** 按ONCE→STAGE→ALWAYS→ELITE顺序处理，ONCE类buff处理后clear并移除，其他类型仅process

#### Scenario: 族主乘法统一处理
- **WHEN** do_buff()处理完所有生命周期后
- **THEN** SHALL 检查该时序中是否有族主buff，如有则对同家族buff应用×1.5乘法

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

### Requirement: 家族查询API保持不变
BuffSystem的家族查询API（get_family_count、get_buffs_by_tag、is_buff_registered等）SHALL保持不变，继续从pipelines中扫描所有时序和生命周期来计算结果。

#### Scenario: get_family_count统计正确
- **WHEN** 调用get_family_count("swarm")
- **THEN** SHALL 遍历pipelines中所有时序的所有生命周期，统计family="swarm"的buff数量

#### Scenario: is_buff_registered检测正确
- **WHEN** 调用is_buff_registered("slime_plus_one")
- **THEN** SHALL 遍历pipelines中所有时序的所有生命周期，检查是否存在buff_id匹配的buff
