## ADDED Requirements

### Requirement: Shop draws one unowned coin skill per stage
The system SHALL display exactly one random coin skill in the shop's skill row each stage. The skill SHALL be randomly selected from the coin skill pool (`coin_skill.json`) excluding every skill the player currently holds in the skill bar. Skills not currently held MAY reappear in future stages' shop skill rows.

#### Scenario: Shop shows one skill at stage start
- **WHEN** the shop UI opens after clearing a stage
- **THEN** the skill row displays exactly 1 random coin skill with its icon, tooltip, and shop price

#### Scenario: Owned skills are excluded from the draw
- **WHEN** the shop selects the coin skill to display
- **THEN** no skill currently held in the player's skill bar can be selected, so the player can never buy a second copy of a skill they already own

#### Scenario: Unowned skills may reappear
- **WHEN** a skill was displayed or purchased in an earlier stage but is not currently held (never bought, or bought and later replaced)
- **THEN** it can be selected again for a future stage's shop skill row

#### Scenario: Selection pool never runs dry
- **WHEN** the shop selects a coin skill at any stage of a run
- **THEN** at least one unowned skill is available for selection

## REMOVED Requirements

### Requirement: Shop displays one random coin skill per stage
**Reason**: 抽选规则从"全量池、上架可重复"改为"按持有过滤"：已持有技能不再上架，未持有技能可重复上架。原要求整体废弃（含"上架即占坑、池不耗尽可重复"语义），以新要求取代。
**Migration**: 由 ADDED 的 "Shop draws one unowned coin skill per stage" 取代；购买、替换、每关刷新三方要求不受影响。
