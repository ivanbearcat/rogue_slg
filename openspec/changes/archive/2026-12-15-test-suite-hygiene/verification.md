# Verification: test-suite-hygiene

## 全量 headless 回归（2026-12-15，Godot 4.8-stable，test-suite-hygiene 6.4 / 7.1）

活测试入口全绿：37/37 退出码 0（scene_flow_visual_test 为窗口渲染类，不入 headless 口径，
与 test/visual/ 探针同列；check_phase7 等诊断工具已迁 test/diag/，不入活测试口径）。

| 入口 | 退出码 | 耗时 | 留档行 |
|---|---|---|---|
| root/check_tooltip_api | 0 | 1.4s | RESULT: PASS |
| root/check_dynamic_tooltip | 0 | 0.9s | RESULT: PASS |
| root/check_gap_keys | 0 | 0.9s | RESULT: PASS |
| root/check_phase8 | 0 | 1.3s | RESULT: PASS |
| root/check_phase9 | 0 | 1.0s | RESULT: PASS |
| root/check_setting_esc_close | 0 | 2.7s | RESULT: PASS |
| root/smoke_gate_tooltip | 0 | 0.9s | RESULT: PASS |
| root/check_help_shortcut_alignment | 0 | 1.0s | RESULT: PASS |
| root/check_hot_switch | 0 | 1.1s | RESULT: PASS |
| effect/effect_autoload_governance_test | 0 | 0.9s | PASS: enabled 插件清单无 addons/fx/plugin.cfg；PASS: scripts/ 与 scenes/ 零外部特效库入口引用（VFX./EnvVFX./Fx. 调用）；Total: 11 | Passed: 11 | Failed: 0 |
| effect/fireflies_port_test | 0 | 2.3s | PASS: effect_manager.gd 零 VFX 调用；PASS: effect_manager.gd 零 Fx 调用；Total: 30 | Passed: 30 | Failed: 0 |
| effect/window_shake_core_test | 0 | 7.9s | PASS: 驻留停止幂等（未在跑时零副作用）；PASS: 一次性抖动重启覆盖驻留（覆盖后驻留不复活）；Total: 15 | Passed: 15 | Failed: 0 |
| effect/window_shake_flow_test | 0 | 31.9s | PASS: game_manager 负向源码扫描：移除时刻与血瓶/商店/技能替换零接线；PASS: scorched_earth 负向源码扫描：pre_hero_turn 扣血零接线；Total: 38 | Passed: 38 | Failed: 0 |
| save/save_codec_test | 0 | 0.9s | [PASS] save.bin 仍为最近完整档；[PASS] 只有残留 tmp 时 has_valid_save=false；=== SaveCodec 测试：通过 36 / 失败 0 === |
| save/save_close_test | 0 | 5.1s | （退出码 0，无汇总行——探针/链式入口） |
| save/save_close_checker | 0 | 0.9s | [PASS] 回合边界无锁（action_lock=false）；[PASS] 回合边界公共锁为空；=== SaveCloseChecker：通过 5 / 失败 0 === |
| save/save_flow_phase1 | 0 | 11.3s | [PASS] 盘上数据与内存快照一致（roundtrip）；[PASS] 进度展示与快照一致；=== SaveFlow(phase=1) 测试：通过 64 / 失败 0 === |
| save/save_flow_phase2 | 0 | 12.8s | [PASS] 6.1 通关退出后存档槽已清空；[PASS] 6.1 run 结束后主菜单继续禁用；=== SaveFlow(phase=2 wrapper) 测试：通过 57 / 失败 0 === |
| buff/buff_test_scene | 0 | 2.7s | Total: 85 | Passed: 85 | Failed: 0；ERROR: Attempt to open script 'res://scripts/buff/swarm_heart_buff.gd' resulted ；ERROR: Failed loading resource: res://scripts/buff/swarm_heart_buff.gd. |
| buff/integration_test_scene | 0 | 1.1s | PASS: 6.6_desperation_immunity: death_immunity_used should be false (not used ye；PASS: get_family_buffs_api_and_flash_logic: get_family_buffs('nonexistent') shou；Passed: 27 | Failed: 0 |
| buff/validate_integration_guard | 0 | 0.9s | （退出码 0，无汇总行——探针/链式入口） |
| audio/audio_channel_test | 0 | 5.6s | [AUDIO-TEST] === 音频通道测试全部通过 === |
| audio/bgm_pick_test | 0 | 1.5s | [BGM-PICK-TEST] === 选曲纯函数测试全部通过 === |
| audio/hook_sound_test | 0 | 16.4s | [HOOK-TEST] === 战局反馈挂点观察开始 ===；[HOOK-TEST] === 战局反馈挂点观察全部通过 === |
| audio/bgm_restore_flow_test | 0 | 29.6s | [BGM-TEST] === BGM 停止恢复 E2E 全部通过 === |
| audio/bgm_routing_smoke_test | 0 | 31.5s | [BGM-SMOKE] === 场景 BGM 调度冒烟开始 ===；[BGM-SMOKE] === 场景 BGM 调度冒烟全部通过 === |
| scene/drop_selection_ui_test | 0 | 4.9s | DROP_SELECTION_TEST_ALL_PASS |
| scene/help_ui_tooltip_test | 0 | 3.1s | HELP_UI_TOOLTIP_TEST_ALL_PASS |
| scene/level_up_card_select_test | 0 | 4.5s | LEVEL_UP_CARD_TEST_ALL_PASS |
| scene/reset_turn_test | 0 | 5.4s | [PASS] 重置后购买镜像一致（已购行不入池）；[PASS] resonance_ramp 随重置恢复；RESET_TURN_TEST_ALL_PASS |
| scene/scene_flow_test | 0 | 15.5s | [FLOW-TEST] === 场景流测试全部通过 === |
| scene/scene_transition_test | 0 | 5.1s | [SMOKE] === transition test start ===；[SMOKE] === ALL PASS === |
| scene/ui_alert_bubble_test | 0 | 3.6s | [ALERT_TEST] PASS D4 金币不变；[ALERT_TEST] PASS E Alt+3 输入在图标路径不重复发射；[ALERT_TEST] PASS E 复核：'3' 动作键 ≠ Alt+3 快捷键（仅图标路径发射，单实例语义成立） |
| scene/splash_leak_regression | 0 | 2.8s | [regression] EXIT_CODE=0 PASS |
| end_settlement/startup_probe | 0 | 8.3s | （退出码 0，无汇总行——探针/链式入口） |
| end_settlement/flow_probe | 0 | 34.3s | （退出码 0，无汇总行——探针/链式入口） |
| end_settlement/totals_probe | 0 | 8.6s | [PASS] 4.2 败局总金币=毛收入（含已花部分，非余额 25）；[PASS] 4.2 败局总得分=全程累计毛收入（非关内分）；=== RunTotals 探针：通过 25 / 失败 0 === |

## 关键修复验证（与 tasks.md 各任务验证条款对应）

- B3 headless 同步回退：bgm_routing_smoke_test 矩阵全 OK、scene_flow_test 全过、save_flow_phase2 57/0、splash_leak_regression EXIT_CODE=0
- B1 buff 测试：buff_test_scene Total 85 / Failed 0（9 个曾失败用例全转 PASS）
- B4 fireflies：30/30 PASS
- B2 i18n：check_help_shortcut_alignment RESULT PASS（①②③④⑤ 全过、9 语言 translate 命中）、check_hot_switch PASS
- B5 脚本缺陷：run_buff_tests.gd 已删（85 用例口径由场景版承担）；validate_integration -s 守卫输出指引正常退出；integration_test_scene 27/0；save_close_checker 紧随 save_close_test 复跑 5/0
- B6 迁移：test/diag/ + test/visual/ 落位，res://test/ 引用 grep 零断链；splash_leak_regression 转正留原地
