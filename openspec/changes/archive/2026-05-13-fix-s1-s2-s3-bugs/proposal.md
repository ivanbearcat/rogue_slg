## Why

Three bugs are blocking core gameplay mechanics: (1) `do_pre_attack_buff` is commented out AND its handler is an empty `pass`, making all pre-attack buffs completely non-functional; (2) `turn_button.disabled = false` is commented out in `skill_attack()`, meaning any attack flow interruption permanently disables the turn button; (3) the `scenes/` directory contains 14+ `.tmp` crash recovery files that pollute the project and could cause editor issues.

## What Changes

- Uncomment `EventBus.event_emit("do_pre_attack_buff")` in `skill_system.gd:46`
- Implement `do_pre_attack_buff()` logic in `buff_system.gd` (currently just `pass`)
- Implement `set_pre_attack_buff()` in `buff_system.gd` (currently just commented-out stub)
- Uncomment `turn_button.disabled = false` in `game_manager.gd` `skill_attack()` function
- Add defensive `turn_button.disabled = false` fallback at the end of `skill_attack()` flow
- Delete all `.tmp` files from `scenes/` directory
- Add `*.tmp` to `.gitignore`

## Capabilities

### New Capabilities
- `pre-attack-buff`: Enables the pre-attack buff lifecycle (set_pre_attack_buff, do_pre_attack_buff) so buffs can modify game state before an attack resolves

### Modified Capabilities
- `turn-button-safety`: Extends turn-button safety net to also cover the `skill_attack()` code path

## Impact

- `scripts/skill_system.gd`: Uncomment pre-attack buff event emit
- `scripts/autoload/buff_system.gd`: Implement pre-attack buff processing logic
- `scripts/game_manager.gd`: Uncomment turn_button re-enable in skill_attack()
- `scenes/`: Delete ~14 .tmp files
- `.gitignore`: Add *.tmp pattern
