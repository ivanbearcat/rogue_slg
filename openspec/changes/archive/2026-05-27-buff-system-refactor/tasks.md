## 1. Remove Dependency System from Buff Base Class

- [x] 1.1 Remove `requires: Array` and `is_dormant: bool` properties from `res://scripts/buff/buff.gd`
- [x] 1.2 Remove `requires = meta.get("requires", [])` line from `_init()` in `buff.gd`

## 2. Remove Dependency System from BuffSystem

- [x] 2.1 Remove `is_requires_satisfied()` method from `res://scripts/autoload/buff_system.gd`
- [x] 2.2 Remove `_is_buff_registered()` method from `buff_system.gd`
- [x] 2.3 Remove `_try_awaken_dormant_buffs()` method from `buff_system.gd`
- [x] 2.4 Remove dormant check block (`if buff.requires.size() > 0 and not is_requires_satisfied(buff)`) from all 5 `set_*_buff()` methods in `buff_system.gd`
- [x] 2.5 Remove `if not buff.is_dormant:` guard from all `do_*_buff()` method loops in `buff_system.gd` (all 20 loops across 5 methods)
- [x] 2.6 Remove `_try_awaken_dormant_buffs()` call from all 5 `do_*_buff()` methods
- [x] 2.7 Remove `and not buff.is_dormant` condition from `get_family_count()` and `get_buffs_by_tag()` methods

## 3. Remove requires from buff.json Config

- [x] 3.1 Remove `"requires": ["slime_plus_one"]` from `swarm_heart` entry in `res://config/buff.json`
- [x] 3.2 Remove `"requires": ["slime_plus_one"]` from `tide_crusher` entry
- [x] 3.3 Remove `"requires": ["slime_plus_one"]` from `mint_press` entry
- [x] 3.4 Remove `"requires": ["turn_coin_increase"]` from `golden_touch` entry
- [x] 3.5 Remove `"requires": ["color_resonance"]` from `resonance_chain` entry
- [x] 3.6 Remove `"requires": ["dice_master"]` from `dice_harmony` entry
- [x] 3.7 Remove `"requires": ["movement_plus_one"]` from `rush_strike` entry
- [x] 3.8 Remove `"requires": ["combo_storm"]` from `combo_frenzy` entry
- [x] 3.9 Remove `"requires": ["life_barrier"]` from `crisis_power` entry
- [x] 3.10 Remove `"requires": ["blood_thirst"]` from `battle_fury` entry
- [x] 3.11 Remove `"requires": ["iron_stomach"]` from `deadline_walker` entry
- [x] 3.12 Remove all `"requires": []` empty arrays from remaining entries

## 4. Replace Tooltip Detection with Tag-Based Detection

- [x] 4.1 Add `"score_shield"` to `score_shield` buff's tags array in `buff.json` (change from `["on_turn_end", "hp", "static", "protect", "rare"]` to `["on_turn_end", "hp", "static", "protect", "rare", "score_shield"]`)
- [x] 4.2 Replace `_has_score_shield()` in `res://scripts/buff/current_score_down_buff.gd` with tag-based check: `BuffSystem.get_buffs_by_tag("score_shield").size() > 0`
- [x] 4.3 Replace `_has_score_shield()` in `res://scripts/buff/slime_current_score_down_buff.gd` with tag-based check
- [x] 4.4 Replace `_has_score_shield()` in `res://scripts/buff/power_current_score_down_buff.gd` with tag-based check

## 5. Unify Debuff Config

- [x] 5.1 Add `"severity": "normal"` to all 25 normal debuff entries in `res://config/debuff.json`
- [x] 5.2 Remove `target_score_up` curse duplicate entry (identical to normal, has `is_curse_debuff: true`) from `debuff.json`
- [x] 5.3 Remove `move_down` curse duplicate entry (identical to normal, has `is_curse_debuff: true`) from `debuff.json`
- [x] 5.4 Replace `is_curse_debuff: true` with `"severity": "curse"` on remaining `current_score_down` curse entry
- [x] 5.5 Rename `dice_decay` curse entry's `debuff_id` to `dice_decay_curse`, replace `is_curse_debuff: true` with `"severity": "curse"`, update tooltip to "每回合所有点数基础分-1（最低1）"
- [x] 5.6 Merge `attack_score_down` from `boss_debuff.json` into `debuff.json` with `"severity": "curse"`
- [x] 5.7 Merge `fragile` from `boss_debuff.json` into `debuff.json` with `"severity": "curse"`
- [x] 5.8 Delete `res://config/boss_debuff.json`

## 6. Update Debuff Generation Logic in game_manager.gd

- [x] 6.1 Remove `@onready var boss_debuff_json_data` and `var boss_debuff_row: Dictionary` from `game_manager.gd`
- [x] 6.2 Remove `boss_debuff_row = boss_debuff_json_data.pick_random()` from `_ready()`
- [x] 6.3 Update `_set_stage_debuff()` to load debuffs from severity pool instead of two separate files
- [x] 6.4 Update `_spawn_elite_slime()` to select from `debuff_json_data` entries where `severity == "curse"` instead of `is_curse_debuff == true`
- [x] 6.5 Update `_spawn_boss_slime()` to randomly pick 1-2 debuffs from curse severity pool instead of using `boss_debuff_ids` from stage config
- [x] 6.6 Remove `boss_debuff_ids` lookup logic from `_spawn_boss_slime()`

## 7. Update Buff Debug Panel

- [x] 7.1 Remove `boss_debuff_data` loading from `res://scripts/ui/buff_debug_panel.gd`
- [x] 7.2 Remove `boss_debuff_data` parameter from `_build_ui()` call and function signature
- [x] 7.3 Remove `_create_buff_buttons(boss_debuff_data, debuff_grid, true)` call
- [x] 7.4 Remove requires display from tooltip text generation in `_create_buff_buttons()`

## 8. Update Tests

- [x] 8.1 Remove `test_dormant_buff_awakened` test from `res://test/scripts/buff/test_buff_system.gd`
- [x] 8.2 Remove `test_dormant_buff_icon_dim` test from `test_buff_system.gd`
- [x] 8.3 Update `test_buff_init_from_meta` to remove requires assertion
- [x] 8.4 Update `_create_mock_buff()` helper to remove requires parameter
- [x] 8.5 Verify remaining tests pass after changes

## 9. Update Documentation

- [x] 9.1 Update `all_buffs_doc.md` to remove dependency section (3.5), remove requires column from buff tables, update debuff section to reflect unified config with severity field