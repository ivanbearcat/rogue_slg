## Purpose

��Ⱥ�ٻ�buffע����Ч��
## Requirements
### Requirement: swarm_call buff registration
系统 SHALL 在buff.json中注册ID为`swarm_call`、名称为"潮涌呼唤"的潮涌系buff，时序为pre_hero_turn，family�?swarm"�?
#### Scenario: buff.json中存在swarm_call条目
- **WHEN** 读取buff.json配置
- **THEN** 存在buff_id�?swarm_call"的条目，family�?swarm"，buff_type�?pre_hero_turn_buff"

### Requirement: swarm_call效果触发
swarm_call的process_buff() SHALL 检查当前场上史莱姆数量，当数量<3时，设置下回合多生成1个史莱姆的标记�?
#### Scenario: 史莱姆数量小�?时触�?- **WHEN** process_buff执行且Current.all_enemy_array.size() < 3
- **THEN** Current.swarm_call_pending增加1

#### Scenario: 史莱姆数量大于等�?时不触发
- **WHEN** process_buff执行且Current.all_enemy_array.size() >= 3
- **THEN** Current.swarm_call_pending不变

### Requirement: swarm_call标记消�?游戏史莱姆生成流�?SHALL 读取Current.swarm_call_pending值，额外生成对应数量的史莱姆，并将标记重置为0�?
#### Scenario: 标记�?时额外生�?个史莱姆
- **WHEN** 史莱姆生成流程执行且Current.swarm_call_pending�?
- **THEN** 额外生成1个史莱姆，Current.swarm_call_pending重置�?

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

