## ADDED Requirements

### Requirement: Heart-shaped HP bar replaces turn ship
The turn ship progress bar SHALL be hidden. In its place, a heart-shaped HP bar SHALL be displayed. The HP bar SHALL show filled hearts for current HP and empty hearts for missing HP (up to max_hp). The number of hearts SHALL dynamically adjust when max_hp changes.

#### Scenario: Full HP display
- **WHEN** player HP is 5 and max_hp is 5
- **THEN** 5 filled hearts SHALL be displayed

#### Scenario: Partial HP display
- **WHEN** player HP is 3 and max_hp is 5
- **THEN** 3 filled hearts and 2 empty hearts SHALL be displayed

#### Scenario: HP max increases
- **WHEN** max_hp increases from 5 to 6
- **THEN** 6 heart positions SHALL be displayed (filled based on current HP)

#### Scenario: Turn ship hidden
- **WHEN** the HP system is active
- **THEN** the turn ship node SHALL be hidden (visible=false)

### Requirement: Turn count display preserved
The turn count label SHALL remain visible and continue to display the current round number. It SHALL serve as reference information only and SHALL NOT be used as a failure condition.

#### Scenario: Turn count continues to display
- **WHEN** a turn begins
- **THEN** the turn label SHALL display "回合: N" as before

#### Scenario: Turn count beyond 10
- **WHEN** the turn count exceeds 10
- **THEN** the turn label SHALL continue to display the count normally (no special behavior)

### Requirement: HP change visual feedback
When HP changes (deduction or healing), a visual effect SHALL be shown. HP deduction SHALL display a red flash or shake on the heart bar. HP healing SHALL display a green glow on the heart bar.

#### Scenario: HP deduction visual
- **WHEN** player HP is deducted
- **THEN** the heart bar SHALL display a red flash or shake effect

#### Scenario: HP healing visual
- **WHEN** player HP is healed
- **THEN** the heart bar SHALL display a green glow effect
