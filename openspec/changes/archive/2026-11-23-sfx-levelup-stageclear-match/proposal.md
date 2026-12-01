## Why

战斗流程的三个正反馈时刻——英雄升级、关卡通关、攻击得分逐笔累积——目前完全没有听觉反馈：升级只有飘字与萤火虫，过关只有纸面与打字机，攻击得分只有气球的视觉演出。对应音频资产（`level_up.wav`、`stage_clear.wav`、`match_xylophone_1.wav` ~ `match_xylophone_10_MAX.wav`）已放入 `audio/sfx/` 并完成导入但未接线，玩家在高光时刻得不到听觉确认。

## What Changes

- 12 个新 wav 资产转换为 OGG（与 `audio/sfx/` 既有 13 个 ogg 的目录惯例一致，包体约从 2.7 MB 压至 ~270 KB）；`AudioManager` 的 `SOUNDS` 字典新增 12 个键（`level_up`、`stage_clear`、`match_1` ~ `match_10`）。
- 升级演出（`EffectManager.level_up_effect`）开始时播放一次 `level_up`。
- 过关结算界面纸面铺下动画开始的第一时刻播放一次 `stage_clear`（早于"过关"标题显示与打字机行）。
- 攻击得分演出接入木琴音阶：气球出生（骰型得分确定）不发声；音阶自首枚正分 token 到达气球起播（第 n 笔正贡献播第 min(n, 9) 阶，第 9 笔后封顶第 9 阶）；气球定格并飞入总分入账时刻播 `match_10`（MAX）收尾；负分 token 到达播 `match_1` 的低八度（base_pitch ≈ 0.5，试听可调）且不占音阶序号。
- 播放通道复用现有 `play_sfx`（含 `base_pitch` 参数），不扩 API；既有音效行为全部不变。

## Capabilities

### New Capabilities

- `progression-sfx`: 进度奖励音效——升级、过关、攻击得分木琴音阶三组事件驱动音效的触发时刻、序列规则与封顶/负分语义。

### Modified Capabilities

（无——`global-ui-sfx` 的过关金币滚动配音、`impact-frame-sfx` 的帧事件音、`post-attack-score-balloon` 的视觉演出 requirement 均不受影响，本变更不改动任何既有能力。）

## Impact

- **音频资产**: `audio/sfx/` 下 12 个 wav 批量转 ogg（ffmpeg），扩展名变更、SOUNDS 键引用同步。
- **代码接线点**:
  - `scripts/autoload/audio_manager.gd` — SOUNDS 字典新增 12 键；
  - `scripts/autoload/effect_manager.gd` — `level_up_effect()` 播 `level_up`；
  - `scripts/game_manager.gd` — `_do_stage_clear_effect()` 纸面铺下动画开始时刻播 `stage_clear`；
  - `scripts/ui/score_balloon_orchestrator.gd` — token 到达回调维护正分计数并播音阶（1~9 阶封顶第 9 阶）/ 负分播低八度 / 气球入账时刻播 `match_10`（MAX）收尾。
- **不受影响**: AudioManager 播放池（24 路，错峰到达下同时响不超过 3 路）、`PROCESS_MODE_ALWAYS` 已覆盖过关演出期间 `get_tree().paused` 的场景、升级与过关流程既有的锁等待顺序保证三组新音效互不打架。
