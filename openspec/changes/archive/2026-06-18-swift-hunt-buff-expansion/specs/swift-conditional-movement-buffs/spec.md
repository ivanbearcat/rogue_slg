## ADDED Requirements

### Requirement: swift_streak 连击条件移动力
swift_streak（疾风连击）SHALL 在 pre_hero_turn 时检查 Current.consecutive_score_turns >= 2，满足则 hero_movement += 1，不满足则回退。buff_id 为 "swift_streak"，buff_name 为 "疾风连击"，family 为 "swift"，buff_price 为 7，稀有度 rare，tags 为 ["on_spawn", "movement", "threshold", "aggression", "rare"]。

#### Scenario: 连续2回合得分触发移动力加成
- **WHEN** consecutive_score_turns 为 2，pre_hero_turn 触发
- **THEN** hero_movement 增加 1

#### Scenario: 连击中断移动力回退
- **WHEN** swift_streak 已激活（_move_granted=true），但 consecutive_score_turns 降为 0
- **THEN** hero_movement 减少 1，_move_granted 重置为 false

#### Scenario: 首回合不触发
- **WHEN** 游戏开始首回合，consecutive_score_turns 为 0
- **THEN** hero_movement 不变

### Requirement: phantom_dash 史莱姆数量条件移动力
phantom_dash（残影疾步）SHALL 在 pre_hero_turn 时检查 Current.all_enemy_array.size() >= 5，满足则 hero_movement += 1，不满足则回退。buff_id 为 "phantom_dash"，buff_name 为 "残影疾步"，family 为 "swift"，buff_price 为 5，稀有度 common，tags 为 ["on_spawn", "movement", "threshold", "aggression", "common"]。

#### Scenario: 场上5只史莱姆触发
- **WHEN** all_enemy_array.size() 为 5，pre_hero_turn 触发
- **THEN** hero_movement 增加 1

#### Scenario: 史莱姆被杀到4只回退
- **WHEN** phantom_dash 已激活，场上史莱姆减少到 4 只
- **THEN** hero_movement 减少 1

### Requirement: vigor_sprint 血量条件移动力
vigor_sprint（旺盛疾跑）SHALL 在 pre_hero_turn 时检查 Current.player_hp / Current.max_hp >= 0.8，满足则 hero_movement += 1，不满足则回退。buff_id 为 "vigor_sprint"，buff_name 为 "旺盛疾跑"，family 为 "swift"，buff_price 为 5，稀有度 common，tags 为 ["on_spawn", "hp", "threshold", "aggression", "common"]。

#### Scenario: 满血5/5触发
- **WHEN** player_hp 为 5，max_hp 为 5，比例 1.0 >= 0.8
- **THEN** hero_movement 增加 1

#### Scenario: 4/5血触发
- **WHEN** player_hp 为 4，max_hp 为 5，比例 0.8 >= 0.8
- **THEN** hero_movement 增加 1

#### Scenario: 3/5血不触发
- **WHEN** player_hp 为 3，max_hp 为 5，比例 0.6 < 0.8
- **THEN** hero_movement 不变

#### Scenario: 血量掉到阈值以下回退
- **WHEN** vigor_sprint 已激活，player_hp 从 4 降到 3
- **THEN** hero_movement 减少 1

### Requirement: hero_rush 精英/BOSS条件移动力
hero_rush（英雄冲锋）SHALL 在 pre_hero_turn 时检查场上是否存在精英或 BOSS 史莱姆（Current.elite_slime_array.size() > 0 OR Current.boss_slime_array.size() > 0），满足则 hero_movement += 1，不满足则回退。buff_id 为 "hero_rush"，buff_name 为 "英雄冲锋"，family 为 "swift"，buff_price 为 5，稀有度 common，tags 为 ["on_spawn", "slime_count", "threshold", "aggression", "common"]。

#### Scenario: 精英在场触发
- **WHEN** elite_slime_array.size() > 0，pre_hero_turn 触发
- **THEN** hero_movement 增加 1

#### Scenario: BOSS在场触发
- **WHEN** boss_slime_array.size() > 0，pre_hero_turn 触发
- **THEN** hero_movement 增加 1

#### Scenario: 精英被击杀后回退
- **WHEN** hero_rush 已激活，精英/BOSS 全部被击杀
- **THEN** hero_movement 减少 1

#### Scenario: 无精英无BOSS不触发
- **WHEN** elite_slime_array 为空且 boss_slime_array 为空
- **THEN** hero_movement 不变

### Requirement: 条件移动力 buff 的 clear_buff 清理
所有条件移动力 buff（swift_streak、phantom_dash、vigor_sprint、hero_rush）SHALL 在 clear_buff 时检查 _move_granted 标记，若为 true 则 hero_movement -= 1 并重置标记，防止移动力泄漏。

#### Scenario: buff 被移除时移动力回退
- **WHEN** swift_streak 的 _move_granted 为 true 时调用 clear_buff
- **THEN** hero_movement 减少 1，_move_granted 重置为 false

#### Scenario: buff 被移除时未激活不影响
- **WHEN** swift_streak 的 _move_granted 为 false 时调用 clear_buff
- **THEN** hero_movement 不变
