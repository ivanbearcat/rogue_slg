## Context

当前游戏在关卡切换时不清空史莱姆。`_on_stage_clear_button_pressed` 处理过关逻辑后进入商店，商店关闭后直接进入新关卡的 `_turn_process`，而 `_turn_process` 中的 `_pre_create_slime()` 会在已有史莱姆周围（距离 ≤ 3）继续添加新史莱姆。这导致史莱姆逐关累积。

关键代码路径：
- 过关：`_on_stage_clear_button_pressed` → 商店 → 商店关闭 → `stage_change_effect` → `_turn_process`
- 回合循环：`_turn_process` → `_turn_clean` → `_create_slime` → `_pre_create_slime` → ...
- `Current.all_enemy_array` 是 `$"/root/game_manager/enemys".get_children()` 的 getter，始终反映 `enemys` 节点的实时子节点

## Goals / Non-Goals

**Goals:**
- 每关开始时清空所有史莱姆，然后重新生成初始史莱姆
- 保持现有回合内史莱姆生成逻辑不变（每回合仍会 `_pre_create_slime` 添加新史莱姆）
- 确保清空操作不会导致引用悬空或状态不一致

**Non-Goals:**
- 不改变回合内的史莱姆生成数量（`slime_create_num` 的逻辑不变）
- 不改变史莱姆的类型分布或生成算法
- 不修改 buff 系统对史莱姆数量的依赖逻辑

## Decisions

### 1. 清空时机：在 `_on_stage_clear_button_pressed` 中商店关闭后、`stage_change_effect` 之前

**选择**: 在商店关闭后、关卡切换效果播放前执行清空。

**理由**:
- 商店阶段玩家仍在查看 buff，此时清空史莱姆不影响商店操作
- `stage_change_effect` 提供视觉遮罩，可以掩盖清空→重新生成的过程
- 清空后 `_turn_process` 中的 `_pre_create_slime` 会自然走"无已有史莱姆"的 else 分支（在排除英雄位置和边缘的整个棋盘上随机放置）

**备选方案**: 在 `_turn_process` 开头清空 — 不可取，因为 `_turn_process` 每回合都调用，会导致每回合都清空史莱姆。

### 2. 清空方式：遍历 `enemys` 子节点并 `queue_free`

**选择**: 直接遍历 `enemys.get_children()` 并对每个子节点调用 `queue_free()`。

**理由**:
- `queue_free` 是 Godot 标准的节点删除方式，会在帧末安全移除
- `Current.all_enemy_array` 是 getter，删除子节点后自动返回空数组
- 无需手动维护数组，现有 getter 机制天然支持

**备选方案**: 使用 `remove_child` 保留节点 — 不需要，史莱姆不需要在关卡间复用。

### 3. 状态重置：清空时同步重置相关追踪变量

**选择**: 清空史莱姆时重置以下状态：
- `Current.slime_die_sum = 0`
- `Current.last_slime_create_array = []`
- `Current.killed_power_slime = false`
- `Current.killed_coin_slime = false`
- 清除所有网格的 `warning.visible = false`

**理由**: 这些状态追踪的是当前关卡内的史莱姆信息，关卡切换后应归零。如果不重置，`last_slime_create_array` 可能引用已被 `queue_free` 的节点。

### 4. 清空网格 warning 标记

**选择**: 遍历 `grids.get_children()` 将所有 `warning.visible` 设为 `false`。

**理由**: 上一关的 `_pre_create_slime` 设置了 warning 标记预告史莱姆出生位置，关卡切换后这些标记已失效。

## Risks / Trade-offs

- **[风险] `queue_free` 是延迟删除** → 在同一帧内 `all_enemy_array` 可能仍包含旧史莱姆。缓解：在 `_pre_create_slime` 之前调用 `await get_tree().process_frame` 确保删除完成，或者在清空后直接调用 `_slime_create_array.clear()` 并跳过对 `all_enemy_array` 的依赖检查。
- **[风险] Buff 引用已删除史莱姆** → `last_slime_create_array` 中的引用在 `queue_free` 后变为无效。缓解：清空时同步重置 `last_slime_create_array`。
- **[权衡] 第一关不清空** → 游戏初始 `_ready` 中已经正确生成了史莱姆，无需清空。清空逻辑仅在 `count_stage > 1` 时执行（即从第二关开始）。
