## Context

main.tscn 的呈现结构是"世界内 UI"：根 game_manager（Node2D）下的战场（TileMapLayer/heros/enemys/grids）与计分板、HP 条等 Control 同处默认画布，由唯一的活跃 Camera2D（position 72,71、zoom=4、无任何脚本引用）统一取景；计分板内容以 0.24~0.25 缩放对冲 zoom。商店/升级/技能替换/提示气泡是独立 CanvasLayer，不随相机位移。项目特效惯例收口在 EffectManager autoload（飘字/升级/关卡切换效果均在）；外部特效库的实际调用面：`VFX`（vfx_library 的 screen_shake 等）与 `Fx`（fx 插件运行时）两个 autoload 在跑但游戏侧零调用，vfx_library 与游戏的唯一真实耦合是 `EnvVFX.create_fireflies`——升级飘字演出经 `EffectManager.level_up_effect` 调用的萤火虫氛围。音效层已有 die 动画高潮帧触发 slime_die 的帧事件体系（impact-frame-sfx 规约），掷骰波已有 dice_shake 音。动机见 proposal.md。

## Goals / Non-Goals

**Goals:**

- EffectManager 单入口、三档收敛，杜绝逐调用点自拍参数
- 相机 offset 机制天然获得"战局整体抖、弹窗稳定"的分层行为
- 抖后零漂移（基准复位 + 重启式并发），headless 回归可断言
- 击杀抖动与死亡音效共用同一高潮帧事件源，音画抖三同步
- 接线面收敛（观感试听定稿）：只保留击杀高潮帧一次性抖动与得分爆档驻留抖动两处

**Non-Goals:**

- 不实现 freeze_frame / hit-stop（`Engine.time_scale` 全局副作用，风险面另行评估）
- 不做 OS 窗口位移（`DisplayServer.window_set_position`，Web 导出不可用、观感突兀）
- 不迁移/替换既有局部抖动（`hp_bar` ±2px 抖、score 标签摆动保持现状）
- 不新增对 `VFX` / `Fx` 的运行时引用（既有 `EnvVFX` 萤火虫线不动），不新增 autoload
- 不改 main.tscn 场景结构（不加相机、不加 CanvasLayer、不动 zoom）

## Decisions

### D1: 入口收口 EffectManager，不依赖插件

备选：a) 把 vfx_library 设为 autoload 直接用 `screen_shake`；b) 接入 fx 插件经 `Fx.play` + `FxScreenShakeEffect` 触发。

选 EffectManager：项目特效惯例本就收口于此（`big_flow_effect`/`float_number_effect`/`level_up_effect`）；全项目只保留这一个特效库是既定原则——外部库有可用能力时按需**移植**进来（搬实现手法与参数经验），不做运行时引用，游戏行为不耦合到插件启用状态。a 会连带引入 `freeze_frame` 等动 `Engine.time_scale` 的副作用家族，且其默认值未按本项目 zoom 校准；b 的耦合方向也不对——fx-addon-isolation 明确 fx 不得依赖 EffectManager，游戏反向依赖可选插件同样把行为耦合到插件启用状态。插件内实现仅作移植参考，D4 同时修正其并发漂移缺陷。

### D2: 机制 = tween 活跃 Camera2D 的 offset

备选：a) 抖根节点 position；b) DisplayServer 窗口位移；c) 新增专用取景相机。

选相机 offset：默认画布（战场+计分板+HP 条）整体位移、CanvasLayer 弹窗天然隔离，正中目标分层；a 会污染 `get_global_mouse_position` 等全局坐标换算（本项目有格子点击判定、hover_tracker 悬停逻辑），风险不对称；b Web 不可用；c 违反 Non-Goal。场景中相机无自定义 offset（基准恒为 0,0），复位目标常量化。

### D3: 屏幕像素口径 + zoom 校准

档位参数以"屏幕像素"定义观感，实际 offset = 屏幕值 / zoom（zoom=4 时世界 offset 被放大 4 倍显示，照抄 vfx.gd 的 ±10 会得到 ±40 屏幕 px 的过猛抖动）。三档起始校准值（观感微调入口，试听后回写，参照 audio_manager"试听校准入口"同款惯例）：轻 3 屏幕 px / 0.12s、中 6 / 0.2s、重 10 / 0.3s；一次性抖动步长沿用 0.05s（与两处既有实现一致），幅度随步数线性衰减至 0（起手强收尾弱）。最终用档：击杀普通史莱姆 = 中档、击杀精英/BOSS = 重档、得分爆档驻留 = 轻档（驻留幅度恒定不衰减）。

