## ADDED Requirements

### Requirement: drop_slot_consumed_this_turn标记
Current SHALL 维护一个`drop_slot_consumed_this_turn: bool`变量，标记本回合掉落格子骰子是否参与了骰型计分。该变量在回合开始时重置为`false`，在skill_system判定掉落格子骰子参与计分时设为`true`。

#### Scenario: 回合开始时重置
- **WHEN** 新回合开始（game_manager回合初始化流程）
- **THEN** `Current.drop_slot_consumed_this_turn` SHALL 为`false`

#### Scenario: 掉落格子骰子参与计分时设为true
- **WHEN** 攻击时掉落格子骰子被包含在scored_dice（参与骰型计分的骰子）中
- **THEN** `Current.drop_slot_consumed_this_turn` SHALL 被设为`true`

#### Scenario: 掉落格子骰子未参与计分时保持false
- **WHEN** 攻击时掉落格子骰子未被包含在scored_dice中（进入了dropped_dice）
- **THEN** `Current.drop_slot_consumed_this_turn` SHALL 保持为`false`

#### Scenario: 本回合无掉落格子骰子时保持false
- **WHEN** 攻击时`Current.drop_slot_dice`为`null`
- **THEN** `Current.drop_slot_consumed_this_turn` SHALL 保持为`false`

#### Scenario: 连击场景下标记正确保持
- **WHEN** 同一回合内进行多次攻击，第一次攻击消耗了掉落格子骰子
- **THEN** `Current.drop_slot_consumed_this_turn` SHALL 在第二次攻击前仍为`true`
- **AND** 标记仅在回合切换时重置，不在攻击之间重置
