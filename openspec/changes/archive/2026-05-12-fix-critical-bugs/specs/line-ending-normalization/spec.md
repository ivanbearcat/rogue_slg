## MODIFIED Requirements

### Requirement: Score and percent variables SHALL use internal storage instead of Label text
All score variables (`one_score`, `two_score`, `three_score`, `four_score`, `five_score`, `six_score`, `base_score`) and percent variables (`none_percent`, `duizi_percent`, `shunzi_percent`, `tongse_percent`, `tongdui_percent`, `tongshun_percent`) in `current.gd` SHALL store their values in internal variables (prefixed with `_`), not in Label.text. The setter SHALL update both the internal variable and the Label. The getter SHALL return the internal variable value, NOT parse Label.text.

#### Scenario: Score value is set and read during normal gameplay
- **WHEN** `Current.one_score` is set to 10
- **THEN** the internal `_one_score` variable SHALL be 10, the Label SHALL display "10", and `Current.one_score` SHALL return 10

#### Scenario: Score value is read while Label animation is in progress
- **WHEN** a Label animation (e.g., `label_num_rolling_effect`) is temporarily changing the displayed text
- **THEN** `Current.one_score` SHALL still return the correct value from the internal variable, NOT the intermediate animation text

#### Scenario: Percent value is set and read
- **WHEN** `Current.none_percent` is set to 50
- **THEN** the internal `_none_percent` variable SHALL be 50, the Label SHALL display "50%", and `Current.none_percent` SHALL return 50

## ADDED Requirements

### Requirement: move_state_hero getter SHALL return the hero in move state
The `move_state_hero` getter in `current.gd` SHALL return the hero whose state machine is in "move" state, not the currently hovered hero.

#### Scenario: A hero is in move state
- **WHEN** a hero's state machine is in "move" state
- **THEN** `Current.move_state_hero` SHALL return that hero

#### Scenario: No hero is in move state
- **WHEN** no hero's state machine is in "move" state
- **THEN** `Current.move_state_hero` SHALL return null
