## MODIFIED Requirements

### Requirement: Undo move restores hero position

当撤回移动按钮按下时，系统 SHALL 恢复**移动开始前记录的全量位置快照**——包含英雄以及全部在场史莱姆的位置与世界坐标——而非仅恢复英雄自身，以此杜绝"移动史莱姆"类技能把史莱姆移入英雄原位后回退造成的重叠。恢复后 SHALL 重新计算不可移动地块（`reset_astar_solid()`），并清空快照。

#### Scenario: Successful undo move

- **WHEN** the undo move button is pressed AND `Current.is_moved == true` AND `Current.is_attacked == false` AND `Current.turn == "hero_turn"`
- **THEN** the hero's position, grid index, and **all slimes'** positions and grid indexes SHALL be restored to the values recorded at move start
- **AND** `Current.is_moved` SHALL be set to `false`
- **AND** the hero's state machine SHALL transition to "idle"
- **AND** the A* solid grid SHALL be recomputed
- **AND** the snapshot SHALL be cleared so a stale snapshot cannot be reapplied

#### Scenario: Undo after slime displacement skill does not overlap

- **WHEN** the hero moved, then a skill displaced a slime onto the hero's pre-move cell, and the undo move button is pressed
- **THEN** both the hero and the displaced slime SHALL return to their respective recorded positions
- **AND** no hero-slime overlap SHALL occur

#### Scenario: 快照仅覆盖本回合状态清理，不影响其他回合状态

- **WHEN** 回退执行完成
- **THEN** 经济/得分相关状态 SHALL 维持现有回退语义（回滚 `pre_move_total_score`）
- **AND** 是否因移动产生的 buff 触发回退 SHALL 保持现有实现行为不变
