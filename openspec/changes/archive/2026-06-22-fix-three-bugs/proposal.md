## Why

游戏中存在三个影响体验的 bug：史莱姆迁徙 debuff 导致逐个顺序移动（应为同时移动）、移动力+1 buff 购买后报错/异常、破釜沉舟扣血后得分加成因 int() 截断而失效。这些问题直接影响核心玩法循环，需要优先修复。

## What Changes

- **Bug 1 - 史莱姆同时移动**：将 `slime_move_ai()` 和 `_move_elite_boss_slimes()` 从"逐个等待完成"改为"批量设置目标 + 统一等待全部完成"，并解决目标冲突检测问题
- **Bug 2 - 移动力+1 buff 购买报错**：排查并修复移动力+1 buff（swift 系列）购买时的报错，可能涉及 `_set_buff()` 中 ALWAYS 生命周期硬编码与 `pre_hero_turn_buff` 时序的兼容性问题
- **Bug 3 - 破釜沉舟得分加成失效**：修复 `int(once_total_score * 0.35)` 在低分时截断为 0 的问题，并补充飘字特效让玩家能感知到加成生效

## Capabilities

### New Capabilities
- `simultaneous-slime-movement`: 史莱姆同时移动机制，替代当前的逐个顺序移动
- `scorched-earth-bonus-fix`: 破釜沉舟得分加成修复，包括 int 截断和飘字特效

### Modified Capabilities
<!-- 无现有 spec 需要修改 -->

## Impact

- `scripts/game_manager.gd`: `slime_move_ai()`、`_move_elite_boss_slimes()` 需要重构为批量模式；`_set_buff()` 可能需要调整生命周期处理
- `scripts/skill_system.gd`: 破釜沉舟加成计算需要修复截断问题和补充飘字
- `scripts/buff/scorched_earth_buff.gd`: 可能需要配合调整加成标记逻辑
- `scripts/slime_small.gd`: `_process()` 中移动逻辑无需改动，但需验证同时移动时的碰撞检测
