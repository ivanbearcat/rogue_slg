## ADDED Requirements

### Requirement: fragile debuff SHALL reduce defense by 1 every round
The `fragile_buff.gd` SHALL reduce `Current.player_defense` by 1 every round (not every 2 rounds). The tooltip says "每回合防御-1（最低0）", so the code MUST match this.

#### Scenario: Fragile reduces defense each round
- **WHEN** fragile_buff.process_buff() is called on round 1
- **THEN** Current.player_defense decreases by 1 (from its pre-fragile value)

#### Scenario: Fragile defense does not go below 0
- **WHEN** Current.player_defense is 0 and fragile_buff.process_buff() runs
- **THEN** Current.player_defense remains 0

#### Scenario: Fragile defense restored on clear
- **WHEN** fragile_buff.clear_buff() is called
- **THEN** Current.player_defense is restored to the value before fragile was applied

### Requirement: attack_score_down debuff SHALL reduce score by 20%
The `attack_score_down_buff.gd` SHALL reduce `Current.total_score` by 20% (not 15%). The tooltip says "每次攻击的得分-20%".

#### Scenario: Attack score down reduces by 20%
- **WHEN** attack_score_down_buff.process_buff() runs with Current.total_score = 100
- **THEN** Current.total_score becomes 80 (reduced by 20, which is 20% of 100)

### Requirement: swarm_heart SHALL spawn extra slimes not give score
The `swarm_heart_buff.gd` SHALL spawn extra slimes when the player has 3+ slimes (1 extra per 3 slimes), not give a score bonus. The tooltip says "每有3个存活史莱姆额外生成1个".

#### Scenario: Swarm heart spawns slime with 3 slimes
- **WHEN** swarm_heart processes with 3 alive slimes
- **THEN** 1 extra slime is spawned

#### Scenario: Swarm heart spawns slime with 6 slimes
- **WHEN** swarm_heart processes with 6 alive slimes
- **THEN** 2 extra slimes are spawned

#### Scenario: Swarm heart does nothing with fewer than 3 slimes
- **WHEN** swarm_heart processes with 2 alive slimes
- **THEN** no extra slimes are spawned

### Requirement: turn_plus_one_buff SHALL skip HP damage on first round of each stage
The `turn_plus_one_buff.gd` SHALL set `Current.skip_hp_damage_this_turn = true` on round 1 of each stage, and reset after the round. The current implementation resets `_is_used` immediately in the same call, making it only work once ever.

#### Scenario: First round of stage 1 skips HP damage
- **WHEN** turn_plus_one processes on round 1, stage 1
- **THEN** Current.skip_hp_damage_this_turn is set to true

#### Scenario: First round of stage 2 also skips HP damage
- **WHEN** turn_plus_one processes on round 1, stage 2 (after stage clear)
- **THEN** Current.skip_hp_damage_this_turn is set to true (buff works again in new stage)

#### Scenario: Round 2 does not skip HP damage
- **WHEN** turn_plus_one processes on round 2
- **THEN** Current.skip_hp_damage_this_turn remains false

### Requirement: tax_collector_buff SHALL only trigger after purchasing a buff
The `tax_collector_buff.gd` SHALL NOT trigger on the first attack after being purchased if no new buff was bought. `_just_bought` MUST start as `false` and be set to `true` only when a buff is actually purchased.

#### Scenario: Tax collector does not trigger on first attack without purchase
- **WHEN** tax_collector is purchased and the player attacks without buying another buff
- **THEN** no bonus score is added

#### Scenario: Tax collector triggers after purchasing a buff
- **WHEN** tax_collector is purchased, player buys another buff, then attacks
- **THEN** 25% bonus score is added

### Requirement: movement_plus_one_buff SHALL restore movement on clear
The `movement_plus_one_buff.gd` SHALL subtract 1 from `Current.hero.hero_movement` in `clear_buff()`, restoring the movement to its pre-buff value.

#### Scenario: Movement restored on clear
- **WHEN** movement_plus_one_buff.clear_buff() is called
- **THEN** Current.hero.hero_movement decreases by 1

### Requirement: iron_wall_buff SHALL restore defense on clear
The `iron_wall_buff.gd` SHALL subtract 1 from `Current.player_defense` in `clear_buff()`.

#### Scenario: Iron wall defense restored on clear
- **WHEN** iron_wall_buff.clear_buff() is called
- **THEN** Current.player_defense decreases by 1

### Requirement: thorn_armor_buff SHALL restore defense on clear
The `thorn_armor_buff.gd` SHALL subtract 1 from `Current.player_defense` in `clear_buff()`.

#### Scenario: Thorn armor defense restored on clear
- **WHEN** thorn_armor_buff.clear_buff() is called
- **THEN** Current.player_defense decreases by 1

### Requirement: power_slime_plus_one_buff SHALL restore power slime count on clear
The `power_slime_plus_one_buff.gd` SHALL subtract 1 from `Current.power_slime_num` in `clear_buff()`.

