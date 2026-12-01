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

## ADDED Requirements

### Requirement: Hero turn allows undo move before attack
During the hero turn, after a move is completed and before an attack is initiated, the player SHALL be able to undo the move via the undo move button.

#### Scenario: Undo move available in move-to-attack gap
- **WHEN** the hero has completed movement (`is_moved == true`) and has not yet attacked (`is_attacked == false`)
- **THEN** the undo move button SHALL be the only additional action available alongside skill selection and turn end

#### Scenario: Undo move not available after skill attack
- **WHEN** the player has initiated a skill attack
- **THEN** the undo move button SHALL be disabled and the move SHALL be irreversible
