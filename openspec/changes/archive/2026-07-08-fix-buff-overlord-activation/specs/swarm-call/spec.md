## ADDED Requirements

### Requirement: Swarm call timing

潮涌呼唤（swarm_call）buff SHALL 注册在 `pre_enemy_turn_buff` 时序（而非 `pre_hero_turn_buff`），使 `process_buff()` 在 `_turn_process()` 之前执行。这确保攻击后检测到 `< 3` 时设置的 `swarm_call_pending` 能在紧接的 `_turn_process()` 中被消耗，本回合即多生成 1 只史莱姆。

`config/buff.json` 中 `swarm_call` 条目的 `buff_type` SHALL 为 `"pre_enemy_turn_buff"`。

#### Scenario: Swarm call detects low slime count before spawn
- **WHEN** 攻击后场上存活史莱姆 < 3，`do_pre_enemy_turn_buff` 触发 swarm_call.process_buff()
- **THEN** `Current.swarm_call_pending` SHALL += 1
- **AND** 紧接的 `_turn_process()` SHALL 消耗 pending，`slime_create_num` += pending，生成额外史莱姆

#### Scenario: Swarm call does not trigger when enough slimes
- **WHEN** 攻击后场上存活史莱姆 >= 3，`do_pre_enemy_turn_buff` 触发 swarm_call.process_buff()
- **THEN** `Current.swarm_call_pending` SHALL NOT 增加
- **AND** `_turn_process()` 按基础 `slime_create_num` 生成

#### Scenario: Swarm call set_buff immediate pending on purchase
- **WHEN** 玩家购买 swarm_call 时 `all_enemy_array.size() < 3`
- **THEN** `set_buff()` SHALL 立即 `Current.swarm_call_pending += 1`，使下回合 `_turn_process()` 多生成 1 只
- **AND** 同时创建 buff_texture 图标并注册到 `pre_enemy_turn_buff` 时序

#### Scenario: Swarm call pending consumed in _turn_process
- **WHEN** `_turn_process()` 执行且 `Current.swarm_call_pending > 0`
- **THEN** SHALL `Current.slime_create_num += Current.swarm_call_pending`，随后 `Current.swarm_call_pending = 0`
- **AND** `_create_slime()` 按调整后的 `slime_create_num` 生成史莱姆
