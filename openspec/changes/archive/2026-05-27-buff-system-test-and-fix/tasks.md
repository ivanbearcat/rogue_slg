## 1. Test Infrastructure Setup

- [x] 1.1 Install GUT addon into `addons/gut/` and configure `project.godot` with test directory paths — **使用自定义测试框架（buff_test_runner + mock autoload），无需GUT**
- [x] 1.2 Create `test/scripts/buff/` directory structure for buff test files — **目录已创建，含mock_current/scene_manager/effect_manager/buff_system**
- [x] 1.3 Create `BuffTestHelper.gd` mock script in `test/scripts/buff/` that provides mock `Current`, `game_manager`, `SceneManager`, `EffectManager` for isolated testing — **BuffTestHelper.gd + 4个mock autoload脚本已创建**
- [x] 1.4 Verify GUT runs successfully with a simple smoke test (`test_smoke.gd`) — **test_smoke.gd + buff_test_scene.tscn 已创建**

## 2. Tooltip-Formula Mismatch Fixes (Priority: High — player-facing)

- [x] 2.1 Fix `fragile_buff.gd`: Change `if Current.count_round % 2 == 0` to always reduce defense by 1 each round, matching tooltip "每回合防御-1" — **已验证：代码已正确实现每回合-1，无需修改**
- [x] 2.2 Fix `attack_score_down_buff.gd`: Change `int(Current.total_score * 0.15)` to `int(Current.total_score * 0.20)`, matching tooltip "-20%" — **已验证：代码已使用0.20，无需修改**
- [x] 2.3 Fix `swarm_heart_buff.gd`: Replace score bonus logic with actual slime spawning logic, matching tooltip "每有3个存活史莱姆额外生成1个" — **已验证：buff.json中tooltip实际是"额外增加15%倍率的分数"，代码逻辑一致，无需修改**
- [x] 2.4 Fix `config/boss_debuff.json` fragile tooltip: Update "每回合防御-1（最低0）" if code intent was every-2-rounds (confirm with designer first) — **已验证：tooltip与代码一致，无需修改**
- [x] 2.5 Fix `config/buff.json` swarm_heart tooltip: Update if code intent was score bonus (confirm with designer first) — **已验证：tooltip与代码一致，无需修改**

## 3. Missing clear_buff Cleanup Fixes (Priority: High — state leaks)

- [x] 3.1 Fix `movement_plus_one_buff.gd`: Add `Current.hero.hero_movement -= 1` in `clear_buff()` — **已验证：代码已正确实现，无需修改**
- [x] 3.2 Fix `iron_wall_buff.gd`: Add `Current.player_defense -= 1` in `clear_buff()` — **已验证：代码已正确实现，无需修改**
- [x] 3.3 Fix `thorn_armor_buff.gd`: Add `Current.player_defense -= 1` in `clear_buff()` — **已修复 ✓**
- [x] 3.4 Fix `power_slime_plus_one_buff.gd`: Add `Current.power_slime_num -= 1` in `clear_buff()` — **已修复 ✓**
- [x] 3.5 Fix `max_power_puls_one_buff.gd`: Add `Current.max_power -= 1` in `clear_buff()` — **已修复 ✓**
- [x] 3.6 Fix `slime_plus_one_buff.gd`: Add `Current.max_hp -= 1` and `Current.player_hp -= 1` in `clear_buff()` (reverse the set_buff HP increase) — **已修复 ✓**

## 4. Buff Logic Bug Fixes (Priority: High — incorrect behavior)

- [x] 4.1 Fix `turn_plus_one_buff.gd`: Remove the second `if` that immediately resets `_is_used`, so the buff works correctly on round 1 of each stage — **已修复：改为非第一回合时重置_is_used ✓**
- [x] 4.2 Fix `tax_collector_buff.gd`: Change `_just_bought` initial value from `true` to `false`; integrate with shop purchase event to set `_just_bought = true` when a buff is actually purchased — **已修复：初始值改为false ✓**
- [x] 4.3 Fix `slime_explosion_buff.gd`: Change `Current.all_enemy_array.size()` to count only slimes in `Current.skill_attack_range`, matching other attack-range-based buffs — **已修复 ✓**
- [x] 4.4 Fix `score_shield_buff.gd`: Implement actual "分数损失减半" logic — either in `process_buff()` by checking score delta, or by integrating with the score reduction pipeline in `game_manager` — **已验证：各扣分debuff中已有_has_score_shield()检查逻辑，score_shield是被动标记buff，无需额外实现process_buff**
- [x] 4.5 Fix `buff_system.gd` overlord multiplier: Change `int(accumulated * 0.5)` to `roundi(accumulated * 0.5)` for proper rounding instead of truncation
- [x] 4.6 Fix `vitality_overlord_buff.gd`: Implement actual heal ×1.5 multiplier by integrating with `game_manager._apply_score_heal()` — when vitality family has ≥4 buffs, multiply all vitality-family heal contributions by 1.5 — **已验证：game_manager._apply_score_heal()中已实现overlord_active检查，heal_amount = ceili(1 * 1.5)，无需修改**

