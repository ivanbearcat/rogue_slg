# 场景 BGM delta 场景自查记录（task 5.3）

对照 `specs/platform-meta/spec.md`（本变更 delta）逐 Scenario 的观察结果。
无头证据 = 本仓 `test/scripts/audio/` 下命令行测试（Godot 4.7.2 headless 实跑）：
`bgm_routing_smoke_test`（本次新增，驱动真实入场路径）、`audio_channel_test`（新增第 5d/6 步）、
`bgm_pick_test`（本次新增，选曲纯函数）；实机项 = 需带音频输出确认听感，清单见文末，对应 task 5.1。

回归基线：audio_channel_test / bgm_restore_flow_test / hook_sound_test /
scene_flow_test / save_flow phase1(64/64)·phase2(57/57) 全绿，无回归。

| Scenario | 观察结果 | 证据 |
| --- | --- | --- |
| 主菜单双声 | splash `_ready` 双调用：首页曲走 `play_bgm`，风声走 `play_ambient` 淡入叠放；冒烟实测双声同时在播 | `bgm_routing_smoke_test` OK 1（风声 v=-32.3 淡入中） |
| 选人延续 | hero_select `_ready` 同路径 `play_bgm` 幂等早退，旋律不中断；冒烟实测流不变且持续在播 | `bgm_routing_smoke_test` OK 2a |
| 选人直入补播 | 结算停 BGM 后"再玩一次"进选人：同调用因 stream 已清而正常补播首页曲 | `bgm_routing_smoke_test` OK 6c |
| 战局按类型选曲 | 纯函数直调：普通→常规 / 精英→精英或小BOSS / 非最终 BOSS→精英或小BOSS；实路冒烟普通关命中常规曲 | `bgm_pick_test` OK 1a/1b/1c + `bgm_routing_smoke_test` OK 3a |
| 最终关选曲 | 纯函数 `stage_num >= max_stage` 判定优先于类型（12 关 BOSS 类型仍走最终曲）；实路冒烟过关 11→12 与读档 12 关均命中最终曲 | `bgm_pick_test` OK 1d/1f + `bgm_routing_smoke_test` OK 4c/5c |
| 读档恢复选曲 | 落盘第 12 关存档 → begin_restore + transition_to 真实读档路径 → `_apply_stage_bgm` 按灌入后的 count_stage 选最终曲（不按入场前陈旧关卡号） | `bgm_routing_smoke_test` OK 5（存档 meta.stage=12 → BGM=最终BOSS.ogg） |
| 过关进下一关选曲 | 商店关闭后 stage_start 锚点重新选曲：普通关进最终关切最终曲 | `bgm_routing_smoke_test` OK 4c |
| 商店开关切换 | 商店打开（`shop_ui.show()` 前同刻）切商店曲（暂停中照常生效，AudioManager ALWAYS）；关闭后随下一关 stage_start 切回战局曲 | `bgm_routing_smoke_test` OK 4a/4c |
| BGM 循环 | 运行时置循环不依赖导入参数：`play_bgm`/`play_ambient` 播前 `stream.loop=true`（新增 ogg 的 .import 默认 loop=false 亦循环）；无缝衔接听感列入 5.1 实机 | `audio_channel_test` OK 5d/6a + `bgm_routing_smoke_test` OK 3b |
| 风声仅主菜单 | splash 播放；进选人淡出至停止清 stream；进战局（新开局路径）无风声；战局 `_ready` 无条件 `stop_ambient()` 覆盖"继续"直达战局（实机听感列入 5.1） | `bgm_routing_smoke_test` OK 2b/3c + 代码路径（game_manager `_ready`） |
| 自然插入 | 风声 -60dB 起步 1.5s 淡入至 -8dB，冒烟实测淡入中段音量（非硬切 0dB 入场） | `bgm_routing_smoke_test` OK 1（v=-32.3 ∈ (-60, -8)） |
| 风声循环 | 运行时置循环（同 BGM 口径）；无缝衔接听感列入 5.1 实机 | `audio_channel_test` OK 6a |
| 停止后恢复 | `stop_ambient` 淡出后停止并清 stream，同路径再启动不被幂等早退误判；冒烟首进主菜单风声正常发声（先例：`stop_bgm` 同构语义） | `audio_channel_test` OK 6（开-停-开恢复） + `bgm_routing_smoke_test` OK 1 |
| 在场精英切曲 | 精英/非最终 BOSS 在场播精英曲：普通关战斗中出生精英即切；精英关开场（精英在场）即精英曲；复用 `play_bgm` 幂等，状态不变无副作用 | `bgm_routing_smoke_test` OK 3b/3.1 |
| 击杀回常规 | 最后一只在场精英/BOSS 死亡动画收口（`queue_free` 后回调）即切回常规曲：普通关出生精英被杀回常规；精英关开场精英被杀回常规 | `bgm_routing_smoke_test` OK 3c/3.2 |
| 最终关不随在场切换 | 最终关 BOSS 在场时维持最终BOSS曲（出生侧复核被最终关守卫拦截，冒烟断言 BOSS 在场 + BGM 仍为最终曲）；击杀即过关无切回行为 | `bgm_routing_smoke_test` OK 4d |
| 读档按在场选曲 | 恢复收口 `_apply_stage_bgm()` 后按恢复后真实在场复核：第 3 关精英在场存档读档 → 精英曲（冒烟留档/读档往返验证） | `bgm_routing_smoke_test` OK 3.3 |

## 既有"音频播放通道"需求不变项

- `play_bgm` 幂等早退/`stop_bgm` 清 stream 恢复语义：未改动判定结构，仅播前加 `_set_stream_loop`（audio_channel_test OK 5 全通过，无回归）。
- 结算第一时刻停 BGM：未改动（bgm_restore_flow_test OK 2）。
- 循环音效通道/一次性音效池：未触碰（audio_channel_test OK 3/4 全通过）。

## 实机确认清单（task 5.1 试听校准入口）

> 待用户实机试听确认；确认后回写常量（audio_manager `AMBIENT_VOLUME_DB` /
> `AMBIENT_FADE_IN_SEC` / `AMBIENT_FADE_OUT_SEC`，参照"定稿值回写"注释先例）。

- [ ] 风声 -8dB 音量与主旋律叠放是否合适（偏响/偏轻回写 `AMBIENT_VOLUME_DB`）
- [ ] 风声淡入 1.5s / 淡出 1.0s 时长听感（突兀则回写时长常量）
- [ ] 主菜单首页曲 + 风声双声叠放浑浊度
- [ ] 商店曲 ↔ 战局各曲（常规/精英或小BOSS/最终BOSS）切换衔接无刺耳
- [ ] 首页曲与风声、各战局曲播完一遍无缝循环（重点：新转 ogg 首次导入默认 loop=false 后仍循环）
- [ ] "继续"直达战局 / 进选人画面时风声淡出过渡自然
- [ ] 战局切曲（过关进下一关）即切无混叠过渡为既定 Non-Goal，确认可接受
- [ ] 精英/BOSS 在场 ↔ 击杀后常规曲的双向切换衔接（含精英关开场精英曲、击杀即切常规的时机听感）
