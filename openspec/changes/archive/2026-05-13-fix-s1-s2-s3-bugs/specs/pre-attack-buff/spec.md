## ADDED Requirements

### Requirement: Pre-attack buff event SHALL be emitted before attack resolves
The `do_pre_attack_buff` event SHALL be emitted via EventBus in `skill_system.gd`'s `skill_attack()` function, before the attack scoring and damage are applied. This enables buffs to modify game state (e.g., adjust scores, apply conditions) prior to the attack resolving.

#### Scenario: Skill attack triggers pre-attack buff event
- **WHEN** `skill_attack()` is called to execute an attack
- **THEN** `EventBus.event_emit("do_pre_attack_buff")` SHALL be called before `Current.total_score` is modified

### Requirement: BuffSystem SHALL process pre-attack buffs with ONCE/STAGE/ALWAYS lifecycle
`BuffSystem` SHALL implement `set_pre_attack_buff()` and `do_pre_attack_buff()` following the same pattern as `set_post_attack_buff()` / `do_post_attack_buff()`. Pre-attack buffs SHALL be stored in `pre_attack_buff_once`, `pre_attack_buff_stage`, and `pre_attack_buff_always` arrays and processed accordingly.

#### Scenario: Registering a pre-attack buff
- **WHEN** `set_pre_attack_buff(buff, type)` is called with a buff object and a buff_type
- **THEN** the buff's `set_buff()` SHALL be called, and the buff SHALL be appended to the corresponding array (once/stage/always)

#### Scenario: Processing pre-attack ONCE buffs
- **WHEN** `do_pre_attack_buff()` is called
- **THEN** each buff in `pre_attack_buff_once` SHALL have `process_buff()` awaited, then `clear_buff()` called, then removed from the array

#### Scenario: Processing pre-attack STAGE buffs
- **WHEN** `do_pre_attack_buff()` is called
- **THEN** each buff in `pre_attack_buff_stage` SHALL have `process_buff()` awaited (but NOT cleared — they persist until stage ends)

#### Scenario: Processing pre-attack ALWAYS buffs
- **WHEN** `do_pre_attack_buff()` is called
- **THEN** each buff in `pre_attack_buff_always` SHALL have `process_buff()` awaited (but NOT cleared — they persist forever)

### Requirement: Pre-attack STAGE buffs SHALL be cleared on stage transition
When `clear_stage_buff()` is called, all buffs in `pre_attack_buff_stage` SHALL have `clear_buff()` called and the array SHALL be emptied.

#### Scenario: Clearing stage buffs on stage transition
- **WHEN** `clear_stage_buff()` is called
- **THEN** each buff in `pre_attack_buff_stage` SHALL have `clear_buff()` called, and `pre_attack_buff_stage` SHALL be cleared
