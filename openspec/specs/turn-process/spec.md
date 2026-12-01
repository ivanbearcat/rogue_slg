## MODIFIED Requirements

### Requirement: Turn process checks threat slime effects
The `_turn_process` function SHALL call `_process_threat_slime_effects()` after slime generation and before the hero turn begins. This function SHALL iterate all alive slimes, check `threat_type`, and trigger the corresponding debuff effect for each threat slime found.

#### Scenario: Threat slime effects processed each round
- **WHEN** the turn process reaches the hero turn preparation phase
- **THEN** `_process_threat_slime_effects()` SHALL be called
- **AND** for each alive slime with `threat_type != ""`, the corresponding effect SHALL be triggered

#### Scenario: No threat slimes alive
- **WHEN** no slimes with `threat_type != ""` exist
- **THEN** `_process_threat_slime_effects()` SHALL complete without any effects

#### Scenario: Swell slime increases spawn before slime generation
- **WHEN** a swell slime is alive during the enemy turn phase
- **THEN** the spawn count increase SHALL be applied before `_pre_create_slime()` runs
- **AND** the extra slime SHALL be included in the current round's spawn