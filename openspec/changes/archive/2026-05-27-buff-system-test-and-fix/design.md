## Context

The project is a Godot 4 rogue-like SLG game with a buff system consisting of:
- **52 buff/debuff implementations** in `scripts/buff/`
- A central `buff_system.gd` autoload managing 5 timing categories × 4 persistence types (ONCE/STAGE/ALWAYS/ELITE)
- JSON config (`config/buff.json`) defining buff metadata, families, tags, and dependencies
- A `Buff` base class (`scripts/buff/buff.gd`) providing `set_buff()`, `process_buff()`, `clear_buff()` lifecycle
- 6 family hierarchies (swarm, coin, resonance, combo, desperation, vitality) each with an "overlord" legendary buff
- A dormant/requires system where buffs can be registered but inactive until prerequisites are purchased

**Current state**: No formal testing exists. Bugs have been identified through code review. The buff system is tightly coupled to runtime game state (`Current` singleton, `game_manager`, `EventBus`) making isolated testing difficult.

## Goals / Non-Goals

**Goals:**
- Fix all identified bugs in buff implementations (tooltip mismatches, formula errors, missing cleanup, logic errors)
- Establish GUT-based test infrastructure for the buff system
- Create comprehensive test cases covering normal, edge, and boundary conditions for each buff
- Ensure buff lifecycle (set → process → clear) is correct for all buffs
- Verify family overlord multiplier logic works correctly
- Verify dormant/requires awakening works correctly

**Non-Goals:**
- Refactoring the buff system architecture (keep existing pattern)
- Adding new buff types or changing game balance design intent
- Testing non-buff game systems (combat flow, UI, etc.)
- Changing the buff_system.gd pipeline execution order

## Decisions

### 1. GUT over GDUnit for testing framework
**Decision**: Use GUT (Godot Unit Test) addon
**Rationale**: GUT is the most widely-used Godot testing framework, well-documented, supports async testing (needed for `await` in buff processing), and integrates with Godot editor. GDUnit is newer but less mature.
**Alternatives**: GDUnit — rejected due to less community support and documentation

### 2. Test isolation strategy: Mock Current/game_manager
**Decision**: Create a `BuffTestHelper` script that mocks `Current`, `game_manager`, `SceneManager`, and `EffectManager` for isolated buff testing
**Rationale**: Buff scripts directly reference `Current.total_score`, `Current.all_enemy_array`, etc. Without mocking, tests would need a full game runtime. Mocking enables fast, deterministic tests.
**Alternatives**: Running tests in-game via debug panel — rejected because it's manual and non-reproducible

### 3. Bug fix approach: Minimal per-buff fixes
**Decision**: Fix each bug individually, preserving existing code patterns
**Rationale**: Shotgun refactoring would introduce more risk. Each buff fix should be isolated and verifiable.
**Alternatives**: Mass refactor all buff scripts to a unified pattern — rejected as too risky for this scope

### 4. Tooltip fix strategy: Align code with tooltip intent
**Decision**: When tooltip and code disagree, fix the **code** to match the tooltip (tooltip = design intent)
**Rationale**: Tooltips represent what the player was promised. Code should deliver that promise. Exceptions: if tooltip is clearly wrong (e.g., "第一回合结束不增加回合数" name vs "第一回合不会增加回合数" tooltip), clarify with designer.
**Alternatives**: Fix tooltips to match code — rejected because that changes player-facing promises

### 5. clear_buff cleanup: Add proper cleanup for all buffs that modify state
**Decision**: Every `set_buff()` that modifies game state MUST have corresponding cleanup in `clear_buff()`
**Rationale**: Missing cleanup causes state leaks across stages. Defense, movement, HP, max_power, power_slime_num changes must all be reversible.

## Risks / Trade-offs

- **[Risk] Formula changes alter game balance** → Mitigation: Document each change precisely; only fix clear bugs (tooltip mismatches), don't redesign intended formulas
- **[Risk] Mock setup complexity** → Mitigation: Start with simple buff tests that don't need full mocking; add mocks incrementally
- **[Risk] async `await` in process_buff makes testing harder** → Mitigation: GUT supports `await` testing via `yield_for()` and `yield_to()`
- **[Risk] fragile_buff defense restoration may conflict with other defense changes during stage** → Mitigation: `_defense_before_fragile` captures pre-fragile defense, restoration is safe if no other defense changes occurred; but if they did, restoration could be wrong — this is an existing design limitation, not introduced by our fix
- **[Trade-off] Testing only buff logic, not visual effects** → We skip testing EffectManager calls and UI elements, focusing on game state changes