## 1. Data Model & Slime Class

- [x] 1.1 Add `threat_type: String` variable (default `""`) and `curse_countdown: int` variable (default `0`) to `scripts/slime_small.gd`
- [x] 1.2 Add threat slime tracking variables to `scripts/autoload/current.gd`: `threat_slime_array` (getter filtering `all_enemy_array` by `threat_type != ""`), `threat_type_colors` dictionary mapping threat types to outline colors, `threat_types` array of 5 type strings

## 2. Threat Slime Spawn Logic

- [x] 2.1 Add `_spawn_threat_slime()` function to `scripts/game_manager.gd`: randomly pick 1 threat type from `Current.threat_types`, pick 1 slime from `Current.normal_slime_array`, set its `threat_type`, `outline_color`, `is_high_light=true`. For curse type, also set `curse_countdown=3`
- [x] 2.2 Modify `_turn_process()` in `scripts/game_manager.gd`: after `_create_slime()` on round 3 (`Current.count_round == 3`), call `_spawn_threat_slime()`
- [x] 2.3 Handle edge case: if `Current.normal_slime_array` is empty when `_spawn_threat_slime()` is called, gracefully skip (no conversion)

## 3. Threat Slime Effect Processing

- [x] 3.1 Add `_process_threat_slime_effects()` function to `scripts/game_manager.gd`: iterate `Current.threat_slime_array`, for each alive threat slime call the corresponding effect handler based on `threat_type`
- [x] 3.2 Implement corrosion effect handler: randomly pick 1 of 6 dice point scores, reduce by 1 (min 0), show red "-1" floating number on the dice score label, flash the label red
- [x] 3.3 Implement curse effect handler: decrement `curse_countdown` by 1, if countdown reaches 0, apply a random debuff from curse pool (`current_score_down`, `target_score_up`, `move_down`, `dice_decay`) and remove threat marker (reset `threat_type=""`, `is_high_light=false`). Show countdown value visually on the slime
- [x] 3.4 Implement plague effect handler: reduce `Current.total_score` by 3% (rounded down, min 0), show red floating number on hero, flash `total_score` label
- [x] 3.5 Implement parasite effect handler: increase `Current.target_score` by 2% (rounded down), show purple floating number on `target_score` label, flash `target_score` label purple
- [x] 3.6 Implement swell effect handler: increase `Current.slime_create_num` by 1 for the current round (applied before `_pre_create_slime()` in `_turn_process`)
- [x] 3.7 Modify `_turn_process()` to call `_process_threat_slime_effects()` after slime generation and before `_pre_hero_turn_begin()`
- [x] 3.8 Modify `_turn_process()` to check for swell slime alive before `_pre_create_slime()` and adjust `slime_create_num` accordingly

## 4. Kill Feedback & Cleanup

- [x] 4.1 Modify `_on_animated_sprite_2d_animation_finished()` in `scripts/slime_small.gd`: check `threat_type != ""`, if true, emit signal or call game_manager to show green "威胁消除!" floating text on hero node
- [x] 4.2 Ensure killed threat slimes are properly removed from tracking — since `queue_free()` removes the node, `Current.threat_slime_array` getter (which filters `all_enemy_array`) will automatically exclude freed nodes

## 5. Visual Feedback & UI

- [x] 5.1 Add visual feedback for corrosion effect: flash the affected dice score label red and show floating "-1" using `EffectManager.float_number_effect(-1, "red")` positioned on the dice score label
- [x] 5.2 Add visual feedback for plague effect: show floating loss amount on hero using `EffectManager.float_number_effect(-amount, "red")`
- [x] 5.3 Add visual feedback for parasite effect: show floating gain amount on target_score label using `EffectManager.float_number_effect(amount, "purple")`, flash `target_score` label
- [x] 5.4 Add visual feedback for curse countdown: display countdown number on the curse slime (can use existing dice animation or add a small label node)
- [x] 5.5 Add "威胁消除!" kill feedback: green floating text on hero using `EffectManager.float_number_effect()` with custom text

## 6. Curse Debuff Pool Configuration

- [x] 6.1 Create `config/curse_debuff.json` containing the 4 debuff entries that curse slimes can trigger: `current_score_down`, `target_score_up`, `move_down`, `dice_decay` — each with `debuff_id`, `debuff_name`, `debuff_icon`, `debuff_tooltip`, `debuff_res`, `debuff_type` fields referencing existing buff scripts
- [x] 6.2 Load `curse_debuff.json` in `game_manager.gd` `_ready()` as `curse_debuff_json_data`

## 7. Testing & Verification

- [ ] 7.1 Run the game and verify: round 3 spawns 1 threat slime with correct outline color
- [ ] 7.2 Test each threat type individually: force a specific type and verify its effect triggers each round and stops on kill
- [ ] 7.3 Test curse slime: verify countdown decreases, debuff triggers at 0, and killing before 0 prevents debuff
- [ ] 7.4 Test swell slime: verify extra slime spawns each round while alive, and normal count resumes after kill
- [ ] 7.5 Test edge case: round 3 with no normal slimes available (all are energy/coin) — should gracefully skip
- [ ] 7.6 Verify all 5 outline colors are visually distinct from energy (cyan) and coin (yellow) slimes
- [ ] 7.7 Verify threat slime kill shows "威胁消除!" feedback
- [ ] 7.8 Verify no threat slimes spawn on rounds other than 3