### D4: 并发策略 = 重启覆盖 + 基准复位

vfx.gd 式实现的漂移缺陷：抖动中途的第二次触发会把"抖到一半的 offset"当作 original，恢复后画面永久偏移。对策：基准 offset 常量（0,0）；新触发先 kill 进行中的 tween 再按新档位重启（最后触发优先，不做幅度叠加），结束步显式复位到基准。同刻多杀因此天然被"重启覆盖"去重为单次抖动。一次性与驻留共用同一 `_shake_tween` 归一管理：任一抖动触发都重启覆盖对方；驻留停止（`window_shake_sustained_stop`）以驻留标志守卫、幂等，不误杀进行中的一次性抖动。备选"进行中档位取最大"策略不先实现，留作观感不达预期时的调整项。

### D5: Tween pause mode = PROCESS

与 EffectManager 既有特效（`big_flow_effect` 等）一致的 `TWEEN_PAUSE_PROCESS`：任何 get_tree().paused 窗口内抖动照常播完并复位，禁止冻结在半偏移状态。定稿接线面（击杀高潮帧、爆档驻留）虽不落在暂停窗口内，该模式保留为入口的机制属性，未来接线到暂停窗口时刻无需重评。

### D6: 挂点选择（观感试听定稿）

初版按档位表接线了 11 处时刻；编辑器试听后定稿：除击杀与得分爆档外的九处（被扣血、掷骰波、精英/BOSS 落位、升级、过关、灼烧之地扣血、BOSS 出现、游戏结束、绝境免死）观感多余，全部移除接线（game_manager 与 scorched_earth_buff 因此零改动）。保留两处：

- 击杀：`skill_system.gd` 既有"死亡动画高潮帧等待"处（~0.6s，与 slime_die 同一帧事件源）；普通中档、精英/BOSS 重档
- 得分爆档驻留：`skill_system._apply_score_visual` 判定进入 zone3（1000+ 燃烧区段，与燃烧视觉同刻）起持续轻抖；止于三处——点击攻击（`skill_attack` 入口，点击→emit→入口同一调用栈同帧）、预览面板收起（`_reset_dice_panel`）、预览离开爆档（`_apply_score_visual` zone<3）；已在爆档内的重复渲染不重启

### D7: 驻留抖动 = 绝对偏移步进循环（构造性零漂移）

驻留型抖动不适用"线性衰减收尾"（驻留期幅度恒定），也不适用 tween_property 相对插值循环（每圈复用同一组随机目标、观感周期化）。选 callback+interval 循环：每步直接写入「基准 + 随机值」的**绝对**偏移——非累加、每步从基准出发，构造上零漂移，停 止时 kill 循环 + 复位基准即可。步长与档位表共用 SHAKE_STEP_DURATION。

## Risks / Trade-offs

- [未来有人给相机加自定义 offset 或开启 position_smoothing，破坏 D2 基准假设] → 基准复位常量处写锚定注释；若相机结构变更，D2 机制需重评
- [每回合固定出现的击杀抖动引起观感疲劳] → 试听定稿已删减九处接线，仅保留击杀与爆档驻留；衰减曲线收尾弱 + 档位表集中于 EffectManager 常量，观感调整一处回写
- [爆档驻留抖动长驻引起不适] → 驻留用轻档（3 屏幕 px 微颤，与燃烧标签摆动同量级）；点击攻击同帧即止，不点击时离开预览/离开爆档即止；幅度改档位表一行
- [headless 回归断言抖动行为] → 纯相机 offset 属性变化：一次性触发后等帧断言 offset 回 (0,0)；并发场景连续两次触发断言复位；未知档位断言零位移；驻留抖动断言"持续期间持续位移 + 三种停止路径后复位"；九类移除时刻逐一触发断言零位移
- [Web/移动端表现不一致] → 相机 offset 不依赖 DisplayServer，全平台一致

## Migration Plan

纯新增能力：EffectManager 新增三个入口 + skill_system 两处挂接（击杀一次性 / 爆档驻留起止）。回滚 = 删除入口与调用行；无存档影响（save-system 回合快照不含相机 offset）。

## Open Questions

（无——三档像素/时长与击杀档位取值属观感校准口径，试听已定稿：接线面收敛为击杀与爆档驻留两处，档位值维持起始校准值。）
