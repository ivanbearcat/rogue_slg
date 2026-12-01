## MODIFIED Requirements

### Requirement: swarm_heart改为slime_split
原swarm_heart buff SHALL 被替换为slime_split buff，ID为`slime_split`，名称为"史莱姆分裂"，效果为每关史莱姆出生后每个都有15%概率分裂出新史莱姆。

#### Scenario: buff.json中swarm_heart被替换为slime_split
- **WHEN** 读取buff.json配置
- **THEN** 不存在buff_id为"swarm_heart"的条目，存在buff_id为"slime_split"的条目，family为"swarm"，buff_type为"pre_hero_turn_buff"

#### Scenario: 每个史莱姆15%概率分裂
- **WHEN** slime_split的process_buff执行
- **THEN** 遍历Current.all_enemy_array中每个史莱姆，每个独立以15%概率调用game_manager.spawn_slime_at_random_grid(1)生成1个新史莱姆

#### Scenario: 无史莱姆时不分裂
- **WHEN** slime_split的process_buff执行且Current.all_enemy_array为空
- **THEN** 不生成任何史莱姆

#### Scenario: 多个史莱姆独立判定
- **WHEN** 场上有5个史莱姆
- **THEN** 每个史莱姆独立进行15%概率判定，可能生成0~5个新史莱姆

## REMOVED Requirements

### Requirement: swarm_heart原有效果
**Reason**: 效果从数值型得分加成改为机制型史莱姆分裂
**Migration**: 使用slime_split替代，脚本文件从swarm_heart_buff.gd改为slime_split_buff.gd
