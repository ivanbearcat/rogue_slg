## 1. Pre-attack Buff Lifecycle (S1)

- [x] 1.1 Uncomment `EventBus.event_emit("do_pre_attack_buff")` in `skill_system.gd:46`
- [x] 1.2 Implement `set_pre_attack_buff(buff, type)` in `buff_system.gd` — mirror `set_post_attack_buff` pattern: call `buff.set_buff()`, then append to `pre_attack_buff_once`/`stage`/`always` based on type
- [x] 1.3 Implement `do_pre_attack_buff()` in `buff_system.gd` — mirror `do_post_attack_buff` pattern: process ONCE (await process_buff + clear_buff + remove), then STAGE (await process_buff only), then ALWAYS (await process_buff only)
- [x] 1.4 Add `pre_attack_buff_stage` cleanup to `clear_stage_buff()` in `buff_system.gd` — iterate and call `clear_buff()`, then clear the array
- [x] 1.5 Verify no existing buff JSON entries use `pre_attack_buff` type (confirm zero immediate gameplay impact)

## 2. Turn Button Safety in skill_attack (S2)

- [x] 2.1 Uncomment `turn_button.disabled = false` in `game_manager.gd` `skill_attack()` function
- [x] 2.2 Add defensive `turn_button.disabled = false` at the end of `skill_attack()` flow in `game_manager.gd`, after buff processing and stage clear check complete
- [x] 2.3 Verify `_pre_hero_turn_begin` already has `turn_button.disabled = false` as fallback (confirmed present)

## 3. Temp File Cleanup (S3)

- [x] 3.1 Delete all `.tmp` files from `scenes/` directory (her1549.tmp, her8458.tmp, her996F.tmp, herC1D7.tmp, herCD4A.tmp, herDCCB.tmp, mai3A7C.tmp, main.tscn*.tmp files)
- [x] 3.2 Add `*.tmp` pattern to `.gitignore`

## 4. Verification

- [x] 4.1 Run the game and verify no parser errors on launch
- [x] 4.2 Test that pre-attack buff event is emitted (check console for EventBus debug output if enabled)
- [x] 4.3 Test that turn button is always re-enabled after attack and after turn skip
- [x] 4.4 Confirm no .tmp files remain in scenes/ directory