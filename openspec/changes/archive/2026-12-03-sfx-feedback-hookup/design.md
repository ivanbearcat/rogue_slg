## Context

AudioManager 已有两条通道：BGM 专用播放器（Music 总线）与 24 格一次性音效池（Effect 总线，`play_sfx` 带音量/音高/去重/延迟参数）；`stop_sfx` 与 `_sfx_playing_key` 基础设施已备但零调用。7 个目标音效文件均已入库且全项目零引用（已核实无场景/脚本/uid 引用），转换无破坏面。赋能态生命周期：`skill_1_ui._skill_power_up` 设置 `Current.power_skill`（开），`_on_skill_power_reset` 归零（施放耗能复位与取消/切换都汇入此处）；`power_skill` 是裸变量，存档恢复直写（`current.gd` 灌入），不经过任何 UI 同步点。结算层 `end_settlement_ui._setup_and_show` 为胜利/失败两态单收口。`play_bgm` 存在早退判据陷阱（详见决策 3）。

## Goals / Non-Goals

**Goals:**
- 7 个反馈时刻全部发声，全部经 AudioManager 现有收口（一次性音效走 `play_sfx`，循环走新增专用通道）
- 循环音效在任意非正常退出路径下不泄漏（战斗外持续作响）
- 结算停 BGM 后，下一局 BGM 必须能恢复
- 音频文件格式统一为 OGG
- 音量按项目惯例默认 0dB 起步，试听校准后回写常量

**Non-Goals:**
- 不动 BGM 文件（两个 mp3 保持原样）
- 不给获得血瓶/掉血补视觉反馈（当前仅加音，视觉另行考虑）
- 终局结算标题与三行数字滚动不加声（数字滚动现状本就无声，规格既有口径）
- 不引入新 autoload、不改总线结构

## Decisions

1. **循环音效走独立专用通道，不入一次性音效池。** 池满时"抢第一个最旧的"策略可能把正在循环的火把掐掉，且循环占槽会挤占并发上限。方案：仿 BGM 播放器做法新增单个专用播放器（Effect 总线），提供 `play_loop_sfx(key, volume_db)` / `stop_loop_sfx(key)`；`play_loop_sfx` 对同键在播幂等（不叠加实例），跨键新启动直接替换。备选：池内加"循环标记防抢槽"——池状态机复杂化、并发上限语义变模糊，弃；复用 `stop_sfx` + 池播循环——被抢槽风险不变，弃。

2. **火把循环挂点：`skill_1_ui` 两个显式点，不钩状态。** 开 = `_skill_power_up` 中 `power_skill` 被置非零处；停 = `_on_skill_power_reset()`（施放耗能复位的 EventBus 订阅与取消/切换都汇入）。备选：钩 `Current.power_skill` setter——无 setter 可钩（裸变量），且存档恢复直写会误触；钩 `_sync_power_ui`——该函数无前态概念，恢复刷新会重启循环产生可闻爆音，弃。存档恢复赋能态**不复燃**：恢复直写裸变量天然绕开挂点，且 platform-meta 要求灌入零演出副作用；图标反馈经既有 `_sync_power_ui` 正常点亮，行为自洽。

3. **`play_bgm` 早退判据随停 BGM 一并修复。** 现状：`stop_bgm()` 仅 `stop()`，stream 仍挂播放器；`play_bgm` 对 `stream == stream` 早退 → 结算停 BGM 后新战局全程无声。修法：`stop_bgm()` 同步 `_bgm_player.stream = null`，早退判据保持原语义（仅拦截"正在播同一首"的重入）。备选：早退条件追加 `not is_playing()`——也能修，但 stream 常驻引用不清空，且判据分叉可读性差，弃。

