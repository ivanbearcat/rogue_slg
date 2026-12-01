# Design: Fix Transition Swallows Intro Animations

## Context

- `SceneTransition`（autoload，CanvasLayer layer=128，不透明帘）通过 `transition_to(view, &"stage_start")` 等待就绪信号后才拉开帘子。
- `game_manager._ready()` 当前时序：格子/英雄初始化（同步）→ `await EffectManager.stage_change_effect()`（横幅 ~1.6s，被帘子遮挡）→ `_pre_create_slime()` → `await _turn_process()`（内含 `_create_slime` 史莱姆丢骰子 ~1s+，被帘子遮挡）→ `event_emit("stage_start")`。
- 中途换关路径（`_ready` 之外，game_manager.gd:2033-2045）已采用"emit `stage_start` → `_pre_create_slime()` → `stage_change_effect()`"顺序，玩家可见横幅，为本设计的目标参照。
- `stage_start` 的其他订阅者仅 `telemetry.gd`（全局常驻订阅），无受影响风险。

## Goals / Non-Goals

**Goals:**

- 首进战局的 `stage_start` 提前到开场演出之前，使拉帘与演出并行。
- 消除两处 `stage_start` emit 位置的语义不一致。
- 订阅时机保证提前发出的信号不丢。

**Non-Goals:**

- 不修改 `scene_transition.gd` 的铺帘/拉帘时长、加载骰子 UI 等既有转场表现。
- 不修改 `stage_change_effect` / `_create_slime` 动画本身的时长与内容。
- 不为"首进"新增专用事件或转场层 ↔ game_manager 的新耦合面。
- 中途换关（局内过关路径）与精英/BOSS 生成流程保持现状。

## Decisions

### D1: 移动既有 `stage_start` emit，而非新增事件

将 `_ready()` 中的 `EventBus.event_emit("stage_start")`（现 388 行附近）移至 `await EffectManager.stage_change_effect()` 之前；emit 语句向前移动而不是删除后重发。

- 理由：中途换关同信号已具有"演出前发出"语义，本改动是**对齐**而非重新定义；telemetry 口径随之统一（"新关卡演出开始前"）。
- 备选（放弃）：新增 `stage_scene_ready` 专供转场等待、`stage_start` 保持原位——引入双事件维护成本且语义分裂，收益仅为 telemetry 时间戳不变。

### D2: `scene_transition.gd` 订阅前置到 `change_scene()` 之前

```gdscript
## 4) 切换场景 之前
if ready_event != &"":
    _stage_ready = false
    EventBus.subscribe(ready_event, _on_stage_ready)
var new_scene := SceneManager.change_scene(view_name)
## 等待就绪信号（订阅已在切换前建立）
```

收发匹配（subscribe ↔ unsubscribe 成对逻辑、`_stage_ready` 复位、超时强制拉开）保持原样，仅订阅时机前置。

- 理由：`change_scene()` 同步触发 `_ready()`，新 emit 位置位于 `_ready` 同步段——若订阅仍发生在 `change_scene` 之后，信号在订阅建立前飘过，转场等待打满 `MAX_WAIT_TIME=8s` 超时（灾难性回退）。订阅前置后信号窗口为 `[change_scene 之前, 收到/超时]`，且窗口内无其他 `stage_start` 触发源（中途换关需要玩家过关操作后才可能触发），无误订阅风险。
- 备选（放弃）：emit 前插 `await get_tree().process_frame` 让 `_ready` 推迟到订阅之后——给初始化链增加人为延迟，且依赖调用方细节；订阅前置更根本。

### D3: 开场演出时序不额外延后，直接与拉帘重叠

移动 emit 后时间线：`stage_start` 发出 → 转场侧等待 0.3s 停顿 + 0.8s 拉开帘（共 1.1s）；game_manager 侧横幅动画 1.6s 同时启动。玩家在拉帘过程中看到横幅弹出（约后 0.8s 完全可见），横幅收起后 `_turn_process` 的史莱姆丢骰子全程可见。

- 理由：该节奏与中途换关"横幅一出就播"的观感一致；转场拉开的 TransCubic 曲线前段变化快，横幅 0.2s 展开期基本处于帘子拉开的间隙扩大阶段，观感可接受。
- 备选（保留为调优项）：实测若横幅前 0.3s 被帘子半遮影响观感，可在首进路径的 `stage_change_effect` 前加 `await get_tree().create_timer(REVEAL_DELAY).timeout` 对齐（仅需在 `_ready` 内以首进标志门控），本设计不预设。

### D4: 原 emit 位置附近仅保留必要的顺序性代码

现 388 行 emit 及其相邻的 `_set_turn_button_disabled(false)`、hover_tracker 挂载、遥测起点逻辑保持在 `_turn_process()` 之后不动；移动的只有 emit 这一行。避免为了"看起来整洁"扩大改动面。

## Risks / Trade-offs

- [emit 位置错放/重复 emit 导致转场 8s 超时或行为异常] → 实现后必须实测：首进战局转场总时长应与改动前同量级（≤10s 且远小于 8s），帘子在横幅弹出前开始拉开。
- [横幅前段与拉帘重叠观感不确定] → D3 保留调优项：观感不佳时对齐 REVEAL_DELAY 延后横幅，属视觉微调不改变本设计结构。
- [`_turn_process` 首回合期间玩家输入锁定] → `_create_slime` 内部 `_set_turn_button_disabled(true)` 且 hover_tracker 尚未挂载，与改动前一致性由实测保证；中途换关现有同类顺序已验证无问题。
- [telemetry stage_start 时间戳前移 ~2.7s，影响该点位衍生的报表口径] → 两条进关路径口径统一为同一语义，属修正而非漂移；如需区分可基于其他遥测字段重建，不在本变更范围。

## Migration Plan

单 commit 交付（两文件小改）；无数据/配置迁移。回滚 = revert 该 commit，无残留状态（EventBus 订阅随转场结束取消，`_stage_ready` 每次转场复位）。

## Open Questions

无。
