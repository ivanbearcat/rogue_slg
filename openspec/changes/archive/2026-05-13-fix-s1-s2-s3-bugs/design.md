## Context

Three independent bugs affecting core gameplay:

1. **S1 - Pre-attack buff disabled**: `skill_system.gd:46` has `#EventBus.event_emit("do_pre_attack_buff")` commented out. Additionally, `buff_system.gd`'s `do_pre_attack_buff()` is just `pass` and `set_pre_attack_buff()` is a commented-out stub. This means the entire pre-attack buff lifecycle is non-functional — no buff can modify game state before an attack resolves.

2. **S2 - Turn button permanently disabled**: `game_manager.gd`'s `skill_attack()` function has `#turn_button.disabled = false` commented out. If the attack flow is interrupted (e.g., by a crash, an await that never resolves, or an edge case), the turn button stays disabled forever, soft-locking the game.

3. **S3 - Temp files in scenes/**: The `scenes/` directory contains 14+ `.tmp` files (editor crash recovery artifacts like `her1549.tmp`, `main.tscn*.tmp`). These pollute the project, confuse file listings, and could interfere with editor operations.

## Goals / Non-Goals

**Goals:**
- Restore the pre-attack buff lifecycle so buffs can execute before attacks
- Ensure the turn button is always re-enabled after skill_attack completes
- Clean up all .tmp files and prevent future accumulation

**Non-Goals:**
- Refactoring buff_system architecture (that's M2 in the mid-term roadmap)
- Adding new buff types or content
- Refactoring game_manager.gd structure (that's S5)
- Fixing other bugs from the evaluation (S4-S7, M1-M8)

## Decisions

### D1: Pre-attack buff implementation pattern
**Decision**: Mirror the existing `do_post_attack_buff` pattern exactly for `do_pre_attack_buff`.

**Rationale**: The post-attack buff lifecycle is already working correctly with `set_post_attack_buff` → `do_post_attack_buff` → process ONCE/STAGE/ALWAYS arrays. Using the same pattern ensures consistency and minimal risk. The existing arrays (`pre_attack_buff_once`, `pre_attack_buff_stage`, `pre_attack_buff_always`) are already declared in `buff_system.gd` but never populated.

**Alternative considered**: Creating a generic buff dispatch system. Rejected — too much scope creep for a bug fix.

### D2: Turn button safety in skill_attack
**Decision**: Uncomment the existing `turn_button.disabled = false` line in `skill_attack()` and add a defensive re-enable at the end of the function.

**Rationale**: The line was intentionally written but commented out. Simply uncommenting it restores the original intent. Adding a defensive re-enable at the function's end ensures the button is always restored even if an intermediate await fails.

**Alternative considered**: Using a try-finally pattern. Rejected — GDScript doesn't have try-finally; the defensive re-enable approach achieves the same result.

### D3: Temp file cleanup approach
**Decision**: Delete all .tmp files manually and add `*.tmp` to `.gitignore`.

**Rationale**: These are editor crash artifacts with no useful content. `.gitignore` prevents future accumulation. The pre-commit hook already handles whitespace but doesn't cover .tmp files.

**Alternative considered**: Adding .tmp cleanup to the pre-commit hook. Rejected — .tmp files shouldn't exist in the repo at all; .gitignore is the correct solution.

## Risks / Trade-offs

- **[Risk] Pre-attack buffs might have unintended side effects** → Mitigation: The buff arrays are already declared and empty; no existing buff uses `pre_attack_buff` type in the JSON configs, so activating the lifecycle has zero immediate gameplay impact. It only enables the *capability* for future buffs.
- **[Risk] Uncommenting turn_button.disabled = false might cause double-enabling** → Mitigation: Setting `disabled = false` when it's already `false` is a no-op in Godot — no risk.
- **[Risk] Deleting .tmp files might remove useful editor state** → Mitigation: These are crash recovery files from previous sessions; they have no useful content and are not referenced by any scene or script.