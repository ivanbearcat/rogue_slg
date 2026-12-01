## MODIFIED Requirements

### Requirement: Turn button SHALL always be re-enabled after turn processing completes
The turn button SHALL be re-enabled at the end of every turn processing cycle, regardless of whether the processing completed normally or encountered an issue. The button MUST NOT remain permanently disabled. This requirement now also covers the `skill_attack()` code path in addition to `_on_turn_button_pressed`.

#### Scenario: Turn processing completes normally
- **WHEN** `_on_turn_button_pressed` finishes processing the turn
- **THEN** the turn button SHALL be re-enabled before the next hero turn begins

#### Scenario: Turn processing encounters an error mid-flow
- **WHEN** an await in `_on_turn_button_pressed` fails or the function exits early
- **THEN** the turn button SHALL still be re-enabled via a safety recovery mechanism

#### Scenario: Skill attack completes normally
- **WHEN** `skill_attack()` finishes executing the attack flow
- **THEN** the turn button SHALL be re-enabled before the next hero turn begins

#### Scenario: Skill attack encounters an interruption
- **WHEN** an await in `skill_attack()` fails or the function exits early
- **THEN** the turn button SHALL still be re-enabled via a defensive re-enable at the end of the function

### Requirement: Turn button SHALL be re-enabled at the start of each hero turn
As a safety net, `_pre_hero_turn_begin` SHALL ensure the turn button is enabled when a new hero turn starts.

#### Scenario: Hero turn begins after enemy turn
- **WHEN** `_pre_hero_turn_begin` is called to start a new hero turn
- **THEN** the turn button SHALL be enabled regardless of its previous state