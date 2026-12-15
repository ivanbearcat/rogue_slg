# Design

## Context

AudioManager 已有三条通道：BGM 专用播放器（Music 总线，`play_bgm`/`stop_bgm`，同 stream 早退幂等；`stop_bgm` 清 stream 保留恢复能力）、24 格一次性音效池（Effect 总线）、循环音效专用通道（`play_loop_sfx`，Effect 总线，torch_loop 先例）。战局 BGM 唯一挂点在 `game_manager._ready` 336 行（无条件播 吃豆人.mp3）；主菜单/选人/商店全程无声。

三个关键现状约束：
- **count_stage 就绪时机晚于 336 行**：新开局经 `reset_run_state()` 复位（366 行）、读档经 `SaveManager.apply` 直写 `_count_stage`（`_restore_run_from_save` 内 551 行）、商店后进下一关在 2381 行 `+= 1`——任何在 336 行位置做的选曲都会用到陈旧值。
- **`stage_start` 事件在三条战局入场路径均有发射点**：新开局 412 行、读档恢复 584 行、商店后进下一关 2442 行；`from_reset`（重置回合复用恢复函数）在 580 行提前 return 不发射。
- **商店打开时 `get_tree().paused = true`**，但 AudioManager 为 `PROCESS_MODE_ALWAYS`（59 行），暂停中切曲照常生效（结算音先例同证）。主菜单"继续"直达战局、跳过选人画面（`splash_menu.gd` 69 行）。

待转文件：常规.mp3、最终BOSS.mp3、精英或小BOSS.mp3、风.wav → OGG；本机无 ffmpeg。规格锚点：`platform-meta` 既有"音频播放通道"（BGM 停止/恢复语义）与"结算音效"（结算已停 BGM），本次只增不改。

## Goals / Non-Goals

**Goals:**
- 四类场景/关卡按定案映射发声，BGM 无缝循环
- 风声淡入插入、仅 splash 播放，离开（选人/战局）淡出
- 三条战局入场路径（新开局/继续读档/再玩一次）与商店开/关路径的曲目全部正确
- 格式统一 OGG（保留原文件）

**Non-Goals:**
- 不动 吃豆人.mp3 文件（不转不删，仅摘除引用——用户定案）
- 不做切曲交叉淡化（换曲即切，无双曲混叠过渡）
- 不改 Music/Effect 总线结构与音量设置体系（`music_volume` 滑条继续管两条 Music 通道）
- 不手改 `.import` 循环参数（循环走运行时，见决策 2）

## Decisions

1. **风声走独立环境音通道，不入既有两条通道。** 仿 BGM 播放器做法新增单个专用播放器（Music 总线），提供 `play_ambient(path)` / `stop_ambient()`：同 stream 在播早退幂等、`stop_ambient` 淡出后 `stop()` + 清 stream（与 `stop_bgm` 同构，保留恢复能力）。备选：复用 `play_loop_sfx` 循环通道——在 Effect 总线，风声会脱离 `music_volume` 滑条且语义上是音效池，弃；BGM 播放器加到两个——用例只有一条环境音，YAGNI，弃。

2. **循环运行时设置，不手改 `.import`。** `play_bgm`/`play_ambient` 播前对加载出的流置 `stream.loop = true`（AudioStreamOggVorbis 属性运行时可写）。理由：新增 ogg 的 `.import` 由编辑器自动生成（默认 `loop=false`），运行时置循环后该参数无关紧要，重复转换/重导入也不丢循环。备选：沿用 sfx 变更的手改 `.import` 路线——依赖编辑器重导入时机且易被重置覆盖，弃。

3. **淡入淡出经 Tween 调 `volume_db`。** `play_ambient`：从 -60dB 升到 -8dB（约 1.5s，"自然插入"）；`stop_ambient`：降到 -60dB（约 1.0s）后停止并清 stream。重复调用先 kill 旧 Tween 防叠加。常量 `AMBIENT_VOLUME_DB := -8.0` 与两个时长常量归 audio_manager（效果侧常量先例），试听校准后回写。战局切曲不做淡化（Non-Goal），风声是唯一淡化对象。

4. **选曲做成 static 纯函数。** `game_manager` 内 `static func pick_stage_bgm_path(stage_num: int, stage_type: String, max_stage: int) -> String`：判定序为 最终关（`stage_num >= max_stage`）→ `BOSS`/`精英` → 缺省普通；`max_stage` 由 `stage_info_json_data` 现查最大 `stage_num`（数据驱动，与"数据驱动关卡配置"规格一致，不引魔法数 12）。static 便于脱离战局场景实例单测。路径常量放 game_manager（调用侧常量先例），逐字面量标注 `# NO_TRANSLATE 资源路径`（336 行既有约定）。实例包装 `_apply_stage_bgm()`：查行 + 取 max + `AudioManager.play_bgm(...)`。

