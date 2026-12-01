## Context

现状与约束（动机见 proposal）：

- `scripts/autoload/audio_manager.gd` 是唯音频通道：BGM 单播放器（Music 总线）+ 8 个 `AudioStreamPlayer` 池（Effect 总线），`SOUNDS` 键表 + `play_sfx(key, pitch_jitter, dedup_window)`。六键 preload 已存在，但键名是 `click2`（无 press/release 拆分）、无 `change_scene_reverse`。
- 音效要求"暂停照响"（结算动画全程 `paused=true`）：AudioManager 已设 `PROCESS_MODE_ALWAYS`，池内播放器随父继承，天然满足。
- 按钮无统一入口：约 7 个场景、20+ 处手写 `pressed.connect`；`lib/main_button_label.gd` 是 TextureButton 子类（仅主菜单用，做视觉下沉），`tooltip_manager.gd` 有"连接前 `is_connected` 防重连"惯例。
- 既有规格 `impact-frame-sfx` 明确：音高抖动/去重只对显式启用的音效生效，UI 音（未启用参数）行为不变；"骰子翻滚等未配置动画帧变化不得触发音效"——故 dice_shake 必须钩在"波启动"事件上，而不是 `frame_changed`。
- 素材测量（ffprobe 实测）：`click2.ogg` 0.611s = 咔A 0~26ms + 85ms 静音 + 咔B 110~132ms + 0.48s 尾静音；`click1.ogg` 0.094s 单声；`change_scene.ogg` 0.380s 全程有声无前置静音；`dice-shake-1.ogg` 1.482s；`coin.tres`（sfxr AudioStreamWAV）包络合计 ≈0.754s；`error_001.ogg` 0.165s；数字滚动统一 0.5s（`effect_manager.label_num_rolling_effect` 固定时长）。
- 本项目有 Godot 编辑器在线工具可做实施期验证（运行场景、听音效）。

## Goals / Non-Goals

**Goals:**

- 六处接线全部落在现有系统（AudioManager 池 + 各事件起点），不引入新的播放架构。
- 波声语义清晰可调：回声层数/延迟/音量/抖动做成"试听后可调"的常量，不改规格语义。
- 向后兼容：`play_sfx` 既有参数位次不变，新增参数全部带默认值。

**Non-Goals:**

- 不给非按钮 hover 通路加音效：技能图标（Area2D hover）、英雄/史莱姆受击高亮、tooltip 悬停均不加。
- 不动 `end_settlement_ui.gd`（终局结算不挂 coin）；不在 `effect_manager.label_num_rolling_effect` 内部加音（该函数被终局共用，会误挂）。
- 不删除或复用 `click1.ogg`；不重新生成 `coin.tres`。
- 不做 BGM、音量设置持久化等音频设置功能。

## Decisions

### D1. 中央挂钩挂在 AudioManager 内，不新注册 autoload

在 `audio_manager.gd` 的 `_ready` 里对 `get_tree().node_added` 连接过滤回调：`node is BaseButton` 即连接 `mouse_entered` / `button_down` / `button_up`（连接前 `is_connected` 防护，对齐 tooltip_manager 惯例）；回调内先查 `button.disabled`，禁用即静默。

- 备选：独立 autoload（需改 project.godot 注册，多一份注册风险）；逐场景手挂（7 场景 20+ 处，漏一个即哑按钮，且代码生成的按钮难覆盖）。选 AudioManager 内挂的原因：零注册、与播放通道同生命周期、天然覆盖动态生成按钮。
- 信号随节点释放自动断开，无需额外清理。

### D2. play_sfx 参数扩展顺序与语义

`play_sfx(key, pitch_jitter := 0.0, dedup_window := 0.0, volume_db := 0.0, base_pitch := 1.0)`：

- `volume_db` 直接写给池内播放器（每次播放复位为参数值，无残留追问）。
- `base_pitch` 为固定基准音高；抖动围绕基准抖（`randf_range(1-j, 1+j)` 乘在语义上仍以 1.0 为中心的需求场景不存在，保持"抖动参数独立可见"即可）；默认 1.0 时"强制复位 1.0"的既有逻辑等价保留，attack/slime_die/footstep 调用完全不受影响。
- 停止能力：新增 `stop_sfx(key)`——池内按"当前 stream 对应键"反查并 stop；play 时记录 key→player 映射（布置在池初始化时建好的映射数组上）。本次六处接线只有回声延迟、按次音量、基准音高实际用到；stop 作为能力位保留（未来拿到"滚动结束叫停"等需求即用）。
- 延迟触发：新增 `play_sfx_delayed(key, delay_sec, ...)`，内部用 `get_tree().create_timer` 后走常规 play_sfx（占用普通次日播放器）；只供回声层用，不引入"预约播放"复杂度。

### D3. click2 切分参数（离线 ffmpeg）

- `click2_press.ogg` = 原片 0.000–0.030s（覆盖咔A），加 ~5ms 淡出防咔喇；
- `click2_release.ogg` = 原片 0.104–0.146s（覆盖咔B 110~132ms），加 ~5ms 淡出；
- 切点全部落在实测静音区间内（0.026–0.110s 静音带、尾部静音带），误差容忍度大；
- `SOUNDS` 键更新：删除 `click2`，新增 `click2_press`、`click2_release`；`click1` 不入表（遵循用户清单与现状对齐：现有表本来就没注册 click1）。

