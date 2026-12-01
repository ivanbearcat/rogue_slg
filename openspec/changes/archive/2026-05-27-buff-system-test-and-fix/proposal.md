## Why

The buff system contains **52 buff/debuff implementations** across 6 families (swarm, coin, resonance, combo, desperation, vitality), with complex interactions including family overlord multipliers, dormant/requires dependencies, and score calculation pipelines. Through systematic code review, multiple bugs have been identified — including tooltip-description mismatches, incorrect formula implementations, dormant logic flaws, and missing clear_buff cleanup. These bugs directly affect gameplay balance and player experience. No formal testing infrastructure exists in the project, so bugs can only be caught through manual playtesting.

## What Changes

- **Fix tooltip-description mismatches**: `fragile` tooltip says "每回合防御-1" but code implements "每2回合防御-1"; `attack_score_down` tooltip says "-20%" but code implements "-15%"
- **Fix formula bugs**: `swarm_heart` tooltip says "每3个额外生成1个" but code gives score bonus instead of spawning slimes; `slime_explosion` uses wrong formula (counts all enemies not just attack range); `position_master` uses `slime_count` from wrong scope
- **Fix dormant buff logic**: `_try_awaken_dormant_buffs()` only runs at buff execution time, but `is_dormant` is never re-checked after `set_*_buff()` registration, meaning newly purchased prerequisite buffs don't retroactively awaken dormant buffs until the next timing trigger
- **Fix missing clear_buff cleanup**: `movement_plus_one_buff` adds to `hero_movement` in `set_buff()` but never subtracts in `clear_buff()`; `iron_wall_buff`/`thorn_armor_buff` add defense but never remove in `clear_buff()`; `power_slime_plus_one_buff`/`max_power_puls_one_buff` never clean up
- **Fix overlord multiplier**: `_apply_overlord_multiplier()` uses `int(accumulated * 0.5)` which truncates, causing ×1.5 to be off by 1 for odd values; vitality_overlord claims "回血×1.5" but only score-based overlord logic exists, no heal multiplier
- **Fix turn_plus_one_buff logic**: second `if` condition `Current.count_round == 1 and _is_used == true` immediately resets `_is_used`, making the buff never work on subsequent first rounds of later stages
- **Fix tax_collector_buff**: `_just_bought` starts as `true`, triggers on first attack regardless of whether a buff was actually purchased
- **Fix color_resonance_buff**: only checks slimes in `skill_attack_range` but tooltip says "攻击范围内所有史莱姆同色" — inconsistent with `rainbow_surge` which checks all enemies
- **Fix point_guard_buff / type_guard_buff**: restore logic only works if debuff sets value to exactly 0 — partial reductions or multi-step debuffs would bypass the guard
- **Fix score_shield_buff**: `process_buff()` is empty (just a comment), no actual shield logic implemented anywhere
- **Add test infrastructure**: Create GUT-based unit test framework for automated buff testing
- **Add comprehensive test cases**: Cover each buff with normal, edge, and boundary test cases

## Capabilities

### New Capabilities
- `buff-test-framework`: GUT-based test infrastructure for automated buff system testing
- `buff-bug-fixes`: Systematic fixes for all identified bugs across the buff system

### Modified Capabilities
<!-- No existing specs to modify -->

## Impact

- **Core scripts**: `buff_system.gd` (dormant awakening, overlord multiplier), all 52 buff implementation files in `scripts/buff/`
- **Game balance**: Formula fixes will change actual gameplay numbers — must verify against intended design
- **Config**: `config/buff.json` tooltip text corrections
- **Dependencies**: GUT addon needs to be added for testing
- **Systems affected**: Combat score calculation, defense system, HP system, coin economy, slime spawning
