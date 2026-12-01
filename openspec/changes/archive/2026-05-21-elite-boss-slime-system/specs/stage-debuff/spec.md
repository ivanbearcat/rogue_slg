## MODIFIED Requirements

### Requirement: Stage debuff application
The system SHALL NOT automatically apply debuffs at the start of stages 3, 6, 9, and 12. Instead, debuffs SHALL be applied when elite/boss slimes spawn at those stages. The debuff source changes from stage-level auto-application to elite/boss slime binding.

#### Scenario: Stage 3 debuff comes from elite slime
- **WHEN** stage 3 begins
- **THEN** an elite slime SHALL spawn and apply 1 random curse debuff
- **AND** the debuff SHALL be registered with ELITE lifecycle type (not STAGE)

#### Scenario: Stage 12 debuff comes from boss slime
- **WHEN** stage 12 begins
- **THEN** a boss slime SHALL spawn and apply 1 random boss debuff
- **AND** the debuff SHALL be registered with ELITE lifecycle type (not STAGE)

## ADDED Requirements

### Requirement: Curse debuff pool in debuff.json
The system SHALL support curse debuffs within debuff.json identified by `"is_curse_debuff": true`. Elite slimes SHALL randomly select debuffs from entries marked with this flag. The 4 debuffs from curse_debuff.json (current_score_down, target_score_up, move_down, dice_decay) SHALL be merged into debuff.json with this flag.

#### Scenario: Elite slime selects from curse debuff pool
- **WHEN** an elite slime spawns and needs to apply a debuff
- **THEN** it SHALL randomly select from debuff.json entries where `is_curse_debuff` is true

### Requirement: ELITE lifecycle type in BuffSystem
The system SHALL support a new buff lifecycle type ELITE in BuffSystem. ELITE buffs SHALL be cleared when the associated elite/boss slime is killed, AND also cleared on stage transition (as a safety fallback).

#### Scenario: ELITE debuff cleared on elite slime kill
- **WHEN** an elite slime is killed
- **THEN** all buffs with ELITE lifecycle type SHALL be cleared

#### Scenario: ELITE debuff cleared on stage transition
- **WHEN** a stage transition occurs
- **THEN** all buffs with ELITE lifecycle type SHALL be cleared (safety fallback)

### Requirement: Stage type simplified to normal and boss
The system SHALL only use "普通" (normal) and "BOSS" stage types in stage_info.json. The "精英" (elite) stage type SHALL be removed. Stages 3, 6, and 9 SHALL have stage_type "普通" but still spawn elite slimes.

#### Scenario: Stage 3 type is normal
- **WHEN** stage 3 is loaded
- **THEN** stage_type SHALL be "普通" in stage_info.json
- **AND** an elite slime SHALL still spawn at the start of the stage