### D4. change_scene_reverse 由 ffmpeg areverse 离线生成

`change_scene.ogg` 无前置静音 → 反转后开头即有声，与"拉开瞬间"严丝合缝。SOUNDS 增加 `change_scene_reverse` 键。转场两处接线均为"tween 启动即播"，音效短于动画自然结束，不 stop、不循环。

### D5. dice_shake 波组声封装在 AudioManager

两处波触发点（生成波、重置波）各调用一次封装 `play_dice_shake_wave()`：主声 `play_sfx("dice_shake")` + 两次 `play_sfx_delayed("dice_shake", 0.06/0.12, pitch_jitter=0.04, volume_db=-12)`。回声参数（2 层、60/120ms、-12dB、±0.04）作为 AudioManager 常量，试听后可调。单体重掷在 `_roll_dice` 处普通 `play_sfx("dice_shake")`（如有音色需要可带极小抖动，默认不抖）。

- 备选（否决）：每只史莱姆自己播 + 抖音——同样本并发叠加成梳状滤波，越抖越浑；去重窗只能保"一声"却不能保"纵深"。
- 备选（否决）：由波启动点对每只 slime 逐个 play_sfx——与上一条同病。

### D6. coin 随数字递增同步播在 effect_manager 滚动回调内

`label_num_rolling_effect` 增加可选参数 `coin_sfx`（默认 false）与 `max_coin_sfx`（默认 20）：启用时改用带状态字典的更新回调，显示整数每越过一个发声阈值（`ceil(最终值 × i / min(最终值, 20))`）就 `play_sfx("coin", 0.0, 0.0, 0.0, COIN_ROLL_PITCH)` 一声——数值为几播几声，最多 20 声且在滚动区间均匀分布（防爆音）；音高常量 `COIN_ROLL_PITCH := 1.5` 置于 effect_manager（0.754s ÷ 1.5 ≈ 0.5s ≈ 滚动时长）。

`game_manager._do_stage_clear_effect` 的 4 处调用（含第四行汇总行）传 `coin_sfx=true`；终局结算调用同一函数但保持默认 false，天然满足"终局不挂"。

- 备选（否决）：在调用点旁用 `play_sfx_delayed` 定时铺声——只与滚动同时长，不随数字跳变同步；也无法随"每整数一声"对齐。
- 备选（否决）：无上限按单位播——大数值（150+）会在 0.5s 内堆上百声，池 8 个播放器直接互相淹没。

### D7. error 接在 alert_bubble.show_alert 开头

`show_alert` 在 kill-and-restart 重置后、开启动画前调用 `AudioManager.play_sfx("error", 0.0, 0.2)`（dedup 0.2s 吸收连点复播）。0.165s 音长与 0.16s 弹出段同长，不需要 stop。

### D8. 转场不阻塞、加载期不抢声

`SceneTransition.transition_to` 里 cover_tween 启动处播 `change_scene`；reveal_tween 启动处播 `change_scene_reverse`。加载等待期（黑幕+骰子跳动）无新增声音（保持现状），避免与两段帘声竞争。

## Risks / Trade-offs

- [click 切点误差产生咔喇] → 已用静音区间测点 + 切片带 5ms 淡出；听感验收里专列"按下/弹起各听 20 次"用例。
- [中央挂钩对既有按钮重复连接] → `is_connected` 防护 + node_added 每节点只进树一次；测试列出重复入场（节点重新 add_child）场景。
- [dice_shake 1.48s 长音尾巴在动画停止后仍响 0.48s] → 已确认为接受项（自然音落）；若试听不满可后续 trim 素材或启用 stop_sfx（不改规格）。
- [池 8 个播放器在 giveaways（连点+回声+error）下偶发抢占] → 音效都短（≤1.5s）、去重窗已铺，实际并发远低于 8；若试听暴露，扩容是纯常量改动。
- [base_pitch 与 pitch_jitter 的组合语义易误解] → 文档注释写明"基准音高独立于抖动，未传基准时行为与现状逐比特一致"。
- [ffmpeg 产物与 Godot .import 衔接] → 新 ogg 首次在编辑器导入即可生成 .import；提交时包含 import 文件（项目现有 ogg 均带 import）。

## Migration Plan

素材先行 → API 后接 → 接线逐项落地，任何一步可独立 revert：

1. 离线生成 3 个音频文件入库（click2_press / click2_release / change_scene_reverse），编辑器导入确认。
2. AudioManager 扩展（SOUNDS 键 + 参数 + stop_sfx/play_sfx_delayed/play_dice_shake_wave），回归既有调用（attack/slime_die/footstep 无感）。
3. 中央挂钩（按钮 hover + press/release 双声）。
4. 骰子波/单体接线（game_manager 两处波循环 + _roll_dice）。
5. 转场双向接线（scene_transition）。
6. coin 四行接线（game_manager._do_stage_clear_effect）。
7. error 接线（alert_bubble）。
8. 手验清单过一遍（按下/弹起、hover、骰子波、转场、过关结算、气泡），含"招募陪听"：主菜单→选人→入局一遍全流程。

## Open Questions

- 回声层与 coin 基准音高的最终调音值（-12dB / ±0.04 / 1.5x）为初始常量，试听后允许微调——常量改动不影响规格与本任务拆分。
