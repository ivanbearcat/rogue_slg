## Context

现状见 proposal.md - Why。关键事实：

- 音效键已由用户手动理顺：`SOUNDS = {"attack": attack.ogg, "slime_die": slime_die.ogg}`（原 hit.ogg 已物理改名，`.import` 干净）。
- `AudioManager` 是 8 个 `AudioStreamPlayer` 的池（Effect 总线），`play_sfx(key)` 取空闲播放器，无空闲抢第一个最旧的。
- 攻击动画数据（hero.tscn，`soldier_*`）：skill_1 5帧@5fps（总1.1s）、skill_2 8帧@8fps（总1.0s）、skill_3 6帧@5fps（总1.2s），均不循环。
- 史莱姆 die 动画：5帧@5fps（总1.0s，高潮帧=帧3，t=0.6s），四种颜色 tscn 共挂 `slime_small.gd` 且动画名统一为 `"die"`。
- 项目惯例：信号连接在 tscn 中声明（`animation_finished` 即如此），脚本只提供命名处理函数。
- `AnimatedSprite2D.frame_changed` 在每次帧下标变化时发出；SpriteFrames 资源本身不支持内嵌帧事件。
- skill_system.gd 的 `await Tools.time_sleep(0.6)`（第143行附近）服务于得分飘字弹出节奏，与 die 高潮帧天然同时刻。

## Goals / Non-Goals

**Goals**
- 音效触发点从结算逻辑迁到动画帧事件，单点配置、可标定。
- 一波同杀声音干净（一层），错开死亡分辨得清（音高差异）。
- 对现有 `play_sfx` 调用方零破坏（默认参数语义不变）。

**Non-Goals**
- 不迁移到 AnimationPlayer 管线（方法调用轨道）——推翻 SpriteFrames 工作流，收益不成比例。
- 不动 BGM、不动音频总线结构、不加新音效资产。
- 不改结算节奏：飘字弹出、锁释放等时序保持原样。
- 不做攻击音效的音高随机/去重（单英雄单次攻击天然单次触发）。

## Decisions

**D1 触发机制：`frame_changed` 信号 + 脚本内常量查找表**
表结构：完整动画名 → {帧下标: 音效键}（键位策略见 D3）。回调先用动画名做第一道闸过滤 idle/roll/dice 等常驻循环动画（表内无关条目亦不含这些名），再用帧下标匹配。备选被否：wall-clock 延迟（动画改帧率即静默失步，与现有 0.6s 硬编码同类风险）；AnimationPlayer 迁移（重排整个美术管线）。帧下标是几何事实，重排动画节奏期间只要帧序不变就不影响帧号。

**D2 连接方式：tscn 声明连接**
在 hero.tscn 与 4 个 slime_small*.tscn 给 `Area2D/AnimatedSprite2D` 加 `[connection signal="frame_changed"]`，与现有 `animation_finished` 惯例一致，代码只新增命名处理函数。备选被否：脚本 `_ready` 里 `connect()`（slime_small.gd 目前无 `_ready`，且与项目惯例不一致）。

**D3 表落数：全局注册表按完整动画名分键，无条目即静默**
绑定粒度与特效一一对应：每个英雄每个技能各有独立动画名（`{hero_name}_skill_{N}`），故 hero.gd 常量表直接以**完整动画名**为键，一栋楼容纳所有英雄的未来绑定——新增英雄只是补几行表项，处理函数零改动；回调无需 `hero_name` 拼接，动画名直查，无条目直接返回（静默）。值 = {帧下标: 音效键}，同一动画可在不同帧挂不同音（如将来冲锋技帧1挂脚步、帧4挂撞击）。当前绑定：`"soldier_skill_1": {2: "attack"}`、`"soldier_skill_2": {3: "attack"}`；**`soldier_skill_3` 暂不绑**（位移技，声音设计未定，静默即默认）。slime_small.gd：`"die"` 一个键覆盖四色，初值帧3。帧号落为常量初值 skill_1→2、skill_2→3、die→3，**待实装后用调试打印标定微调**——图纸帧序推算不可能代替目测。

**D4 并发档位3：AudioManager 参数化去重窗口 + 音高抖动**
`play_sfx(key, pitch_jitter := 0.0, dedup_window := 0.0)`：
- `dedup_window > 0` 时维护最近播放时间字典，同键窗口内直接丢弃本次调用；
- `pitch_jitter > 0` 时播放器 `pitch_scale = randf_range(1.0 - jitter, 1.0 + jitter)`，否则强制复位为 1.0（清除上次抖动残留）；
- 默认参数下行为与现签名完全一致（UI 音等零迁移）。
slime_die 调用参数：抖动 ±0.15、窗口 0.05s。备选被否：skill_system 层"一声版"逻辑（无法适配将来错开时刻的死亡）；纯堆叠不处理（5 只同死波形相加最高 +14dB，Effect 总线削波）。

**D5 结算口播声移除**
删除 skill_system.gd 第 66 行 `play_sfx("attack")` 与 134-136 行含旧键名 "hit" 的注释死代码。攻击音唯一触发点收敛到 hero 帧回调，死亡音唯一触发点收敛到 slime 帧回调——双路径回归风险归零。

**D6 与飘字等待的关系**
die 高潮帧的音效由 slime 帧回调发出；skill_system 的 `await 0.6` 保留且职责不变（飘字节奏）。两者时刻天然一致（所有同结算死史莱姆同帧起播 die，帧3 即 t=0.6s），不需要也不应让 skill_system 代播音效。

## Risks / Trade-offs

- [命中帧初值估错，声音仍差半拍] → 实装后跑标定流程（临时 print 帧号，逐技能听声微调常量）；帧号是常量，一轮调到位。
- [idle/roll 常驻循环高频触发回调] → 动画名第一道闸先行短路，开销可忽略；漏闸的最坏后果是重复音，测试场景覆盖。
- [去重窗口误伤真正错开的死亡] → 0.05s < 单帧时长（roll 最高 15fps ≈ 0.067s/帧），帧级错开的死亡不会被合并；若将来出现亚帧错杀需求再调窗口。
- [多技能同帧命中音效同刻叠加]（未来多英雄同回合出招）→ 现阶段单英雄不发生；如出现，与 D4 同一参数机制即可复用。
- [tscn 连接遗漏某个变体] → 4 个 slime tscn 清单在任务里逐一核对（scripts 均为 slime_small.gd，一个处理函数四处生效）。

## Migration Plan

无数据迁移、无存档影响、无 API 破坏（`play_sfx` 旧签名继续合法）。回滚 = 还原 7 个文件（audio_manager/hero/skill_system/slime_small + 5 个 tscn 中新增的连接行），无级联。

## Open Questions

无——剩余未知仅命中帧号的眉制定值，属实装期标定（design 已给流程），不影响规格与任务拆分。
