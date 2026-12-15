## Why

新一批 BGM 资产（`audio/bgm/` 7 个文件）已入库但零接线：战局仍用临时占位的 吃豆人.mp3，主菜单与商店全程无声，普通/精英/BOSS/最终关也没有差异化的音乐氛围。格式上 `bgm/` 下 mp3/wav 与 ogg 混用，与 `sfx/` 已统一的 OGG 口径不一致。

## What Changes

- **BGM 调度接线**（全部经 AudioManager 既有 `play_bgm` 收口）：
  - **主菜单**（splash）：首页.ogg + 风.ogg 双轨——主旋律走 `play_bgm`，风声走新增环境音层 `play_ambient`（-8dB）；风声**只在 splash 响**，且淡入插入、离开时淡出（自然过渡，不硬切）。
  - **选人画面**（hero_select）：显式补播首页.ogg（幂等，覆盖"再玩一次"从结算返回时的无声路径）+ 淡出风声。
  - **战局**：摘除 吃豆人.mp3 占位调用，按 `stage_info.json` 关卡类型选曲——最终关 → 最终BOSS.ogg；精英关与非最终 BOSS 关 → 精英或小BOSS.ogg；普通关 → 常规.ogg。选曲锚定三处 `stage_start` 发射点（新开局 / 读档恢复 / 商店后进下一关）；商店打开切 商店.ogg，关闭后随 `stage_start` 切回战局曲。
- **战局进行中随在场动态切曲**（用户补充定案）：非最终关战场存在精英史莱姆或非最终 BOSS 时播精英或小BOSS曲，全部被击杀后切回常规曲；最终关全程最终BOSS曲。
- **AudioManager 新增环境音层**：独立播放器（Music 总线）+ `play_ambient`/`stop_ambient`（幂等早退、淡入/淡出）；BGM 与环境音统一**运行时**置循环（`stream.loop = true`），不手改 `.import`。
- **音频格式统一（BGM 面）**：常规.mp3、最终BOSS.mp3、精英或小BOSS.mp3、风.wav 转 OGG（ffmpeg libvorbis，转换后保留原文件）；吃豆人.mp3 不转不删、仅摘除引用（用户定案）。

## Capabilities

### New Capabilities

（无）

### Modified Capabilities

- `platform-meta`: 新增"场景 BGM 调度"需求（场景/关卡类型 → 曲目映射、BGM 循环、环境音层与仅 splash 的风声、商店开关的音乐切换、循环不依赖导入参数）；既有"音频播放通道"等需求不变。

## Impact

- `scripts/autoload/audio_manager.gd`：新增 ambient 通道（专用播放器 + `play_ambient`/`stop_ambient` 淡入淡出）；`play_bgm` 播前运行时置循环。
- `scripts/game_manager.gd`：`_ready` 的 BGM 占位调用（336 行）换成 `stop_ambient()`；新增按关卡类型选曲的纯函数与 `_apply_stage_bgm()`；三处 `stage_start` 锚点调用；商店打开处切商店.ogg；新增在场动态切曲 `_refresh_battle_bgm()`（精英/非最终 BOSS 在场 ↔ 击杀后常规）与出生/读档侧挂点。
- `scripts/slime_small.gd`：精英/BOSS 死亡动画收口（`queue_free` 后）回调战局复核在场切曲。
- `scripts/ui/splash_menu.gd`：`_ready` 播 首页.ogg + 风.ogg。
- `scripts/ui/hero_select.gd`：`_ready` 补播首页.ogg + 淡出风声。
- `audio/bgm/`：新增 4 个 .ogg（编辑器重导入自动生成 `.import`）；原 mp3/wav 保留。
- 一次性安装 ffmpeg（winget）用于转换；不新增 autoload、不改总线结构（`music_volume` 滑条继续管 Music 总线）。
- 测试：`audio_channel_test` / `bgm_restore_flow_test` 回归，新增选曲纯函数与环境音通道断言。
