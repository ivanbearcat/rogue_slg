## MODIFIED Requirements

### Requirement: Stage debuff application
The system SHALL NOT automatically apply debuffs at the start of stages 3, 6, 9, and 12. Instead, debuffs SHALL be applied when elite/boss slimes spawn at those stages. The debuff source changes from stage-level auto-application to elite/boss slime binding. Elite slimes select from the `"curse"` severity pool in `debuff.json`. Boss slimes select 1-2 debuffs from the `"curse"` severity pool in `debuff.json`.

#### Scenario: Stage 3 debuff comes from elite slime
- **WHEN** stage 3 begins
- **THEN** an elite slime SHALL spawn and apply 1 random debuff from the curse severity pool
- **AND** the debuff SHALL be registered with ELITE lifecycle type (not STAGE)

#### Scenario: Stage 12 debuff comes from boss slime
- **WHEN** stage 12 begins
- **THEN** a boss slime SHALL spawn and apply 1-2 random debuffs from the curse severity pool
- **AND** each debuff SHALL be registered with ELITE lifecycle type (not STAGE)

### Requirement: Curse debuff pool in debuff.json
The system SHALL support curse debuffs within `debuff.json` identified by `"severity": "curse"`. Elite slimes SHALL randomly select debuffs from entries with this severity value. The separate `boss_debuff.json` file SHALL be deleted and its entries merged into `debuff.json` with `"severity": "curse"`.

#### Scenario: Elite slime selects from curse severity pool
- **WHEN** an elite slime spawns and needs to apply a debuff
- **THEN** it SHALL randomly select from `debuff.json` entries where `severity` is `"curse"`

#### Scenario: Boss slime selects from curse severity pool
- **WHEN** a boss slime spawns and needs to apply debuffs
- **THEN** it SHALL randomly select 1-2 debuffs from `debuff.json` entries where `severity` is `"curse"`
- **AND** it SHALL NOT use `boss_debuff_ids` from stage config

## REMOVED Requirements

### Requirement: ELITE lifecycle type in BuffSystem
**Reason**: The ELITE lifecycle type already exists in BuffSystem. This spec change only modifies how debuffs are selected for elite/boss slimes (from severity pool instead of hardcoded IDs). The ELITE type itself is not changing.
**Migration**: No migration needed - ELITE type remains unchanged.
