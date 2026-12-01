## ADDED Requirements

### Requirement: drop_hunter触发条件改为消耗掉落格子骰子
drop_hunter buff SHALL在`post_attack`时序触发，条件为`Current.drop_slot_consumed_this_turn == true`（即本回合掉落格子骰子参与了骰型计分）。触发后以本次得分为基础额外增加20%倍率的分数。buff的family保持为"hunt"，tags更新为`["on_attack", "drop_slot", "threshold", "aggression", "common"]`。

#### Scenario: 掉落格子骰子参与计分时触发
- **WHEN** 攻击后掉落格子骰子参与了骰型计分（`Current.drop_slot_consumed_this_turn == true`）
- **THEN** drop_hunter SHALL 以`Current.once_total_score`为基础增加20%分数
- **AND** `Current.total_score` SHALL 增加 `int(once_total_score * 0.20)`

#### Scenario: 掉落格子骰子未参与计分时不触发
- **WHEN** 攻击后掉落格子骰子未参与骰型计分（进入了dropped_dice）
- **THEN** drop_hunter SHALL 不触发，不增加分数

#### Scenario: 本回合无掉落格子骰子时不触发
- **WHEN** 攻击时掉落格子为空（`Current.drop_slot_dice == null`）
- **THEN** drop_hunter SHALL 不触发，不增加分数

#### Scenario: 时序为post_attack
- **WHEN** drop_hunter从buff.json加载
- **THEN** `buff_type` SHALL 为`"post_attack_buff"`

## MODIFIED Requirements

### Requirement: Drop slot dice SHALL participate in next attack scoring
When the player attacks, the drop slot dice SHALL be included in the dice array passed to the scoring algorithm, alongside the killed slimes' dice. The drop slot dice is consumed (removed from the slot) only if it becomes part of a scoring combination. If it is not part of any combination, it becomes dropped dice as per the drop rules. 当掉落格子骰子参与骰型计分时，skill_system SHALL 将`Current.drop_slot_consumed_this_turn`设为`true`。

#### Scenario: Drop slot dice helps form a better combination
- **WHEN** drop slot contains 🔴3 and player kills [🔴5, 🔵2]
- **THEN** the scoring algorithm SHALL receive [🔴3, 🔴5, 🔵2] as input
- **AND** the same-color combination (🔴3, 🔴5) SHALL be scored
- **AND** 🔴3 is consumed from the drop slot, 🔵2 becomes dropped dice
- **AND** `Current.drop_slot_consumed_this_turn` SHALL be set to `true`

#### Scenario: Drop slot dice does not help
- **WHEN** drop slot contains 🔴3 and player kills [🟢5, 🔵6], and 🔴3 is not part of the best combination
- **THEN** 🔴3 SHALL become dropped dice along with any other unmatched dice
- **AND** `Current.drop_slot_consumed_this_turn` SHALL remain `false`
- **AND** player SHALL choose from all dropped dice (including 🔴3) what to keep
