## Context

The buff system in this Godot roguelike game has three subsystems that need simplification:

1. **Dependency system**: 11 buffs declare `requires` fields in `buff.json`. When requirements aren't met, buffs enter a `dormant` state with dimmed icons. The `BuffSystem` checks and awakens dormant buffs every pipeline cycle via `_try_awaken_dormant_buffs()`. This creates a forced purchase path that doesn't add meaningful strategic depth - players already self-select into builds via the shop.

2. **Tooltip detection**: Three debuff scripts (`current_score_down_buff.gd`, `slime_current_score_down_buff.gd`, `power_current_score_down_buff.gd`) each contain a `_has_score_shield()` method that iterates `buff_container.get_children()` and checks `tooltip_text.contains("分数损失减半")`. This is fragile and unnecessary since `BuffSystem.get_buffs_by_tag()` already exists.

3. **Debuff fragmentation**: Debuffs are split across `debuff.json` (25 normal + 4 curse) and `boss_debuff.json` (2 boss-only). The curse debuffs duplicate normal entries with identical or near-identical effects. `target_score_up` curse and `move_down` curse have **zero** mechanical difference from their normal versions. Boss debuffs are selected via hardcoded `boss_debuff_ids` in stage config rather than random generation.

Current state of affected files:
- `buff.json`: 55 entries, 11 with non-empty `requires`
- `debuff.json`: 29 entries (25 normal + 4 curse with `is_curse_debuff: true`)
- `boss_debuff.json`: 2 entries
- `buff.gd`: Base class with `requires: Array` and `is_dormant: bool` properties
- `buff_system.gd`: 463 lines with dormant/awaken/requires code scattered across all 5 `set_*_buff()` and `do_*_buff()` methods
- `game_manager.gd`: Loads both `debuff.json` and `boss_debuff.json`, has separate generation paths for elite/boss debuffs

## Goals / Non-Goals

**Goals:**
- Remove the dependency/requires system entirely - all buffs activate immediately upon purchase
- Replace tooltip-based detection with tag-based detection using the existing `get_buffs_by_tag()` API
- Unify debuff config into a single `debuff.json` with a `severity` field
- Make elite and boss slimes randomly generate debuffs from appropriate severity pools
- Remove duplicate curse debuff entries (keep normal versions with severity marking)
- Minimize code changes while achieving clean removal of deprecated systems

**Non-Goals:**
- Rebalancing buff prices or numeric effects (out of scope for this change)
- Adding new buffs or debuffs (only restructuring existing ones)
- Changing the family/overlord system mechanics
- Modifying the buff pipeline execution order or lifecycle types
- Changing UI layout or visual design of buff/debuff icons

## Decisions

### Decision 1: Delete `requires` entirely rather than making it optional

**Choice**: Remove `requires` field from all buff.json entries and all related code.

**Rationale**: The dependency system serves as a forced tutorial - "you must buy X before Y." In practice, this creates friction: if a player sees `tide_crusher` in the shop but can't afford `slime_plus_one` first, they see a dimmed, unusable card. The shop already provides natural build paths through rarity and pricing. Removing requires lets players buy any buff in any order, which is more fun and removes significant code complexity.

**Alternative considered**: Keep `requires` as a soft suggestion (warning text but no mechanical gate). Rejected because it still requires maintaining the dormant infrastructure and adds UI complexity for minimal benefit.

### Decision 2: Use `get_buffs_by_tag()` for score_shield detection

**Choice**: Add `"score_shield"` tag to the `score_shield` buff in `buff.json`, then replace `_has_score_shield()` in all 3 debuff scripts with `BuffSystem.get_buffs_by_tag("score_shield").size() > 0`.

**Rationale**: The `get_buffs_by_tag()` API already exists and is used for classification. Using it for functional detection is its intended purpose. This eliminates the fragile string search and makes the relationship between `score_shield` and the debuffs that check for it explicit through the tag system.

**Alternative considered**: Add a dedicated `has_buff(buff_id: String) -> bool` method to BuffSystem. Rejected because it duplicates the existing tag query functionality and doesn't provide additional value - if we need buff_id queries in the future, we can add them then.

### Decision 3: `severity` field replaces `is_curse_debuff` and `boss_debuff.json`

**Choice**: Add `"severity": "normal"` or `"severity": "curse"` to debuff entries in `debuff.json`. Delete `boss_debuff.json` and merge its unique entries (`attack_score_down`, `fragile`) into `debuff.json` with `"severity": "curse"`.

**Rationale**: The current three-tier system (normal/curse/boss) is confusing because:
- Curse debuffs duplicate normal ones with minimal or no difference
- Boss debuffs are in a separate file for no structural reason
- The `is_curse_debuff` boolean doesn't scale to more severity levels

