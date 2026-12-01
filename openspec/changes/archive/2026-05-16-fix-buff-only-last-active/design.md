## Context

当前游戏有一个出生锁定系统（`_apply_spawn_lock` / `_apply_point_lock`），用于保证每回合生成的史莱姆中至少有1个对应颜色/点数的骰子。颜色锁定在预生成阶段替换场景，点数锁定记录待修改的骰子帧索引到`_pending_point_locks`数组。

当前流程（`_turn_process`）：
1. `_turn_clean()` — 清理回合状态
2. `_create_slime()` — 生成当前回合史莱姆，设置随机骰子帧，调用`_apply_point_lock()`
3. `_pre_create_slime()` — 预生成下一回合史莱姆，调用`_apply_spawn_lock()`设置`_pending_point_locks`

**Bug根因**：`_apply_point_lock()`使用`Current.last_slime_create_array`来查找要修改的史莱姆，但该数组跨回合累积（仅在`_clear_all_slimes()`关卡切换时清空），导致锁定帧被应用到旧回合的史莱姆而非当前回合新生成的史莱姆。

具体表现：当有多个点数锁定buff时，`lock_idx`从0开始递增，`spawned_slimes[0]`是历史最久的史莱姆（来自最早回合），锁定帧被错误地应用到这些旧史莱姆上。如果旧史莱姆已被杀死（`queue_free()`），则被过滤掉，但存活的最旧史莱姆仍会被优先修改，导致新史莱姆的骰子帧未被正确设置。

## Goals / Non-Goals

**Goals:**
- 修复`_apply_point_lock()`，使其只修改当前回合新生成的史莱姆
- 确保多个点数锁定buff同时激活时，每个锁定都能正确生效
- 保持`Current.last_slime_create_array`的语义清晰：仅包含当前回合生成的史莱姆

**Non-Goals:**
- 不重构buff系统架构
- 不修改颜色锁定buff的实现（颜色锁定在预生成阶段替换场景，不涉及`_apply_point_lock`）
- 不修改`_apply_spawn_lock`的逻辑

## Decisions

### D1: 在`_create_slime()`开始时清空`Current.last_slime_create_array`

**选择**: 在`_create_slime()`阶段1之前清空`Current.last_slime_create_array = []`

**理由**: 这是最小改动方案，确保`Current.last_slime_create_array`只包含当前回合生成的史莱姆。`_apply_point_lock()`无需修改其查找逻辑，因为`Current.last_slime_create_array`已经只包含正确的史莱姆。

**替代方案**:
- 将`spawned_enemies`局部变量传递给`_apply_point_lock()` — 需要修改函数签名，侵入性稍大
- 在`_turn_clean()`中清空 — 语义上不够清晰，因为`_turn_clean()`是回合清理，而`last_slime_create_array`是生成相关的状态

**风险**: `Current.last_slime_create_array`的其他读取方可能依赖其跨回合累积的行为。经搜索，该数组仅用于`_apply_point_lock()`和`_clear_all_slimes()`，因此清空是安全的。

### D2: `_apply_point_lock()`保持使用`Current.last_slime_create_array`

**选择**: 不修改`_apply_point_lock()`的查找逻辑

**理由**: 配合D1，`Current.last_slime_create_array`在`_create_slime()`开始时已清空，后续append的史莱姆就是当前回合的，`_apply_point_lock()`自然只操作当前回合的史莱姆。

## Risks / Trade-offs

- **[其他代码依赖`last_slime_create_array`的累积行为]** → 已搜索确认该数组仅在`_apply_point_lock()`和`_clear_all_slimes()`中使用，风险极低
- **[颜色锁定buff的`_apply_spawn_lock`也操作`_slime_create_array`]** → 颜色锁定在预生成阶段替换场景，不影响`last_slime_create_array`的清空时机