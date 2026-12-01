# Fix Transition Swallows Intro Animations

## Why

从选人界面进入战局时，`SceneTransition` 等待的就绪信号 `stage_start` 目前在 `game_manager` 初始化链**末尾**（`_turn_process` 之后）才发出，导致关卡横幅动画（`stage_change_effect`，约 1.6s）和首回合史莱姆上板丢骰子动画（`_create_slime`，约 1s+）全部在不透明帘子后面播完；帘子拉开时玩家只能看到静止的定格画面。中途换关（game_manager.gd:2033-2037）同样的 `stage_start` 语义是"演出即将开始"，前于演出发出，玩家能看到横幅——首进战局是两处语义不一致中错误的一处。

## What Changes

- `game_manager.gd` 首次进战局初始化链中，`EventBus.event_emit("stage_start")` 从 `_turn_process()` 之后（现 388 行附近）移至 `EffectManager.stage_change_effect()` 之前，与中途换关（2033 行）的顺序/语义对齐：结构初始化（格子/英雄）完成 → 发出 `stage_start` → 横幅动画 → 史莱姆生成丢骰子（对玩家可见）。
- `scene_transition.gd` 将 `ready_event` 的 `EventBus.subscribe` 提前到 `change_scene()` 之前调用，防止提前发出的 `stage_start`（在 `_ready` 同步段内）在订阅建立前飘过导致等待满 8s 超时；收到信号后照旧取消订阅。
- 首进战局的帘子拉开窗口（0.3s 停顿 + 0.8s 拉开，共 1.1s）与横幅动画（1.6s）重叠，玩家在拉帘过程中即可看到横幅弹出、随后全程可见横幅收起与史莱姆丢骰子。

## Capabilities

### New Capabilities

- `scene-transition-intro-performance`: 首次进战局的场景转场与开场演出时序契约——转场帘子在战场结构就绪后即开始拉开，关卡横幅与首回合史莱姆丢骰子等开局演出必须发生在帘子拉开期间或之后（对玩家可见），不被转场遮挡吞掉。

### Modified Capabilities

<!-- 无：不改变 slime-spawn / turn-process 等既有能力的对外行为，仅调整首进战局的 emit 时序与转场订阅时机 -->

## Impact

- **代码**：`scripts/game_manager.gd`（`_ready()` 初始化链中 emit 位置移动）、`scripts/autoload/scene_transition.gd`（订阅时机前置）。
- **事件系统**：`stage_start` 事件首个订阅者（`telemetry.gd` 全局订阅）不受影响，时间戳口径变为"新关卡演出开始前"，且与中途换关路径一致；`SceneTransition` 的订阅窗口向前扩展到 `change_scene` 之前，期间无其他 `stage_start` 触发源（中途换关需要玩家操作后才可能发生），无重复/误触发风险。
- **玩家可见行为**：首进战局开场从"静止画面"变为"拉帘 + 关卡横幅 + 史莱姆丢骰子"连续演出。
- **风险点**：若订阅前置遗漏或 emit 位置放错，转场将等满 `MAX_WAIT_TIME=8s` 超时——实现后必须实测首进战局转场时长与演出可见性验证。
