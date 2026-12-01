## MODIFIED Requirements

### Requirement: Buff family classification
The buff system SHALL support exactly 7 families: swarm, coin, resonance, desperation, vitality, hunt, swift, evolution. The families "slaughter" and "combo" SHALL NOT exist.

#### Scenario: Former slaughter buffs belong to hunt family
- **WHEN** a buff that previously had family "slaughter" is loaded
- **THEN** its family field SHALL be "hunt" and it SHALL contribute to hunt family count for overlord activation

#### Scenario: Former dual-family buff with slaughter updates
- **WHEN** mass_kill_heal (屠戮盛宴) is loaded
- **THEN** its family field SHALL be "vitality,hunt" and it SHALL contribute to both vitality and hunt family counts

#### Scenario: Hunt overlord activation threshold unchanged
- **WHEN** hunt family count reaches 4 or more
- **THEN** hunt overlord SHALL activate with its existing effect (猎杀系得分额外+15%)

## REMOVED Requirements

### Requirement: Slaughter family and overlord
**Reason**: Slaughter family merged into hunt family; slaughter had insufficient buffs (3) to justify a separate family and its overlord's "movement ramp" mechanic does not fit hunt's theme.
**Migration**: All former slaughter buffs now use family "hunt". The slaughter_ramp variable and increment_slaughter_ramp() method are removed from BuffSystem. The slaughter_overlord_buff.gd script is deleted.

### Requirement: Combo family, combo_surge buff, and combo_overlord
**Reason**: Combo family had only 1 buff (combo_surge) which is insufficient for a standalone family. The combo_overlord was already broken (references non-existent BuffSystem.combo_ramp). Neither was registered in buff.json as a functional overlord.
**Migration**: combo_surge_buff.gd, combo_overlord_buff.gd are deleted. The combo_surge entry is removed from buff.json. No combo mechanics are preserved.
