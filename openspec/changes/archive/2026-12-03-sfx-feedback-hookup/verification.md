# 平台 delta 场景自查记录（task 7.3）

对照 `specs/platform-meta/spec.md` 逐 Scenario 的观察结果。
无头证据 = 本仓 `test/scripts/audio/` 下三个命令行测试（Godot 4.7 headless 实跑）；
实机项 = 需带音频输出实跑确认听感，清单见文末，对应 task 7.1。

| Scenario | 观察结果 | 证据 |
| --- | --- | --- |
| 既有调用行为不变（标准音量/音高立即播放） | 无回归：scene_flow / window_shake_flow(23/23) / save_flow phase1(63/63) 全绿；`play_sfx` 未传参路径未改动 | 既有回归套件实跑 |
| 显式参数生效（抖动/去重/音量/延迟） | 未改动该机制；本次调用侧仅新增传参（dedup 窗 0.3s / 音量常量），语义沿用 progression-sfx 已验证实现 | 代码路径 |
| 循环通道启停 | 开启后持续在播；同键重复启动不叠加（volume 鉴别早退）；跨键替换；显式停/错键停/空键全停/缺键路径均正确 | `audio_channel_test` OK 3a–3d |
| 池满不抢循环 | 一次性音效连发 40 次挤占音效池,循环专用播放器持续在播不受影响 | `audio_channel_test` OK 4 |
| 停 BGM 后新战局恢复 | stop 后 stream 清空、同路径再启动正常发声（单元）；E2E：战局起 BGM → 结算第一时刻停 → 再玩一次 → 新战局 BGM 恢复 | `audio_channel_test` OK 5 + `bgm_restore_flow_test` OK 1–3 |
| 阶梯扣血配音 | 真实盘面 3 只史莱姆（damage=1）实际扣血 → 一声 damage_taken；defense 拉满 damage=0 → 无声 | `hook_sound_test` OK 1/2 |
| debuff 扣血配音 | last_stand 空攻直写 hp-1 → 一声；scorched_earth pre_hero_turn 直写 hp-1 → 一声 | `hook_sound_test` OK 3/4 |
| 读档灌入无声 | 直写灌入（Current 直写 hp/potion,与 apply_run_state 同径）零发声;save_flow phase2 灌入等价段实跑通过（56/57,唯一失败项为基线既有的 2.3 逐实体等价,与音频无关） | `hook_sound_test` OK 5 + save_flow 实跑 |
| 读档赋能不复燃 | 恢复走 current.gd apply 直写 `power_skill`（current.gd:1051）,不经过 `_skill_power_up`/`_on_skill_power_reset`（循环启停仅在此两处）;图标经 `_sync_power_ui` 正常点亮 | 代码路径 + save_flow phase2 赋能恢复段实跑 |
| 获得血瓶配音 / 一波多瓶一声 | `_apply_score_heal` 发放分支与 `_apply_war_supply_heal` 均带 0.3s 短去重窗（复用 play_sfx 既有 dedup 语义）；单波多瓶循环发放同帧内只响一声 | 代码路径（实机确认列入 7.1） |
| 吃血瓶配音 | `_on_potion_button_pressed` 过守卫后发声,无血瓶/满血守卫分支在前不发声 | 代码路径（实机确认列入 7.1） |
| 赋能火把启停 | 能量注入瞬间开；施放耗能复位停；再次按压取消停 | `hook_sound_test` OK 6a/6b/7 |
| 失败/胜利结算配音 + 同刻停 BGM | `_setup_and_show` 收口：result 分支选音、同刻 stop_bgm + 停火把循环；结算态暂停中照常播（AudioManager ALWAYS） | 代码路径 + `bgm_restore_flow_test` OK 2（停 BGM 断言）（实机听感列入 7.1） |
| 过关纸面逐字配音 / 终局标题无声 | `typewriter_effect` 追加 `key_sfx` 可选参数（阈值发声、快进帧最多补一声）；过关三行传 true+音量常量,终局标题未传参保持静音 | 代码路径（实机确认列入 7.1） |

## 实机确认清单（task 7.1 试听校准入口）

> 用户实机试听确认通过（验证通过）：各音量常量默认 0dB 即定稿值，无需回写。

- [x] damage_taken（回合结算/debuff 掉血,`DAMAGE_TAKEN_VOLUME_DB` game_manager + 两个 buff 文件各自常量）
- [x] potion_gain（得分发放/战场补给,`POTION_GAIN_VOLUME_DB` + `POTION_GAIN_DEDUP_WINDOW`）
- [x] potion_use（喝药,`POTION_USE_VOLUME_DB`,与按钮 hover/press 叠放是否浑浊）
- [x] torch_loop（赋能循环,`TORCH_LOOP_VOLUME_DB` skill_1_ui；循环听感连续不断）
- [x] gameover / victory（结算,`END_SETTLEMENT_VOLUME_DB`;与 stage_clear 先后呈现）
- [x] keypress（过关纸面逐字,`TYPEWRITER_KEY_VOLUME_DB`;密度是否可接受,过密需回改规格）
- [x] 停 BGM 后新战局 BGM 恢复（实机完整一局）