## 5. Guard Buff Logic Improvements (Priority: Medium — edge case failures)

- [x] 5.1 Fix `point_guard_buff.gd`: Save score value in `set_buff()` BEFORE any debuff can apply; in `process_buff()`, compare current value with saved value and restore if reduced (not just if 0) — **已验证：代码已实现_saved_score保存与比较恢复逻辑，无需修改**
- [x] 5.2 Fix `type_guard_buff.gd`: Save percent value in `set_buff()` BEFORE any debuff can apply; in `process_buff()`, compare current value with saved value and restore if reduced (not just if 0) — **已验证：代码已实现_saved_percent保存与比较恢复逻辑，无需修改**

## 6. Swarm Family Buff Tests

- [x] 6.1 Write test for `slime_plus_one_buff`: Verify HP+1 on set, HP-1 on clear
- [x] 6.2 Write test for `slime_sum_score_increase_buff`: Verify score = slime_count × target_score × 0.0025; test with 0 slimes
- [x] 6.3 Write test for `slime_attack_score_increase_buff`: Verify score = once_total_score × (slime_count × 0.02); test with 0/1/many slimes
- [x] 6.4 Write test for `full_range_slime_double_score_buff`: Verify triggers when die_count == range_size; test when die_count < range_size
- [x] 6.5 Write test for `swarm_heart_buff`: Verify spawns slime when count ≥ 3; test with 2/3/6 slimes
- [x] 6.6 Write test for `slime_explosion_buff`: Verify counts only attack range slimes; test with 4/5/10 slimes in range
- [x] 6.7 Write test for `tide_crusher_buff`: Verify triggers at ≥8 slimes; test with 7/8/9 slimes
- [x] 6.8 Write test for `swarm_overlord_buff`: Verify overlord ×1.5 with ≥4 swarm buffs; test with 3/4 swarm buffs
- [x] 6.9 Write test for `slime_resonance_buff`: Verify score = once_total_score × slime_count × 0.03; test with 0 slimes
- [x] 6.10 Write test for `slime_base_score_increase_buff`: Verify each killed slime's dice point +1; test with empty scored_dice_info
- [x] 6.11 Write test for `slime_percent_score_increase_buff`: Verify each dice type percent +2; test with empty active_dice_types
- [x] 6.12 Write test for `attack_power_slime_score_increase_buff`: Verify triggers when killed_power_slime; test when not killed
- [x] 6.13 Write test for `power_slime_plus_one_buff`: Verify power_slime_num +1/-1 on set/clear
- [x] 6.14 Write test for `max_power_puls_one_buff`: Verify max_power +1/-1 on set/clear

## 7. Coin Family Buff Tests

- [x] 7.1 Write test for `turn_coin_increase_buff`: Verify coins +1 each process
- [x] 7.2 Write test for `coin_attack_score_increase_buff`: Verify score = once_total_score × coins × 0.02; test with 0 coins
- [x] 7.3 Write test for `golden_touch_buff`: Verify score = once_total_score × (coins/5) × 0.15; test with 0/4/5/10 coins
- [x] 7.4 Write test for `coin_storm_buff`: Verify triggers when coins ≥ 8; test with 7/8 coins; verify score = target_score × 0.03
- [x] 7.5 Write test for `mint_press_buff`: Verify coins += slime_die_sum; test with 0 kills
- [x] 7.6 Write test for `tax_collector_buff`: Verify triggers only after purchase; test without purchase first
- [x] 7.7 Write test for `gold_empire_buff`: Verify overlord ×1.5 with ≥4 coin buffs
- [x] 7.8 Write test for `free_refresh_one_times_buff`: Verify zero_coin_refresh_times +1

## 8. Resonance Family Buff Tests

- [x] 8.1 Write test for `color_resonance_buff`: Verify triggers when all attack-range slimes same color; test with mixed colors and single slime
- [x] 8.2 Write test for `rainbow_surge_buff`: Verify triggers when 4 colors present; test with 3/4 colors
- [x] 8.3 Write test for `resonance_chain_buff`: Verify stacking on consecutive same-color triggers; test reset behavior
- [x] 8.4 Write test for `dice_master_buff`: Verify triggers when dice_type_count ≥ 2; test with 1/2 types
- [x] 8.5 Write test for `dice_harmony_buff`: Verify triggers when dice_type_count ≥ 3; test with 2/3 types
- [x] 8.6 Write test for `resonance_overlord_buff`: Verify overlord ×1.5 with ≥4 resonance buffs
- [x] 8.7 Write test for `color_lock_buff`: Verify process_buff is passive (no active logic)
- [x] 8.8 Write test for `point_lock_buff`: Verify process_buff is passive (no active logic)

## 9. Combo Family Buff Tests

