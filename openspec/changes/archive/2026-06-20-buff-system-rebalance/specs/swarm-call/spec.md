## ADDED Requirements

### Requirement: swarm_call buff registration
系统 SHALL 在buff.json中注册ID为`swarm_call`、名称为"潮涌呼唤"的潮涌系buff，时序为pre_hero_turn，family为"swarm"。

#### Scenario: buff.json中存在swarm_call条目
- **WHEN** 读取buff.json配置
- **THEN** 存在buff_id为"swarm_call"的条目，family为"swarm"，buff_type为"pre_hero_turn_buff"

### Requirement: swarm_call效果触发
swarm_call的process_buff() SHALL 检查当前场上史莱姆数量，当数量<3时，设置下回合多生成1个史莱姆的标记。

#### Scenario: 史莱姆数量小于3时触发
- **WHEN** process_buff执行且Current.all_enemy_array.size() < 3
- **THEN** Current.swarm_call_pending增加1

#### Scenario: 史莱姆数量大于等于3时不触发
- **WHEN** process_buff执行且Current.all_enemy_array.size() >= 3
- **THEN** Current.swarm_call_pending不变

### Requirement: swarm_call标记消耗
游戏史莱姆生成流程 SHALL 读取Current.swarm_call_pending值，额外生成对应数量的史莱姆，并将标记重置为0。

#### Scenario: 标记为1时额外生成1个史莱姆
- **WHEN** 史莱姆生成流程执行且Current.swarm_call_pending为1
- **THEN** 额外生成1个史莱姆，Current.swarm_call_pending重置为0
