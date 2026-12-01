## ADDED Requirements

### Requirement: Coin skill usage is free
The system SHALL NOT deduct gold when a coin skill is used. All coin skills in the skill bar are activated without any gold cost.

#### Scenario: Using a skill does not cost gold
- **WHEN** the player activates any coin skill from the skill bar
- **THEN** the player's gold total remains unchanged

### Requirement: Coin skill can be used once per stage
The system SHALL allow each coin skill to be used at most once per stage (across all 10 rounds). After a skill is used, it SHALL be disabled until the next stage's shop phase resets it.

#### Scenario: Skill available at stage start
- **WHEN** a new stage begins and the shop phase ends
- **THEN** all coin skills in the skill bar are enabled and available for use

#### Scenario: Skill disabled after use
- **WHEN** the player uses a coin skill
- **THEN** that specific skill button becomes disabled and cannot be used again in the current stage

#### Scenario: Other skills remain available
- **WHEN** the player uses one coin skill
- **THEN** other coin skills in the skill bar that have not been used this stage remain enabled

#### Scenario: Skills reset at next stage
- **WHEN** a new stage begins (after the shop phase)
- **THEN** all coin skills in the skill bar are re-enabled regardless of whether they were used in the previous stage

### Requirement: Skill bar button state reflects usage
The system SHALL visually indicate whether a coin skill has been used this stage. Used skills SHALL appear disabled/dimmed; unused skills SHALL appear enabled/bright.

#### Scenario: Visual feedback for used skill
- **WHEN** a coin skill has been used this stage
- **THEN** the skill button appears visually disabled (dimmed/grayed out)

#### Scenario: Visual feedback for available skill
- **WHEN** a coin skill has not been used this stage
- **THEN** the skill button appears visually enabled (bright/normal)