Using `severity` as a string field is forward-compatible (can add `"extreme"` or other levels later) and makes the generation logic clear: elite slimes pick from `"curse"` pool, boss slimes pick from `"curse"` pool (with potential for boss-specific weighting in the future).

**For the 4 curse duplicates**:
- `current_score_down` (curse): -3% per turn vs normal -2% → keep normal version at -2%, curse version gets a separate entry with -3% and `severity: "curse"` (they already have different effects so both entries stay, but the curse entry gets proper `severity` field)
- `target_score_up` (curse): +1%/turn, identical to normal → **remove the curse duplicate** (zero difference)
- `move_down` (curse): -1, identical to normal → **remove the curse duplicate** (zero difference)
- `dice_decay` (curse): -1 every turn vs normal -1 every even turn → different effect, keep as separate entry with `severity: "curse"`

Wait - re-reading the actual config, the normal `dice_decay` tooltip says "每偶数回合所有点数基础分-1（最低1）" while the curse says "每回合所有点数基础分-1". But looking at the actual `debuff.json`, both entries point to the same script `dice_decay_buff.gd`. The curse variant just has different tooltip text. This means the actual game logic doesn't distinguish between them - they use the same script. This is a bug - the curse version should use a different script or parameter.

**Decision for dice_decay**: Since both normal and curse use the same script, and the script only implements the normal behavior (even turns only), the curse version doesn't actually work differently. We'll keep the normal `dice_decay` and add `severity: "normal"`. If a stronger version is needed later, it can be added as a new entry with a different script.

Actually, re-examining: the debuff.json has TWO entries for `dice_decay` with the same `debuff_id`:
1. Normal: `"debuff_type": "pre_enemy_turn_buff"`, tooltip: "每偶数回合所有点数基础分-1（最低1）"
2. Curse: `"debuff_type": "pre_hero_turn_buff"`, tooltip: "每回合所有点数基础分-1", `is_curse_debuff: true`

They have **different timing** (pre_enemy_turn vs pre_hero_turn) and **different tooltips**. But they share the same `debuff_id` ("dice_decay") and same script. The duplicate `debuff_id` is itself a data integrity issue. For the merge, we'll give the curse version a unique `debuff_id` like `dice_decay_curse`.

**Final debuff merge plan**:
- Remove curse duplicates of `target_score_up` and `move_down` (identical effects)
- Keep `current_score_down` curse as separate entry with `severity: "curse"` (different effect: -3% vs -2%)
- Keep `dice_decay` curse as `dice_decay_curse` with `severity: "curse"` (different timing)
- Merge `attack_score_down` and `fragile` from `boss_debuff.json` into `debuff.json` with `severity: "curse"`
- All other debuffs get `severity: "normal"`

### Decision 4: Boss slime random debuff generation

**Choice**: Boss slimes randomly pick 1-2 debuffs from the `"curse"` severity pool instead of using hardcoded `boss_debuff_ids` from stage config.

**Rationale**: The current `boss_debuff_ids` system requires every stage config to explicitly list which debuffs the boss applies. This is rigid - if a new curse debuff is added, all stage configs must be updated. Random selection from the curse pool is more maintainable and creates variety across runs.

**Alternative considered**: Keep `boss_debuff_ids` as an override for specific stages. Rejected because it adds complexity for a feature that isn't needed yet. If specific stage debuff targeting is needed later, it can be added as an optional field.

## Risks / Trade-offs

- **[Balance]** Removing requires means players can buy high-tier buffs (tide_crusher, crisis_power, etc.) without prerequisites → Mitigation: These buffs already have high prices (7-9 coins) and threshold conditions (≥8 slimes, HP≤2) that naturally gate their effectiveness. A player who buys `tide_crusher` without `slime_plus_one` still won't get much value because they won't reach 8 slimes easily.

- **[Balance]** Random boss debuff generation could give easier or harder debuffs by chance → Mitigation: The curse severity pool is curated; all curse debuffs are designed to be roughly equivalent in impact. If specific bosses need specific debuffs, stage config can be extended later.

- **[Migration]** Existing save data may reference `requires` or `is_curse_debuff` fields → Mitigation: The Buff class constructor uses `meta.get("requires", [])` which defaults to empty if missing. Save compatibility isn't affected since buff state is reconstructed from config each run.

- **[Code removal]** Removing dormant/awaken code means the 3 test cases in `test_buff_system.gd` that verify dormant behavior need to be removed → Mitigation: Tests should be cleaned up to match the new system; the removed functionality doesn't need tests.

- **[dice_decay_curse]** Creating a new `dice_decay_curse` entry means we need to verify or create a separate script that implements "every turn" decay instead of "every even turn" → Mitigation: If the current `dice_decay_buff.gd` only implements even-turn logic, the curse variant should use a parameter or a new script. Need to verify the script's actual behavior during implementation.