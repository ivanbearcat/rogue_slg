## Context

见 proposal.md 的动机。技术现状：

- `AudioManager`（autoload）维护 `SOUNDS` 键→流字典、24 路播放池（Effect 总线）、`PROCESS_MODE_ALWAYS`（暂停态照常发声）。`play_sfx(key, pitch_jitter, dedup_window, volume_db, base_pitch)` 的显式参数语义已由 global-ui-sfx 规格确立，`base_pitch` 直接可用于负分低八度。
- 得分演出编排器 `score_balloon_orchestrator` 为"一次攻击一场"生命周期（new → `perform` → `queue_free`），token 到达回调 `_on_token_arrived` 与气球 `absorb`（数字滚动 + 弹跳脉冲）同刻。飞行时长统一 0.6s，到达顺序 = 发射顺序。
- 时序天然错开：升级流程等 `skill_attack` 锁释放（气球入账后）才弹卡；过关流程等升级界面完成。三组新音效互不叠压，也已有 `coin` 滚动配音错位。

## Goals / Non-Goals

**Goals:**

- 升级、过关、攻击得分木琴音阶三组音效按 spec 的触发时刻与序列规则接线。
- 12 个新资产转 OGG，与 `audio/sfx/` 目录惯例统一，SOUNDS 键名稳定（`match_1`~`match_10`、`level_up`、`stage_clear`）。
- 零 API 扩张、零既有音效回归（attack/slime_die/coin/button 等行为不变）。

**Non-Goals:**

- 不做音量总线再平衡、音频设置界面或静音开关。
- 不为负分设计专属音效资产（sfxr 生成或外部素材）——本次用木琴低八度覆盖，专属素材留待后续。
- 不改动升级/过关/气球的任何视觉演出规格。

## Decisions

### D1: 资产转 OGG，而非保留 wav

- 备选：保留 wav（零转换成本，Godot 官方亦建议短音效用 WAV 以省解码）。
- 取舍依据：目录 13 个既有 SFX 全为 ogg，一致性收益明确；12 个 wav 合计 ~2.7 MB → 预计 ~270 KB，`stage_clear` 单文件 785 KB → ~80 KB。解码延迟顾虑已被项目自身排除——最需要帧对齐的 `attack.ogg` 就是 OGG（impact-frame-sfx 要求命中帧卡点）。木琴短促敲击音在 q6 档位损失不可闻。
- 转换方式：ffmpeg 批量（`-qscale:a 6`），同名换扩展名，删除原 wav；SOUNDS 键名不随扩展名变。

### D2: 木琴 10 音注册为 10 个独立键，而非单键音高爬升

- 备选：注册 1 个键，以 `base_pitch = 2^(n/12)` 复刻音阶。
- 否决理由：10 个音是实录木琴逐音采样，pitch_shift 合成音阶有采样拉伸失真、伪音阶感差；键-流模型与 `play_sfx` 现状直接匹配，10 键成本可忽略。

### D3: 负分音 = `match_1` 低八度（base_pitch ≈ 0.5，试听可调）

- 同乐器家族，正分上扬、负分下坠，听觉叙事统一；零新资产，`base_pitch` 现成参数。
- 已知代价：`pitch_scale` 同时拉长播放时长（0.5 → 音长约 ×2），负分音会偏"拖"——对扣分的钝感场景可能正合适。最终值 0.5~0.7 区间试听定稿，spec 语义（低八度）不受调参影响。

### D4: 音阶计数器放编排器实例内，随攻击自然重置

- 编排器每场攻击新建实例，正分计数器作为实例字段随 `queue_free` 消亡——"逐次攻击音阶重置"不需要任何显式清理逻辑。
- token 到达顺序 = 发射顺序（飞行时长统一），序号确定可预期；正分播 `match_min(n, 9)`（试听反馈修订：第 n 笔播第 n 阶、封顶第 9 阶，MAX 阶保留给入账收尾），负分不触碰计数器。

### D5: 三个接线点的选择

- 升级：`EffectManager.level_up_effect()` 开头，飘字 + 萤火虫演出起点，音画同刻。
- 过关：`_do_stage_clear_effect()` 内 `clear_stage_ui.show()` 之后、纸面铺下动画开始的第一时刻（试听反馈修订：原为标题 show 时刻——纸落下即响，听觉确认更早进入）。
- 木琴：气球出生处**不发声**（试听反馈定稿：出生即响与数字未动不同步，BUFF 飞入气球才开始更贴合读数节奏）；音阶各阶在 `_on_token_arrived`（与 `absorb` 弹跳脉冲同刻）自首枚正 token 起播；`perform` 内 `balloon_arrived` 信号处（气球飞入总分的精确帧）播 `match_10`（MAX）收尾——1~9 阶随 token 递增、MAX 阶压轴入账，构成完整叙事。

### D6: 不扩播放通道

- 音阶与低八度全部由现有参数承载（键名 + `base_pitch`），`global-ui-sfx` 的"显式参数启用"语义保持不变，未启用参数的既有调用零扰动。

## Risks / Trade-offs

- [负分低八度音长 ×2（~1s），与相邻 0.35s 错峰的 token 音叠尾] → 木琴衰减快，预计轻微；试听后可调 base_pitch 至 0.7 或压低 volume_db。
- [多枚负 token 连发时低八度重复叠放] → 可启用 `play_sfx` 现成 `dedup_window`（如 0.2s），试听后定，无需改代码结构。
- [`stage_clear` 长音可能盖过随后的打字机行] → 播放并行不阻塞演出（spec 已约束）；违和则调按次 volume_db。
- [MAX 音尾与紧随的升级音轻微重叠] → 时序上至少隔定格 0.25s + 飞板 0.4s，木琴尾音此时已近衰减完毕；实测违和再调。

## Migration Plan

- 资产转换先行（独立可验证），随后逐接线点实现——每点可独立试听验收，任一点回滚不影响其余两点。
- 整体回滚：单 change revert 即恢复（wav 在 git 历史中保留）。

## Open Questions

- 负分低八度的最终 base_pitch（0.5 vs 0.7 折中）与是否加去重窗口——试听定稿，不改变规格语义与任务结构。
- `stage_clear` 的按次音量是否需要微调（默认 0dB 起步）——试听定。
