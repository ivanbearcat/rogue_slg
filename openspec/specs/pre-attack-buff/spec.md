## ADDED Requirements

### Requirement: Pre-attack buff event SHALL be emitted before attack resolves
The `do_pre_attack_buff` event SHALL be emitted via EventBus in `skill_system.gd`'s `skill_attack()` function, before the attack scoring and damage are applied. This enables buffs to modify game state (e.g., adjust scores, apply conditions) prior to the attack resolving. The attack scoring SHALL now include the drop slot dice in the input array, and only dice forming the highest-scoring combination SHALL contribute to the score — all other dice SHALL drop.

#### Scenario: Skill attack triggers pre-attack buff event with drop slot dice included
- **WHEN** `skill_attack()` is called to execute an attack
- **THEN** `EventBus.event_emit("do_pre_attack_buff")` SHALL be called before `Current.total_score` is modified
- **AND** the scoring input SHALL include killed slimes' dice plus the drop slot dice (if any)

#### Scenario: Skill attack resolves with drop slot dice consumed
- **WHEN** `skill_attack()` resolves and the drop slot dice is part of the best combination
- **THEN** the drop slot dice SHALL be consumed (removed from the drop slot)
- **AND** remaining unmatched dice SHALL drop for player selection

#### Scenario: Skill attack resolves with drop slot dice not consumed
- **WHEN** `skill_attack()` resolves and the drop slot dice is NOT part of the best combination
- **THEN** the drop slot dice SHALL become dropped dice along with other unmatched dice
- **AND** player SHALL select one from all dropped dice to keep in the drop slot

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

## REMOVED Requirements

### Requirement: slime_attack_score_increase pre-attack buff注册
**Reason**: slime_attack_score_increase buff已删除，与slime_resonance核心逻辑相同仅系数不同且更弱更贵。保留slime_resonance作为swarm家族"史莱姆数量驱动攻击"的唯一代表。
**Migration**: 使用slime_resonance替代，同为swarm家族pre_attack时序的史莱姆数量驱动攻击buff。

### Requirement: kill_multiplier pre-attack buff注册
**Reason**: kill_multiplier buff已删除，与slime_percent_score_increase代码几乎一模一样（唯一区别是家族归属）。让"击杀驱动倍率"统一归swarm家族的slime_percent_score_increase。
**Migration**: 使用slime_percent_score_increase替代，效果相同（击杀史莱姆全骰型倍率+2%），属于swarm家族。