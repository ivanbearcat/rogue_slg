## MODIFIED Requirements

### Requirement: Slime spawn logic supports threat slime insertion
The `_pre_create_slime` and `_create_slime` functions SHALL support threat slime conversion on round 3. After normal slime generation and spawn on round 3, the system SHALL call `_spawn_threat_slime()` to convert 1 normal slime into a threat slime.

#### Scenario: Round 3 triggers threat slime conversion
- **WHEN** `Current.count_round` is 3 and normal slimes have been spawned
- **THEN** `_spawn_threat_slime()` SHALL be called after `_create_slime()` completes
- **AND** 1 normal slime SHALL be converted to a random threat type

#### Scenario: Non-round-3 does not trigger threat conversion
- **WHEN** `Current.count_round` is not 3
- **THEN** `_spawn_threat_slime()` SHALL NOT be called
- **AND** all slimes SHALL spawn as normal (energy slimes are still generated via `_create_power_slime()`)