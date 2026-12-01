## Context

当前游戏有三个影响核心玩法的 bug 需要修复：

1. **史莱姆顺序移动**：`slime_move_ai()` 和 `_move_elite_boss_slimes()` 在 for 循环内使用 `while await` 逐个等待史莱姆移动完成，导致视觉上史莱姆一个接一个移动，而非同时移动
2. **移动力+1 buff 购买报错**：swift 系列的移动力+1 buff（疾风连击/残影疾步/旺盛疾跑/英雄冲锋）购买时可能报错，需要排查具体原因
3. **破釜沉舟加成失效**：`int(once_total_score * 0.35)` 在低分时截断为 0，且缺少飘字特效导致玩家无法感知加成

## Goals / Non-Goals

**Goals:**
- 史莱姆迁徙 debuff 和精英/BOSS移动时，所有史莱姆同时开始移动（视觉上间隔极短）
- 移动力+1 buff 购买后正常工作，不报错
- 破釜沉舟扣血后，得分加成正确生效且玩家能看到视觉反馈

**Non-Goals:**
- 不重写 buff 管线架构
- 不修改史莱姆的移动速度（15 * delta）
- 不修改破釜沉舟的加成比例（0.35）或触发条件（HP>2）

## Decisions

### Decision 1: 史莱姆同时移动 — 两阶段模式

**选择**：将"设置目标→等待完成→下一个"改为"批量设置目标→统一等待全部完成"

**替代方案**：
- A) 给每个史莱姆添加随机延迟（0-0.1s）再开始移动 → 视觉上有错落感但不完全同时
- B) 使用 Tween 并行动画 → 需要重构移动机制，改动过大

**选择两阶段模式的原因**：改动最小，逻辑清晰，且 `Current.has_move_slime` 已经是现成的"是否有史莱姆在移动"检测器。

**冲突检测**：同时移动时，多个史莱姆可能选择同一目标格子。解决方案：
1. 第一阶段：按顺序计算每个史莱姆的可移动格子（排除已被其他史莱姆占用的目标），但**不等待移动完成**
2. 第二阶段：统一等待所有 `target_position` 归零

这与当前逻辑一致——`target_grid_index_array` 在计算时就已经排除了冲突，只是不再等待每个史莱姆移动完成。

### Decision 2: 破釜沉舟加成 — 使用 roundi() 替代 int()

**选择**：将 `int(once_total_score * 0.35)` 改为 `roundi(once_total_score * 0.35)`

**替代方案**：
- A) 使用 `ceil()` → 即使极低分也会给1点加成，可能过于慷慨
- B) 使用 `maxi(1, roundi(...))` → 保证至少1点加成，但改变了设计意图

**选择 roundi() 的原因**：`roundi()` 更公平（0.5以上进位），且当 `once_total_score >= 2` 时就能产生加成（`roundi(2 * 0.35) = roundi(0.7) = 1`），而 `int()` 需要 `once_total_score >= 3` 才行。

### Decision 3: 破釜沉舟飘字特效

**选择**：在 `skill_system.gd` 中，破釜沉舟加成生效时添加飘字特效（与 `last_stand_buff` 一致的模式）

### Decision 4: 移动力+1 buff 报错排查

**选择**：先运行游戏实际触发购买，观察 Godot 控制台错误信息，再针对性修复

**可能原因**：
- `_set_buff()` 硬编码 `ALWAYS` 生命周期导致时序问题
- `buff_meta` 中缺少某些键
- `Current.hero` 在特定时机为 null

## Risks / Trade-offs

- **[史莱姆同时移动后碰撞检测]** → 当前 `target_grid_index_array` 在计算阶段已排除冲突，风险低。但需验证：同时移动时 `reset_astar_solid()` 在 `slime_small.gd` 中的调用时序是否正确（每个史莱姆到达后都会调用）
- **[roundi() 改变了加成数值]** → 对于 `once_total_score = 1`，`roundi(0.35) = 0` 仍然不加成（与 int 一致）；对于 `once_total_score = 2`，`roundi(0.7) = 1`（int 为 0）。这是合理的改进
- **[移动力+1 buff 报错原因未确认]** → 需要先复现再修复，可能需要用户配合提供错误信息
