## 1. 音频格式统一

- [x] 1.1 用 ffmpeg 将 `audio/sfx/` 下 5 个 wav（human_gulp_2、gameover、victory、keypress、bubble）与 damage_taken.mp3 转为同名 .ogg（`-c:a libvorbis -q:a 5`），删除 6 个原文件与对应旧 `.import`；验证：目录内仅剩 .ogg，git status 显示删旧增新
- [x] 1.2 编辑 `audio/sfx/torch_loop.ogg.import` 将 `loop=false` 置 `loop=true`，打开 Godot 编辑器确认重导入；验证：循环播放不断（可在编辑器资源预览试听）

## 2. AudioManager：循环通道与 BGM 修复

- [x] 2.1 新增循环专用播放器（Effect 总线）与 `play_loop_sfx(key, volume_db := 0.0)` / `stop_loop_sfx(key)`：同键在播幂等不叠加、跨键替换；验证：脚本直调开-停-开序列无叠声
- [x] 2.2 `stop_bgm()` 同步清空 `_bgm_player.stream`；验证：stop 后调 `play_bgm(同路径)` 正常重新发声
- [x] 2.3 SOUNDS 字典新增 7 键（全部 .ogg）：`damage_taken`、`potion_gain`、`potion_use`、`torch_loop`、`gameover`、`victory`、`keypress`；验证：7 键 preload 无报错、缺键警告路径不受影响

## 3. 战局反馈挂点

- [x] 3.1 `_apply_hp_damage()` 实际扣血分支播 `damage_taken`（带音量常量，默认 0dB）；验证：回合结算掉血一声、无扣血无声
- [x] 3.2 `last_stand_buff` 与 `scorched_earth_buff` 直写 `player_hp -= 1` 处播 `damage_taken`；验证：触发对应 debuff 时掉血有声
- [x] 3.3 `_apply_score_heal()` 发放分支与 `_apply_war_supply_heal()` 播 `potion_gain`（多瓶一波经短去重窗一声）；验证：得分达标发放与战场补给各一声，单波多瓶只响一声
- [x] 3.4 `_on_potion_button_pressed()` 过守卫后播 `potion_use`；验证：有效按压有喝药声，无血瓶/满血按压无声

## 4. 赋能火把循环

- [x] 4.1 `skill_1_ui._skill_power_up` 赋能设置处 `play_loop_sfx("torch_loop")`，`_on_skill_power_reset` 处 `stop_loop_sfx("torch_loop")`（含音量常量）；验证：赋能开声、施放耗能复位停、再次按压取消停
- [x] 4.2 `scene_transition.gd` 转场收口处停止循环通道；验证：赋能中经暂停菜单退出/结算退出，战斗外无声
- [x] 4.3 `end_settlement_ui._setup_and_show` 开头停循环通道；验证：赋能态下失败/胜利结算弹出即停火把

## 5. 结算音效与停 BGM

- [x] 5.1 `end_settlement_ui._setup_and_show` 弹层第一时刻按 result 分支播 `victory`/`gameover`，同刻 `stop_bgm()`；验证：两态第一时刻各一声、结算动效节奏不变
- [x] 5.2 回归验证"停 BGM 后新战局恢复"：胜利/失败结算 → 再玩一次 → 新战局 BGM 正常播放（修复见 2.2）

## 6. 打字机逐字音

- [x] 6.1 `effect_manager.typewriter_effect` 追加 `key_sfx := false` 可选参数，按字符显现进度阈值发声（复用 coin 滚动的阈值模式，快进帧一次最多补一声）；验证：默认不传参全静音（终局标题回归不受影响）
- [x] 6.2 过关纸面三行 `typewriter_effect` 调用启用逐字音（带音量常量）；验证：每字符一声、与字符同刻，终局标题无声

## 7. 试听校准与冒烟

- [x] 7.1 实机试听全部 7 音，音量常量按听感回写（参照 STAGE_CLEAR_VOLUME_DB 先例，先例含"定稿值回写"注释）；验证：常量回写、无刺耳叠声
- [x] 7.2 冒烟回归：跑既有 scene_flow / save_flow / window_shake_flow 相关测试确认无回归；验证：既有测试全绿
- [x] 7.3 对照 specs/platform-meta delta 逐场景自查（阶梯扣血/debuff 扣血/读档灌入无声/读档赋能不复燃/池满不抢循环/停 BGM 恢复）；验证：每条 Scenario 有对应观察结果并记录
