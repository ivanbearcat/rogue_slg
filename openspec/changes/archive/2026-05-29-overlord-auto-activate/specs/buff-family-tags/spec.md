## ADDED Requirements

### Requirement: auto_activate flag in buff data
buff.json中标记为自动激活的BUFF条目 SHALL 声明`"auto_activate": true`字段。该字段标识BUFF不通过商店购买，而是由系统条件触发自动注册。

#### Scenario: Overlord buff has auto_activate
- **WHEN** 从buff.json加载swarm_overlord条目
- **THEN** 该条目 SHALL 包含`"auto_activate": true`

#### Scenario: Normal buff no auto_activate
- **WHEN** 从buff.json加载非领主BUFF条目（如slime_plus_one）
- **THEN** 该条目 SHALL NOT 包含`auto_activate`字段，或其值为false

### Requirement: auto_activate buffs excluded from buff_price
标记为`auto_activate: true`的BUFF条目 SHALL NOT 包含`buff_price`字段，因为它们不通过商店出售。

#### Scenario: Overlord no buff_price
- **WHEN** 从buff.json加载auto_activate为true的条目
- **THEN** 该条目 SHALL NOT 包含`buff_price`键