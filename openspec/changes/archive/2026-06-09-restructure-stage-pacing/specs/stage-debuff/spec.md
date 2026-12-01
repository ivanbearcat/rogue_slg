## MODIFIED Requirements

### Requirement: Stage debuff application
The system SHALL NOT automatically apply debuffs at specific stage numbers. Instead, debuffs SHALL be applied when elite/boss slimes spawn at those stages. The debuff source is elite/boss slime binding. Elite slimes select 1 random debuff from the `"curse"` severity pool in `debuff.json`. Boss slimes apply debuffs according to `boss_fixed_curses` and `boss_curse_count` configuration in `stage_info.json` (see boss-curse-config spec).

#### Scenario: 精英关(关3)诅咒来自精英史莱姆
- **WHEN** stage 3 begins (stage_type="精英")
- **THEN** an elite slime SHALL spawn and apply 1 random debuff from the curse severity pool
- **AND** the debuff SHALL be registered with ELITE lifecycle type

#### Scenario: BOSS关(关4)诅咒来自BOSS史莱姆
- **WHEN** stage 4 begins (stage_type="BOSS", boss_id="gatekeeper")
- **THEN** a boss slime SHALL spawn and apply 0 fixed + 1 random debuff from the curse severity pool
- **AND** the debuff SHALL be registered with ELITE lifecycle type

#### Scenario: BOSS关(关8)诅咒来自BOSS史莱姆
- **WHEN** stage 8 begins (stage_type="BOSS", boss_id="chameleon")
- **THEN** a boss slime SHALL spawn and apply 0 fixed + 2 random debuffs from the curse severity pool

#### Scenario: BOSS关(关12)诅咒来自BOSS史莱姆
- **WHEN** stage 12 begins (stage_type="BOSS", boss_id="chaos_king")
- **THEN** a boss slime SHALL spawn and apply 1 fixed debuff (attack_score_down) + 2 random debuffs from the curse severity pool
