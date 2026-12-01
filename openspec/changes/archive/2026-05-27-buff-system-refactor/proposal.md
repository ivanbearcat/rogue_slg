## Why

The buff system has three structural problems that need to be resolved:

1. **Dependency system creates friction**: The `requires`/dormant mechanism adds complexity without delivering meaningful gameplay value. Players can already choose build paths organically through the shop - forced dependencies don't create "meaningful choices," they create "must-buy prerequisites" that gate content. The dormant state, icon dimming, and awaken cycle are engineering overhead for a feature that could simply be: "buy whatever you want, whenever you want."

2. **Tooltip-based detection is fragile**: `score_shield`'s effect is detected by searching `tooltip_text.contains("分数损失减半")` across buff_container children. This string-based approach breaks on any translation, description change, or renaming. The existing `get_buffs_by_tag()` API already provides the correct mechanism.

3. **Duplicate curse debuffs bloat the config**: `debuff.json` contains 4 entries marked `is_curse_debuff: true` that duplicate existing normal debuffs (current_score_down, target_score_up, move_down, dice_decay) with identical or nearly identical effects. Two of them (target_score_up curse, move_down curse) have **zero effect difference** from their normal versions. Having separate normal and curse categories in the same config file is confusing, and the current generation logic (elite picks from curse pool, boss picks from boss_debuff.json) should be unified into a single random generation system.

## What Changes

- **BREAKING**: Remove the entire `requires` field from `buff.json` config entries and the dormant/awaken mechanism from BuffSystem
- **BREAKING**: Remove `requires` and `is_dormant` properties from the Buff base class
- **BREAKING**: Remove `_try_awaken_dormant_buffs()`, `is_requires_satisfied()`, `_is_buff_registered()` methods from BuffSystem
- Remove dormant icon dimming logic (`modulate = Color(0.5, 0.5, 0.5, 0.7)`) from all `set_*_buff()` methods
- Replace tooltip-based `_has_score_shield()` detection in 3 debuff scripts with `BuffSystem.get_buffs_by_tag("score_shield")`
- Add `"score_shield"` tag to `score_shield` buff's tags array in `buff.json`
- **BREAKING**: Merge `boss_debuff.json` into `debuff.json` as a single unified debuff config
- Remove duplicate curse debuff entries (4 entries) from `debuff.json` - keep only the normal versions with enhanced `curse_strength` field
- Add `"severity"` field to debuff entries: `"normal"` or `"curse"` (replaces `is_curse_debuff` boolean)
- Update elite slime generation to randomly pick from `severity: "curse"` debuffs
- Update boss slime generation to randomly pick from `severity: "curse"` debuffs (replacing hardcoded `boss_debuff_ids` from stage_config)
- Remove `boss_debuff_json_data` loading from game_manager
- Update `buff_debug_panel.gd` to load from single `debuff.json` instead of both files
- Update tests that verify dormant/awaken/requires behavior
- Update `all_buffs_doc.md` to reflect the simplified system

## Capabilities

### New Capabilities
- `debuff-severity`: Unified debuff config with severity field replacing curse/boss separation, and random generation by elite/boss slimes from severity pools

### Modified Capabilities
- `buff-dependency`: Removing the entire dependency system (requires field, dormant state, awaken mechanism)
- `buff-family-tags`: Adding `score_shield` as a functional tag used for detection, not just classification
- `stage-debuff`: Unifying debuff sources - elite/boss slimes pick from severity pools in single debuff.json

## Impact

- **Config files**: `buff.json` (remove `requires` fields), `debuff.json` (merge boss_debuff entries, remove duplicates, add severity), `boss_debuff.json` (deleted)
- **Core scripts**: `buff_system.gd` (remove dormant/awaken/requires code), `buff.gd` (remove requires/is_dormant properties), `game_manager.gd` (remove boss_debuff loading, update debuff generation)
- **Debuff scripts**: `current_score_down_buff.gd`, `slime_current_score_down_buff.gd`, `power_current_score_down_buff.gd` (replace `_has_score_shield()` with tag-based detection)
- **Buff scripts**: `score_shield_buff.gd` (add score_shield tag)
- **UI**: `buff_debug_panel.gd` (load single debuff.json)
- **Tests**: `test_buff_system.gd` (remove dormant/awaken/requires tests), other test files that reference dormant behavior
- **Documentation**: `all_buffs_doc.md` (update to reflect simplified system)