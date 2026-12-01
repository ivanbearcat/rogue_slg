## ADDED Requirements

### Requirement: Shop displays one random coin skill per stage
The system SHALL display exactly one random coin skill in the shop's skill row each stage. The skill SHALL be randomly selected from the full coin skill pool (`coin_skill.json`), without removing it from the pool for future stages.

#### Scenario: Shop shows one skill at stage start
- **WHEN** the shop UI opens after clearing a stage
- **THEN** the skill row displays exactly 1 random coin skill with its icon, tooltip, and shop price

#### Scenario: Skill pool is not depleted after selection
- **WHEN** a skill is randomly selected for the shop
- **THEN** the same skill can appear again in future stages' shop skill rows

### Requirement: Player can purchase coin skill with gold
The system SHALL allow the player to purchase the displayed shop skill by spending gold equal to the skill's `coin_skill_shop_cost`. The purchase price SHALL be twice the skill's original `coin_skill_cost`.

#### Scenario: Successful purchase with enough gold
- **WHEN** the player clicks the shop skill and has gold >= coin_skill_shop_cost
- **THEN** the player's gold is reduced by coin_skill_shop_cost, and the skill is added to the skill bar

#### Scenario: Cannot purchase without enough gold
- **WHEN** the player clicks the shop skill and has gold < coin_skill_shop_cost
- **THEN** the purchase is blocked and the button is disabled

### Requirement: Skill bar supports replacement when full
The system SHALL allow the player to purchase a new skill when the skill bar already has 3 skills. The player MUST choose which existing skill to replace, or cancel the purchase.

#### Scenario: Skill bar not full — direct add
- **WHEN** the player purchases a skill and the skill bar has 0-2 skills
- **THEN** the new skill is added to the next empty slot without any replacement prompt

#### Scenario: Skill bar full — replacement prompt
- **WHEN** the player purchases a skill and the skill bar already has 3 skills
- **THEN** a replacement selection UI appears showing the 3 existing skills and a cancel option

#### Scenario: Player selects skill to replace
- **WHEN** the player selects an existing skill in the replacement UI
- **THEN** the selected skill is removed from the skill bar, the new skill takes its slot position, and the replacement UI closes

#### Scenario: Player cancels replacement
- **WHEN** the player clicks cancel in the replacement UI
- **THEN** no skill is replaced, the purchase is cancelled, gold is not spent, and the replacement UI closes

### Requirement: Shop skill refreshes each stage
The system SHALL refresh the shop skill row with a new random skill each time the shop opens (each stage). The previous unpurchased skill is discarded.

#### Scenario: New skill appears each stage
- **WHEN** a new stage's shop opens
- **THEN** a new random skill is displayed, different from the previous stage's shop skill (unless randomly the same)