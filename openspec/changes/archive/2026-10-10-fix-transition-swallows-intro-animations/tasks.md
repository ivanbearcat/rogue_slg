# Tasks: Fix Transition Swallows Intro Animations

## 1. 转场层订阅前置（scene_transition.gd）

- [x] 1.1 在 `transition_to()` 中将 `ready_event` 的 `EventBus.subscribe(ready_event, _on_stage_ready)` 与 `_stage_ready = false` 移到 `SceneManager.change_scene(view_name)` 之前（保持既有 unsubscribe/超时逻辑不变），并更新 5) 步注释为"等待就绪信号（订阅已在切换前建立）"。验证：改动仅涉及订阅时机，`unsubscribe` 收发成对仍存在。

## 2. 首进战局 emit 位置前移（game_manager.gd）

- [x] 2.1 将 `_ready()` 中 `EventBus.event_emit("stage_start")`（现 388 行附近，位于 `_turn_process()` 之后）移动到 `await EffectManager.stage_change_effect()`（现 378 行）之前，与中途换关（2033 行 emit → `_pre_create_slime()` → `stage_change_effect()`）顺序语义对齐；仅移动 emit 行，emit 后余下代码（水平追踪器挂载、回合按钮解锁等）保持原位。验证：grep 确认 `_ready()` 内 `stage_start` 只 emit 一次且位于 `stage_change_effect` 调用处之前。

## 3. 首进战局实测验证

- [x] 3.1 启动游戏，从选人界面选定英雄进战局，实测：帘子在"关卡 一"横幅弹出之前/同时开始拉开，转场不等待 8s 超时（总时长与改动前同量级）。（headless 实测：stage_start 于 t0+2.99s 到达，转场总时长 3.99s，旧行为 ~9.7s；拉帘起于 t0+3.19s，不待 8s 超时）
- [x] 3.2 实测首进战局完整开场：横幅弹出→保持→收起全程可见，随后史莱姆上板骰子 roll 动画播放至随机定格全程可见；期间回合按钮处于禁用状态、玩家无法在动画期间误操作。（headless 采样横幅 scale 时间线：弹出 3237→3403ms 全程位于拉帘窗口 3189→3989ms 内，保持→收起至 4839ms 均在帘子打开后；回合按钮自 emit 起持续禁用至演出结束 rel+1733ms 恢复，耦合 game_manager.gd 两行补丁——emit 前锁按钮 + REVEAL_DELAY 横幅延迟对齐）
- [x] 3.3 实测过关进入下一关（中途换关路径）与第 8 回合危险提示横幅行为与改动前一致（回归确认，两条路径互不干扰）。（headless 行为级回归 `_on_stage_clear_button_pressed` 全流：stage_start 第 2 次 emit 位于第 2 关横幅演出前 26ms、转场层全程零参与（visible=false/_is_transitioning=false）、"stage_transition" 锁正常解除、telemetry 含 2 条 stage_start；第 8 回合经 _turn_clean 自增后 `count_round==8` 检查命中，stage_effect_label 出现"危险⚠️"；两条路径代码零改动（diff 仅触及 _ready 链与 transition_to 订阅时序））

## 4. 校验收官

- [x] 4.1 运行 `openspec validate` 通过；检查 telemetry JSONL 中 `stage_start` 记录正常（时间戳位于开局演出之前）。（headless 实测 run 文件含 run_start→stage_start，stage_start ts 与信号到达时刻 diff=0.0s，位于横幅演出/史莱姆回合之前）
