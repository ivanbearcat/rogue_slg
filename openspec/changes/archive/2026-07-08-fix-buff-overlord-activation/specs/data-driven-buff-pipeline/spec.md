## ADDED Requirements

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

### Requirement: BuffSystem family query API extension

BuffSystem SHALL 新增 `get_family_buffs(family_name: String) -> Array` 方法，返回所有 family 匹配的已注册 buff 实例。该方法遍历所有时序和生命周期的 pipeline 数组，收集 `buff.family == family_name` 的实例。

#### Scenario: get_family_buffs returns all family members
- **WHEN** swarm 族有 swarm_tithe（post_attack/ALWAYS）、swarm_call（pre_enemy_turn/ALWAYS）、tide_crusher（post_attack/ALWAYS）、swarm_overlord（post_attack/ALWAYS）共 4 个已注册 buff
- **THEN** `BuffSystem.get_family_buffs("swarm")` SHALL 返回包含 4 个 buff 实例的数组

#### Scenario: get_family_buffs empty for unknown family
- **WHEN** 调用 `get_family_buffs("nonexistent")`
- **THEN** SHALL 返回空数组 `[]`

#### Scenario: get_family_buffs used for overlord flash
- **WHEN** swarm_overlord.process_buff() 需要闪烁同族图标
- **THEN** SHALL 调用 `BuffSystem.get_family_buffs("swarm")` 获取所有同族 buff 实例，遍历取其 `buff_texture`，对非 null 的 texture 调用 `EffectManager.buff_pop_effect()`