5. **选曲锚点 = 三处 `stage_start` 发射点 + 商店打开点。** `stage_start` 语义即"新关卡开始"，三条入场路径天然全收口（412/584/2442 行各紧邻发射点调用 `_apply_stage_bgm()`）；读档路径锚点位于 `finish_restore` 之后（`_count_stage` 已灌入），from_reset 分支提前 return 不重选曲（战局进行中 BGM 未被打断，本就正确）。商店打开在 `shop_ui.show()`（2411 行）处切 `play_bgm(商店.ogg)`；商店关闭后的下一关由 2442 行锚点自然切回。备选：仅钩 `stage_start` 事件在 AudioManager 全局监听——AudioManager 需反查 stage 配置，依赖倒置，弃。

6. **风声停止挂两处：战局 `_ready`（原 336 行位置换 `stop_ambient()`）与 hero_select `_ready`。** 前者覆盖"继续"直达战局（splash 69 行跳过 hero_select）；后者对应"风只在 splash"定案。hero_select 同点 `play_bgm(首页.ogg)` 幂等补播：splash 来时同 stream 早退（主旋律延续），结算"再玩一次"来时（结算已停 BGM）补上菜单旋律。备选：仅 hero_select 停风——"继续"路径漏风进战局，弃。

7. **格式转换：winget 装 ffmpeg，沿用 sfx 变更决策 8 先例。** `ffmpeg -i <入> -c:a libvorbis -q:a 5 <出>.ogg` 逐一转换 4 个文件（3 个 mp3 有损转有损 + 1 个 wav 无损源）；原 mp3/wav 与其 `.import` 保留（未引用、无行为影响）。吃豆人.mp3 不转不删。新 ogg 首次进编辑器自动生成 `.import` 与 uid，无手改项。（实施备注：winget 两次 GitHub 下载超时，改用 `pip install imageio-ffmpeg` 自带 ffmpeg 9.0.2，编码参数不变。）

8. **战局进行中的在场动态切曲（用户补充需求）。** 非最终关战场存在精英史莱姆或非最终 BOSS 时播精英或小BOSS曲，该类敌人全部离场（死亡收口）后回常规曲；最终关全程最终BOSS曲不参与。要点：
   - **在场口径 = `enemys` 实树内 `is_elite`/`is_boss` 且未入待删队列的实体**（死亡移除是延迟的：`play("die")` → 动画结束 → `slime_small.gd` `_on_animated_sprite_2d_animation_finished` → `queue_free`；排除 `is_queued_for_deletion` 后，收口回调在 `queue_free` 之后发出亦可即时复核）。
   - **`_refresh_battle_bgm()` 复用 `play_bgm` 幂等早退**：状态未变化的重复调用无副作用，出生/死亡两侧均可无条件复核。
   - **挂点**：出生侧 `_spawn_elite_slime`/`_spawn_boss_slime` 入树并置标志后复核（未来任何调用方自动覆盖）；死亡侧 `slime_small` 死亡动画收口 `queue_free` 后回调 `game_manager.on_elite_or_boss_leaving()`（沿用同函数 `add_exp` 的 game_manager 直引先例，不经 EventBus 避免场景节点订阅生命周期问题）；读档侧恢复收口 `_apply_stage_bgm()` 后复核，按恢复后真实在场情况选曲。
   - **三条 stage_start 锚点维持关卡类型选曲不变**：精英/BOSS 关开场直接起播对应曲（无出生空窗），动态切换只在精英曲 ↔ 常规曲双轨间发生且不回写关卡类型语义。

## Risks / Trade-offs

- [风声淡出与战局曲短叠放（~1s）] → 发生在转场帘铺下期间，可闻冲突极短；试听后可调短 `AMBIENT_FADE_OUT_SEC`。
- [商店暂停中切曲被吞] → AudioManager 为 ALWAYS，结算音暂停态照常播完为既有实证；冒烟验证覆盖。
- [后续新增战局入场路径漏选曲] → 三处 `stage_start` 发射点已全数 grep 核实；规格场景约束"新关卡开始必选曲"，新增路径若不发射 `stage_start` 即违反既有转场规格。
- [mp3→ogg 有损转有损代差] → BGM 属背景位、`-q:a 5` 先例已验证不可闻（damage_taken 同判），接受。
- [音频测试直调私有播放器（`_bgm_player`）] → ambient 播放器并列新增不触碰既有断言；新断言只查 bus/音量/stream 属性，不依赖真实出声设备。
- [选曲常量中文名路径在部分工具链的编码问题] → 项目已有中文文件名资源（吃豆人.mp3）与 `NO_TRANSLATE` 约定先例，沿用。

## Migration Plan

装 ffmpeg → 转码（仅文件，独立提交）→ AudioManager（ambient 通道 + 运行时循环）→ game_manager 选曲接线 → splash / hero_select 挂点 → 试听校准（-8dB 与淡入淡出时长回写常量）→ 音频测试回归。git 逐段回退；转码与接线分开提交，必要时可单独还原格式。

## Open Questions

（无——范围与口径已由用户定案：吃豆人不转不删、风仅 splash 且自然插入、-8dB、ffmpeg 转换。）
