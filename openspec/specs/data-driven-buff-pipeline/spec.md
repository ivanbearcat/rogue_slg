## Purpose

BuffSystem�����������߼ܹ���ͳһ����buffע�ᡢʱ�򴥷���Ч��ִ��
## Requirements
### Requirement: BuffSystem管线数据驱动架构
BuffSystem SHALL 使用数据驱动的管线字典替�?0个独立数组。管线结构为 `var pipelines: Dictionary`，key为时序名称（"pre_attack"/"post_attack"/"pre_enemy_turn"/"pre_hero_turn"/"post_hero_move"），value为生命周期字�?`{ONCE: [], STAGE: [], ALWAYS: [], ELITE: []}`。slime_explosion buff SHALL 注册到`post_attack`时序、`swarm`族系�?
#### Scenario: 初始�?个管�?- **WHEN** BuffSystem._ready()执行
- **THEN** pipelines字典SHALL包含5个key，每个value包含ONCE/STAGE/ALWAYS/ELITE四个空数�?
#### Scenario: 注册buff到指定管�?- **WHEN** 调用set_buff("pre_attack", buff, BuffSystem.buff_type.ALWAYS)
- **THEN** pipelines["pre_attack"][ALWAYS] SHALL 包含该buff，且buff.set_buff() SHALL 被调�?
#### Scenario: 执行指定管线
- **WHEN** 调用do_buff("pre_attack")
- **THEN** 按ONCE→STAGE→ALWAYS→ELITE顺序处理，ONCE类buff处理后clear并移除，其他类型仅process

#### Scenario: slime_explosion归入swarm族系
- **WHEN** slime_explosion从buff.json加载
- **THEN** 其family SHALL�?swarm"
- **AND** get_family_count("swarm") SHALL将其计入

#### Scenario: slime_explosion不归入hunt族系
- **WHEN** 调用get_family_count("hunt")
- **THEN** slime_explosion SHALL不被计入hunt族数�?
#### Scenario: 族主乘法统一处理
- **WHEN** do_buff()处理完所有生命周期后
- **THEN** SHALL 检查该时序中是否有族主buff，如有则对同家族buff应用×1.5乘法

### Requirement: 向后兼容的public API wrapper
BuffSystem SHALL 保留原有public API（set_pre_attack_buff/set_post_attack_buff等、do_pre_attack_buff/do_post_attack_buff等）作为wrapper，内部委托到通用方法 set_buff(timing, buff, lifecycle) �?do_buff(timing)�?
#### Scenario: set_pre_attack_buff委托到set_buff
- **WHEN** 调用set_pre_attack_buff(buff, type)
- **THEN** 内部SHALL调用set_buff("pre_attack", buff, type)

#### Scenario: do_pre_attack_buff委托到do_buff
- **WHEN** 调用do_pre_attack_buff()
- **THEN** 内部SHALL调用do_buff("pre_attack")

#### Scenario: clear_stage_buff清理所有管线的STAGE
- **WHEN** 调用clear_stage_buff()
- **THEN** pipelines中所有时序的STAGE数组SHALL被清空，每个buff的clear_buff()SHALL被调�?

### Requirement: 家族查询API保持不变
BuffSystem的家族查询API（get_family_count、get_buffs_by_tag、is_buff_registered等）SHALL保持不变，继续从pipelines中扫描所有时序和生命周期来计算结果�?
#### Scenario: get_family_count统计正确
- **WHEN** 调用get_family_count("swarm")
- **THEN** SHALL 遍历pipelines中所有时序的所有生命周期，统计family="swarm"的buff数量

#### Scenario: is_buff_registered检测正�?- **WHEN** 调用is_buff_registered("slime_plus_one")
- **THEN** SHALL 遍历pipelines中所有时序的所有生命周期，检查是否存在buff_id匹配的buff

### Requirement: slime_explosion算法改为�?只史莱姆+10%
slime_explosion buff SHALL在post_attack时序触发，效果为：攻击后，场上每�?只存活史莱姆，以本次得分为基础，额外增�?0%倍率的分数。计算公式为 `int(Current.once_total_score * floor(slime_count / 3) * 0.10)`。family�?swarm"，tags为`["on_attack", "slime_count", "linear", "aggression", "rare"]`�?
#### Scenario: 0-2只史莱姆不触�?- **WHEN** 攻击后存活史莱姆数为0�?�?
- **THEN** slime_explosion SHALL不触发，不增加分�?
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

### Requirement: Overlord auto-registration in _set_buff

`game_manager._set_buff()` 在完成普通 buff 的注册（`BuffSystem.callv("set_" + buff_type, [buff, ALWAYS])` 和 `set_meta`）之后，SHALL 执行同族霸主自动注册检查：

1. 取 `buff.family`，若为空字符串则跳过
2. 调用 `BuffSystem.get_family_count(buff.family)` 获取当前同族已注册 buff 数量（不含霸主，因霸主此时未注册）
3. 若 count >= 4，遍历 `buff_json_data` 查找 `family == buff.family` 且 `auto_activate == true` 的霸主条目
4. 对找到的霸主条目，先 `BuffSystem.is_buff_registered(buff_id)` 检查是否已注册，已注册则跳过
5. 未注册则 `load(buff_row["buff_res"]).new(buff_row, self)` 实例化，`BuffSystem.set_post_attack_buff(overlord, ALWAYS)` 注册
6. 霸主的 `set_buff()` 会在 `set_post_attack_buff` 内部被调用

#### Scenario: _set_buff triggers overlord check
- **WHEN** `game_manager._set_buff()` 成功注册一个 family="swarm" 的普通 buff，且此后 swarm 族 count 变为 4
- **THEN** SHALL 查找并注册 swarm_overlord 到 `post_attack_buff` / `ALWAYS`

#### Scenario: _set_buff skips overlord check for empty family
- **WHEN** `game_manager._set_buff()` 注册一个 family="" 的 buff
- **THEN** SHALL 跳过霸主自动注册检查

#### Scenario: _set_buff does not re-register existing overlord
- **WHEN** `game_manager._set_buff()` 注册第 5 个 swarm buff，swarm_overlord 已注册
- **THEN** `is_buff_registered("swarm_overlord")` 返回 true，SHALL 跳过注册

### Requirement: BuffSystem family query API

BuffSystem SHALL 提供 `get_family_buffs(family_name: String) -> Array` 方法，返回所有 family 匹配的已注册 buff 实例（遍历所有时序与生命周期的 pipeline 数组，收集 `buff.family == family_name` 的实例）。

#### Scenario: get_family_buffs returns all family members
- **WHEN** swarm 族有 swarm_tithe（post_attack/ALWAYS）、swarm_call（pre_enemy_turn/ALWAYS）、tide_crusher（post_attack/ALWAYS）、swarm_overlord（post_attack/ALWAYS）共 4 个已注册 buff
- **THEN** `BuffSystem.get_family_buffs("swarm")` SHALL 返回包含 4 个 buff 实例的数组

#### Scenario: get_family_buffs empty for unknown family
- **WHEN** 调用 `get_family_buffs("nonexistent")`
- **THEN** SHALL 返回空数组 `[]`