4. **掉血走三个显式挂点，不钩 `player_hp` setter。** setter 钩子会在读档灌入时炸音，直接违反 platform-meta"灌入 SHALL NOT 触发演出副作用"。挂点：`_apply_hp_damage()`（覆盖回合结算两处调用）+ `last_stand_buff` / `scorched_earth_buff` 两处直写扣血。免死救场（HP 置 1）、回血路径天然无声，口径正确。

5. **打字机逐字音做成 `typewriter_effect` 可选参数。** 签名追加 `key_sfx := false`，发声逻辑复用 `_label_num_rolling_update_text_with_coin` 的"阈值跨越发声"模式（显示字符数每越过一个阈值播一声，快进帧一次只补一声）。备选：调用侧自行拆字符循环——演出节奏与发声解耦失败，弃；全局默认开——终局标题被迫发声，弃。过关纸面三行调用点启用，终局标题不传参保持静音。

6. **结算音 + 停 BGM + 停循环，收口在 `_setup_and_show` 开头。** 弹层第一时刻按 result 分支播 `victory`/`gameover`，同刻 `stop_bgm()` 与 `stop_loop_sfx("torch_loop")`（战斗已结束，赋能火把不该烧进结算）。沿用"纸落下即响"先例：结算音先于动效、暂停态照常播完（AudioManager 为 PROCESS_MODE_ALWAYS）。

7. **场景更替保险停。** `scene_transition.gd` 已是转场音效挂点（`play_sfx("change_scene")`），在同点追加循环通道全停。覆盖结算按钮退出、暂停菜单退出等一切换路径；结算收口（决策 6）与其构成双保险。

8. **格式转换：先转后接。** `ffmpeg -i x -c:a libvorbis -q:a 5 x.ogg` 逐一转换 5 个 wav 与 1 个 mp3，删除原文件与旧 `.import`（编辑器扫描自动生成新 `.import` 与新 uid，零引用已核实故无破坏）。`torch_loop.ogg` 不重转，仅将其 `.import` 的 `loop` 参数置 `true`（需编辑器重导入生效）。mp3→ogg 属有损转有损，damage_taken 仅 5.4KB 短促打击音，代差不可闻，接受。键名与文件名一致（`potion_use` 等语义键见 tasks），SOUNDS 字典全部指向 `.ogg`。

9. **音量常量归属调用侧模块。** 沿用先例：`STAGE_CLEAR_VOLUME_DB` 在 game_manager（调用侧）、`COIN_ROLL_*` 在 effect_manager（效果侧）。本次新增常量同理：扣血/血瓶/结算/打字机音量常量放各挂点所在模块，循环通道音量作为 `play_loop_sfx` 参数由赋能挂点传入。默认全部 0dB，试听校准后回写。

## Risks / Trade-offs

- [循环音意外泄漏到战斗外] → 场景更替保险停（决策 7）+ 结算收口停（决策 6）双保险；冒烟验证覆盖"赋能中直接退出"路径。
- [吃血瓶三声叠放（hover/press + gulp）浑浊] → gulp 音量常量试听后下调；按钮音是全局挂钩既有行为，不改。
- [逐字音对短文本密度偏高（0.5s 三字 ≈ 每 166ms 一声）] → keypress 本为短促打字音，先按逐字实现试听；若过密改按行一声，规格场景"每字符一声"届时需回改。
- [手改 `.import` 的 loop 参数未重导入不生效] → tasks 中注明打开编辑器确认重导入，运行验证循环不断。
- [fire-and-forget 音不阻塞动效节奏] → 与 stage_clear 同先例，全部不 await，结算演出时序不受影响。

## Migration Plan

转码（文件替换）→ AudioManager（循环通道 + SOUNDS 键 + BGM 修复）→ 各挂点接线 → 试听校准回写 → 冒烟回归。全程 git 可逐段回退；文件转换单独一个提交，便于必要时还原格式。

## Open Questions

（无——范围与口径已由用户定案：赋能瞬间开/施放或取消停、终局不加打字音、掉血三挂点口径、结算停 BGM、BGM 文件不动。）
