## ADDED Requirements

### Requirement: 史莱姆同时移动
当 `slime_move_ai()` 或 `_move_elite_boss_slimes()` 触发史莱姆移动时，所有史莱姆 SHALL 同时开始向各自目标位置移动，而非逐个等待完成后再移动下一个。

#### Scenario: 史莱姆迁徙 debuff 触发移动
- **WHEN** 史莱姆迁徙 debuff 的 `process_buff()` 调用 `slime_move_ai()`
- **THEN** 所有可移动的史莱姆 SHALL 在同一帧内设置 `target_position`，然后统一等待所有史莱姆到达目标位置

#### Scenario: 精英/BOSS史莱姆每回合移动
- **WHEN** `_move_elite_boss_slimes()` 在回合处理中被调用
- **THEN** 所有精英和BOSS史莱姆 SHALL 在同一帧内设置 `target_position`，然后统一等待所有史莱姆到达目标位置

### Requirement: 同时移动时的目标冲突检测
当多个史莱姆同时移动时，系统 SHALL 防止两个史莱姆移动到同一个格子。

#### Scenario: 两个史莱姆目标冲突
- **WHEN** 史莱姆A和史莱姆B的可移动格子中都包含格子X
- **THEN** 只有先计算的史莱姆（按数组顺序）SHALL 移动到格子X，后计算的史莱姆 SHALL 从剩余可移动格子中重新选择

#### Scenario: 史莱姆目标与英雄位置冲突
- **WHEN** 史莱姆的可移动格子包含英雄所在位置
- **THEN** 该格子 SHALL 被排除在可移动范围之外
