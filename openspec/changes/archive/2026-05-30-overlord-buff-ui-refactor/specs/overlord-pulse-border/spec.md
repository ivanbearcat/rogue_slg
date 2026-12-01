## ADDED Requirements

### Requirement: Overlord pulse border animation
When a family has ≥4 registered buffs, all buff icons belonging to that family SHALL display a pulsing border animation in the family color. The pulse SHALL cycle the border color's alpha between 0.3 and 1.0 over approximately 1.5 seconds.

#### Scenario: Family reaches 4 buffs
- **WHEN** a 4th buff of the same family is purchased and registered
- **THEN** all 4 (or more) buff icons of that family in buff_container display a pulsing border in the family color
- **AND** the pulse animation starts immediately upon reaching 4

#### Scenario: Family below 4 buffs
- **WHEN** a family has fewer than 4 registered buffs
- **THEN** all buff icons of that family display no border animation (plain state)

#### Scenario: New buff added to already-activated family
- **WHEN** a 5th buff of an already-activated family (≥4) is purchased
- **THEN** the new buff icon also shows the pulsing border animation
- **AND** all existing same-family buff icons continue their pulse animation

### Requirement: Overlord container removal
The overlord_row and overlord_container nodes SHALL be removed from the main scene. Overlord buff scripts SHALL NOT create any TextureRect UI elements. The ×1.5 multiplier logic in BuffSystem remains unchanged.

#### Scenario: Overlord buff activation creates no UI
- **WHEN** an overlord buff is auto-activated (family count reaches 4)
- **THEN** no new TextureRect is added to any container
- **AND** the overlord buff is still registered in BuffSystem for multiplier logic

#### Scenario: overlord_row removed from scene
- **WHEN** the game starts
- **THEN** there is no overlord_row or overlord_container node in the scene tree
- **AND** buff icons are the only UI elements for displaying buff state

### Requirement: Border state synchronization
When a new buff is purchased or an overlord is activated, the border state of all same-family buff icons SHALL be updated to reflect the current family count.

#### Scenario: 3rd buff purchased - borders stay off
- **WHEN** a 3rd buff of family "swarm" is purchased
- **THEN** all 3 swarm buff icons remain without pulse border (3 < 4)

#### Scenario: 4th buff purchased - borders activate
- **WHEN** a 4th buff of family "swarm" is purchased
- **THEN** all 4 swarm buff icons immediately start the pulse border animation in swarm family color (#8BC34A)

### Requirement: Family color mapping for borders
The pulse border SHALL use the family color from the existing FAMILY_COLORS constant in TooltipFormatter:
- swarm: #8BC34A
- coin: #FFD700
- resonance: #42A5F5
- combo: #FF7043
- desperation: #AB47BC
- vitality: #66BB6A

#### Scenario: Swarm family border color
- **WHEN** swarm family is activated (≥4 buffs)
- **THEN** pulse border color is #8BC34A

#### Scenario: Multiple families activated simultaneously
- **WHEN** both swarm and coin families have ≥4 buffs
- **THEN** swarm buffs show #8BC34A pulse border AND coin buffs show #FFD700 pulse border independently
