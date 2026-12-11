# Tasks

## 1. ffmpeg 安装与 BGM 格式转换

- [x] 1.1 `winget install ffmpeg` 安装并验证 `ffmpeg -version` 可用；验证：命令行可正常输出版本信息
- [x] 1.2 用 ffmpeg 转换 4 个 BGM 文件为同名 .ogg（`-c:a libvorbis -q:a 5`）：`audio/bgm/常规.mp3`、`最终BOSS.mp3`、`精英或小BOSS.mp3`、`风.wav`；原 mp3/wav 与其 `.import` 保留，吃豆人.mp3 不转不删；验证：4 个 .ogg 生成且可用播放器试听，git status 只增不改不删

## 2. AudioManager：环境音通道与运行时循环

- [x] 2.1 `audio_manager.gd` 新增环境音专用播放器（Music 总线）与 `play_ambient(path)` / `stop_ambient()`：同 stream 在播幂等早退、停止淡出后 `stop()` 并清 stream（与 `stop_bgm` 同构）；验证：脚本直调 开-停-开 序列可正常重新发声，重复 `play_ambient(同路径)` 不重播不叠声
- [x] 2.2 `play_ambient` 淡入（-60dB → `AMBIENT_VOLUME_DB := -8.0`，约 1.5s）、`stop_ambient` 淡出（→ -60dB 约 1.0s 后停止），Tween 重复调用先 kill 旧动画防叠加；验证：进主菜单风声渐强无爆音、离开渐弱无硬切
- [x] 2.3 `play_bgm`/`play_ambient` 播前运行时置 `stream.loop = true`（不手改 `.import`）；验证：任一 BGM/风声播完一遍无缝循环，新增 ogg 首次导入（默认 loop=false）不影响循环
- [x] 2.4 补测试断言（test/scripts/audio）：ambient 播放器在 Music 总线、目标音量 -8dB、幂等与停止清 stream 语义；`audio_channel_test` / `bgm_restore_flow_test` 既有断言不回归；验证：音频测试全绿

## 3. 战局选曲接线（game_manager）

- [x] 3.1 新增 static 纯函数 `pick_stage_bgm_path(stage_num, stage_type, max_stage)`：最终关（`stage_num >= max_stage`）→ 最终BOSS.ogg；`BOSS`/`精英` → 精英或小BOSS.ogg；缺省普通 → 常规.ogg；路径常量放 game_manager 并逐字面量标注 `# NO_TRANSLATE 资源路径`；验证：直调纯函数断言四类入参映射正确（含 stage_num == max_stage 的 BOSS 行走最终曲分支）
- [x] 3.2 新增实例包装 `_apply_stage_bgm()`：按 `Current.count_stage` 查 `stage_info_json_data` 行与最大关卡号，调 `play_bgm(pick_stage_bgm_path(...))`；验证：读档/新开局/切关三路径调用后 BGM 与关卡类型一致
- [x] 3.3 三处 `stage_start` 发射点紧邻调用 `_apply_stage_bgm()`：新开局 `_ready` 流程（原 412 行）、读档恢复收口（`finish_restore` 之后、`from_reset` 提前 return 分支不调）、过关商店关闭后进下一关（原 2442 行）；验证：三条入场路径选曲分别正确（见 3.5 冒烟）
- [x] 3.4 `_ready` 原 336 行 吃豆人.mp3 占位调用换成 `stop_ambient()`（覆盖"继续"直达战局停风声）；过关商店打开（`shop_ui.show()` 处）调 `play_bgm(商店.ogg)`（`# NO_TRANSLATE`）；验证：进战局不再播吃豆人、商店打开即切商店曲
- [x] 3.5 冒烟验证三条入场路径 × 关卡类型矩阵：新开局第 1 关 → 常规曲；读档第 12 关 → 最终BOSS曲；从结算"再玩一次"重开 → 第 1 关常规曲（非上局最终曲）；过关 11 → 12 商店关闭后 → 最终BOSS曲；验证：各路径曲目正确

## 4. 菜单挂点（splash / hero_select）

- [x] 4.1 `splash_menu.gd` `_ready` 调 `play_bgm(首页.ogg)` + `play_ambient(风.ogg)`（`# NO_TRANSLATE`）；验证：主菜单双声叠放、风声淡入、循环不断
- [x] 4.2 `hero_select.gd` `_ready` 调 `play_bgm(首页.ogg)`（幂等补播）+ `stop_ambient()`；验证：从主菜单进入旋律延续风声淡出；从结算"再玩一次"进入旋律正常响起

## 5. 试听校准与集成冒烟

- [ ] 5.1 实机试听：风声 -8dB 与淡入/淡出时长按听感回写常量；商店曲/战局各曲切换无刺耳衔接；验证：常量回写（含"定稿值回写"注释，参照先例）
- [x] 5.2 回归既有测试：`audio_channel_test` / `bgm_restore_flow_test` / scene_flow、save_flow 相关流程测试全绿；验证：无回归
- [x] 5.3 对照 `specs/platform-meta` delta 逐场景自查（主菜单双声/选人延续/选人直入补播/按类型选曲/最终关选曲/读档选曲/商店开关/BGM 循环/风声仅主菜单/自然插入/风声循环/停止后恢复）；验证：每条 Scenario 有对应观察结果并记录 verification.md

## 6. 在场动态切曲（用户补充需求：精英/小BOSS在场播精英曲，击杀后回常规）

- [x] 6.1 `game_manager` 新增 `_refresh_battle_bgm()`：非最终关按在场情况切曲（精英/非最终 BOSS 在场 → 精英或小BOSS曲；全部离场 → 常规曲；最终关守卫不切），复用 `play_bgm` 幂等早退；验证：函数级断言在场/清空两种状态映射正确（含最终关不动）
- [x] 6.2 出生侧挂点：精英/BOSS 实际入场（spawn 路径加入 `enemys` 处）后复核切曲；验证：普通关战斗中出生精英 → 即切精英曲
- [x] 6.3 移除侧挂点：死亡收口处（击杀流程完成、实体离场后）复核切曲；验证：精英关开场即精英曲，精英被击杀后即切常规曲
- [x] 6.4 读档收口复核：`_apply_stage_bgm()` 后按恢复后的真实在场情况复核；验证：读档到精英在场/已清空两种局面分别播对应曲
- [x] 6.5 冒烟扩展（bgm_routing_smoke_test）：普通关战斗中出生精英切曲→移除回常规、精英关开场精英曲→击杀后回常规、最终关不随在场切换；回归既有测试全绿

## Workflow follow-up

- 按 config.yaml 规则先 `openspec sync` 把 delta 并入主 spec（platform-meta），再归档，不得跳过。
- 归档后实机再冒烟一次首页/商店/战局全路径 BGM。
