## Context

当前 `game_manager.gd` 中的史莱姆生成流程为两阶段：

1. **预生成阶段** `_pre_create_slime()`：计算可用格子、随机选取位置、实例化场景节点放入 `_slime_create_array`，并在对应格子显示 warning 标记
2. **正式生成阶段** `_create_slime()`：遍历 `_slime_create_array`，逐个执行：
   - `enemys.add_child(enemy)` — 加入场景树
   - `while enemy not in Current.all_enemy_array: await` — 等待节点注册
   - `await _roll_dice(enemy)` — 播放1秒掷骰动画并等待完成

问题在于第2步是严格串行的：3个史莱姆需要3秒，6个（后期翻倍）需要6秒。

## Goals / Non-Goals

**Goals:**
- 所有预生成的史莱姆在同一帧内加入场景树
- 所有骰子动画同时播放，总等待时间约1秒
- 保持 `_apply_point_lock()` 和后续 buff 逻辑的调用时序不变
- `_create_slime_on_margin_grid()` 同样改为并行

**Non-Goals:**
- 不改变 `_pre_create_slime()` 的预生成逻辑
- 不改变 `_roll_dice()` 的单次动画时长（仍为1秒）
- 不改变出生锁定（spawn lock）的匹配规则
- 不涉及史莱姆移动 AI 的并行化

## Decisions

### Decision 1: 批量 add_child + 统一等待注册

**选择**: 先循环批量 `add_child`，再统一 `await` 等待所有节点注册到 `Current.all_enemy_array`

**替代方案**: 使用 `get_tree().process_frame` 等一帧后所有节点自然注册

**理由**: `process_frame` 更简洁，因为 `add_child` 后节点会在同一帧的 `_ready` 中注册自己，等一帧即可保证全部就绪。避免了手动 while 循环逐个等待。

### Decision 2: 并行掷骰 — 触发所有动画后统一 await 1秒

**选择**: 循环触发所有史莱姆的 `dice.play("roll")` 和 `animated_sprite_2d.play("roll")`，然后 `await Tools.time_sleep(1)` 统一等待，最后批量停止动画并设置随机帧

**替代方案**: 用多个协程并发 await `_roll_dice()`

**理由**: GDScript 中并发 await 多个协程需要额外管理，而动画本身是引擎驱动的——只要 `play()` 被调用，动画就会自动进行。统一等待1秒后批量 `stop()` + `set_frame_and_progress()` 更简单、更可控。

### Decision 3: `_roll_dice` 保持原接口不变

**选择**: `_roll_dice()` 函数签名和行为不变（仍可单独 await），在 `_create_slime` 中内联批量逻辑而非修改 `_roll_dice`

**理由**: `slime_reroll` 等其他调用方仍依赖逐个 await `_roll_dice()` 的行为，修改其接口会引入不必要的风险。

## Risks / Trade-offs

- **[时序敏感]** `_apply_point_lock()` 依赖 `Current.last_slime_create_array` 中的节点已全部在场景树中 → 通过 `await get_tree().process_frame` 保证所有 `add_child` 生效后再调用
- **[动画截断]** 统一等待1秒后批量 `stop()` 可能截断仍在播放的动画 → 1秒与原 `_roll_dice` 的 `await Tools.time_sleep(1)` 一致，不会更早截断
- **[边缘生成]** `_create_slime_on_margin_grid()` 目前只预生成，正式生成仍走 `_create_slime()`，改动范围可控