#### Scenario: Power slime count restored on clear
- **WHEN** power_slime_plus_one_buff.clear_buff() is called
- **THEN** Current.power_slime_num decreases by 1

### Requirement: max_power_puls_one_buff SHALL restore max power on clear
The `max_power_puls_one_buff.gd` SHALL subtract 1 from `Current.max_power` in `clear_buff()`.

#### Scenario: Max power restored on clear
- **WHEN** max_power_puls_one_buff.clear_buff() is called
- **THEN** Current.max_power decreases by 1

### Requirement: score_shield_buff SHALL actually implement damage reduction
The `score_shield_buff.gd` SHALL implement the "每回合分数损失减半" effect in its `process_buff()` or integrate with the score reduction pipeline. Currently `process_buff()` is empty with only a comment.

#### Scenario: Score shield halves score loss
- **WHEN** a debuff would reduce Current.total_score by X
- **THEN** the actual reduction is X/2 (rounded down) when score_shield is active

### Requirement: overlord multiplier SHALL use proper rounding
The `_apply_overlord_multiplier()` in `buff_system.gd` SHALL use `round()` instead of `int()` truncation when calculating the ×1.5 bonus, to avoid losing fractional contributions.

#### Scenario: Overlord bonus with odd accumulated value
- **WHEN** family accumulated score is 7 and overlord triggers
- **THEN** bonus is 4 (round(7*0.5)) not 3 (int(7*0.5))

#### Scenario: Overlord bonus with even accumulated value
- **WHEN** family accumulated score is 8 and overlord triggers
- **THEN** bonus is 4 (8*0.5)

### Requirement: vitality_overlord SHALL multiply heal amounts by 1.5
The `vitality_overlord_buff.gd` SHALL integrate with the heal pipeline in `game_manager._apply_score_heal()` to multiply all vitality-family heal amounts by 1.5, not just score contributions. Currently only score-based overlord logic exists.

#### Scenario: Vitality overlord multiplies blood_thirst heal
- **WHEN** vitality family has ≥4 buffs, vitality_overlord is registered, and blood_thirst triggers a heal
- **THEN** the heal amount is multiplied by 1.5

### Requirement: slime_explosion_buff SHALL only count slimes in attack range
The `slime_explosion_buff.gd` SHALL count slimes within `Current.skill_attack_range` rather than all enemies in `Current.all_enemy_array`, consistent with other attack-range-based buffs like `position_master` and `color_resonance`.

#### Scenario: Slime explosion counts only attack range slimes
- **WHEN** 10 slimes exist but only 5 are in skill_attack_range
- **THEN** bonus_count = 5/5 = 1 (not 10/5 = 2)

### Requirement: Buff JSON config tooltips SHALL match actual behavior
All `buff_tooltip` values in `config/buff.json` and `config/boss_debuff.json` SHALL accurately describe the buff's implemented behavior. Known mismatches SHALL be corrected.

#### Scenario: fragile tooltip matches implementation
- **WHEN** fragile debuff is viewed in-game
- **THEN** the tooltip reads "每回合防御-1（最低0）" and the code reduces defense by 1 each round

#### Scenario: attack_score_down tooltip matches implementation
- **WHEN** attack_score_down debuff is viewed in-game
- **THEN** the tooltip reads "-20%" and the code reduces score by 20%

### Requirement: point_guard_buff SHALL work with partial debuff reductions
The `point_guard_buff.gd` SHALL save the score value before any debuff is applied and restore it even if the debuff sets it to a non-zero value, not just 0. Current logic only restores if `current_val == 0`.

#### Scenario: Point guard with partial score reduction
- **WHEN** a debuff reduces a dice score from 5 to 3 (not 0) and point_guard has that point immune
- **THEN** the score is restored to its pre-debuff value

### Requirement: type_guard_buff SHALL work with partial debuff reductions
The `type_guard_buff.gd` SHALL save the percent value before any debuff is applied and restore it even if the debuff sets it to a non-zero value. Same issue as point_guard.

#### Scenario: Type guard with partial percent reduction
- **WHEN** a debuff reduces a dice type percent from 10 to 5 (not 0) and type_guard has that type immune
- **THEN** the percent is restored to its pre-debuff value

### Requirement: combo_frenzy_buff SHALL reset combo on miss
The `combo_frenzy_buff.gd` SHALL reset `_combo_turns` to 0 when `Current.last_turn_attacked` is false, but the current logic sets it to 0 (reset) instead of just not incrementing — this means a single miss completely resets the combo, which may be too harsh.

#### Scenario: Combo frenzy increments on consecutive attacks
- **WHEN** the player attacks 3 turns in a row
- **THEN** _combo_turns reaches 3 and the buff triggers

#### Scenario: Combo frenzy resets on missed turn
- **WHEN** the player attacks 2 turns then skips 1 turn
- **THEN** _combo_turns resets to 0