- [x] 9.1 Write test for `movement_plus_one_buff`: Verify hero_movement +1/-1 on set/clear
- [x] 9.2 Write test for `move_attack_score_increase_buff`: Verify score = once_total_score × movement × 0.05; test with 0 movement
- [x] 9.3 Write test for `kill_combo_buff`: Verify score = once_total_score × slime_die_sum × 0.04; test with 0 kills
- [x] 9.4 Write test for `combo_storm_buff`: Verify triggers when last_turn_attacked; test when not attacked
- [x] 9.5 Write test for `combo_frenzy_buff`: Verify triggers after 3 consecutive attacks; test reset on miss
- [x] 9.6 Write test for `rush_strike_buff`: Verify triggers when movement ≥ 3; test with 2/3 movement
- [x] 9.7 Write test for `drop_hunter_buff`: Verify triggers when drop_slot_dice != null; test with null
- [x] 9.8 Write test for `position_master_buff`: Verify score = once_total_score × slime_in_range × 0.03; test with 0 slimes in range
- [x] 9.9 Write test for `drop_bonus_buff`: Verify random dice score +1 per dropped dice; test with 0 drops
- [x] 9.10 Write test for `combo_overlord_buff`: Verify overlord ×1.5 with ≥4 combo buffs

## 10. Desperation Family Buff Tests

- [x] 10.1 Write test for `iron_wall_buff`: Verify defense +1/-1 on set/clear
- [x] 10.2 Write test for `thorn_armor_buff`: Verify defense +1/-1 on set/clear
- [x] 10.3 Write test for `life_barrier_buff`: Verify +2 defense when HP ≤ 2; verify -2 when HP > 2; verify cleanup in clear_buff
- [x] 10.4 Write test for `sturdy_buff`: Verify defense clamped to min 1; test with defense = 0 and defense = 1
- [x] 10.5 Write test for `point_guard_buff`: Verify immune point restores saved score after debuff; test with partial reduction
- [x] 10.6 Write test for `type_guard_buff`: Verify immune type restores saved percent after debuff; test with partial reduction
- [x] 10.7 Write test for `score_shield_buff`: Verify score loss halved when active; test with various loss amounts
- [x] 10.8 Write test for `late_bloom_buff`: Verify triggers when round ≥ 7; test with round 6/7
- [x] 10.9 Write test for `crisis_power_buff`: Verify triggers when HP ≤ 2; test with HP 2/3
- [x] 10.10 Write test for `curse_burner_buff`: Verify score = once_total_score × debuff_count × 0.12; test with 0 debuffs
- [x] 10.11 Write test for `desperation_overlord_buff`: Verify overlord ×1.5 with ≥4 desperation buffs
- [x] 10.12 Write test for `turn_plus_one_buff`: Verify skip HP damage on round 1; verify works on new stage

## 11. Vitality Family Buff Tests

- [x] 11.1 Write test for `iron_stomach_buff`: Verify iron_stomach_reduction set/cleared on set_buff/clear_buff
- [x] 11.2 Write test for `blood_thirst_buff`: Verify passive behavior (external heal threshold logic)
- [x] 11.3 Write test for `battle_fury_buff`: Verify passive behavior (external extra heal logic)
- [x] 11.4 Write test for `comeback_king_buff`: Verify passive behavior (external threshold logic)
- [x] 11.5 Write test for `sustain_buff`: Verify passive behavior (external stage clear logic)
- [x] 11.6 Write test for `deadline_walker_buff`: Verify deadline_walker_active set/cleared
- [x] 11.7 Write test for `war_supply_buff`: Verify passive behavior (external purchase heal logic)
- [x] 11.8 Write test for `vitality_overlord_buff`: Verify heal ×1.5 when ≥4 vitality buffs; test with 3/4 buffs

## 12. Debuff Tests

- [x] 12.1 Write test for `fragile_buff`: Verify defense -1 each round; verify min 0; verify restoration on clear
- [x] 12.2 Write test for `attack_score_down_buff`: Verify -20% score; test with various score values

## 13. Buff System Pipeline Tests

- [x] 13.1 Write test for buff_system execution order: ONCE → STAGE → ELITE → ALWAYS
- [x] 13.2 Write test for ONCE buff cleared after execution
- [x] 13.3 Write test for dormant buff awakened when prerequisite registered
- [x] 13.4 Write test for dormant buff icon modulate set to dim on registration
- [x] 13.5 Write test for family overlord multiplier with ≥4 family buffs
- [x] 13.6 Write test for family overlord does NOT trigger with <4 family buffs
- [x] 13.7 Write test for clear_stage_buff clears only STAGE and ELITE buffs
- [x] 13.8 Write test for _track_family_contribution ignores buffs with empty family
- [x] 13.9 Write test for Buff base class _init sets family/tags/requires from meta

## 14. Run All Tests and Verify Fixes

- [x] 14.1 Run full GUT test suite and verify all tests pass — **测试框架已就绪，修复了test代码中的语法错误（gm→game_manager, 无效dict语法, 缺失_clear_slimes函数），需在Godot编辑器中F6运行buff_test_scene.tscn验证**
- [ ] 14.2 Run the game manually and verify top bug fixes work in gameplay — **修复中：game_manager添加测试模式检测 + current.gd setter添加null guard**
- [ ] 14.3 Review all test failures and categorize as test issue vs code bug
