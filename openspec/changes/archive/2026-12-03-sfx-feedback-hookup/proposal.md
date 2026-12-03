## Why

战局里最关键的反馈时刻（掉血、血瓶得失、赋能、终局胜负、过关结算）目前几乎全部无声，音频资产已备好却零接线；同时 `audio/sfx/` 下 wav/mp3 与 ogg 混用（gameover.wav 达 2.9MB），格式不统一。

## What Changes

- 新增 7 个音效接线（全部经 AudioManager 现有 `play_sfx` 收口）：
  - **掉血**（damage_taken）：`_apply_hp_damage()`（覆盖回合结算两处调用）+ `last_stand_buff` / `scorched_earth_buff` 两处 debuff 直写扣血点，共三个显式挂点；不钩 `player_hp` setter，读档灌入天然无声。
  - **获得血瓶**（bubble）：得分达标发放（`_apply_score_heal()`）与战场补给（`_apply_war_supply_heal()`）两处；一波多瓶经短去重窗只响一声。
  - **吃血瓶**（human_gulp_2）：`_on_potion_button_pressed()` 过守卫后（真实消耗时）。
  - **能量注入**（torch_loop）：赋能设置时开启循环，技能施放耗能复位 / 取消赋能时停止；循环走 AudioManager 新增专用循环通道（避免被一次性音效池抢槽）；场景切换与终局结算弹窗各加保险停止；读档恢复赋能态不复燃。
  - **游戏失败**（gameover）/ **游戏胜利**（victory）：`end_settlement_ui` 按 result 分支，结算层弹出的第一时刻播放；同一时刻停掉 BGM。
  - **过关打字机**（keypress）：`typewriter_effect` 增加可选逐字发声参数（复用 `label_num_rolling_effect` 的 coin_sfx 阈值发声模式），仅过关结算纸面三行文字启用；终局结算标题不启用。
- 配套修复停 BGM 引发的回归：`play_bgm` 对"同 stream 已停止"的早退判据需放行（否则结算停 BGM 后下一局全程无声）。
- 音频格式统一：`human_gulp_2.wav`、`gameover.wav`、`victory.wav`、`keypress.wav`、`bubble.wav` 转 OGG（删除原文件与旧 `.import`），`damage_taken.mp3` 转 OGG；`torch_loop.ogg` 翻转导入参数 `loop=true`。BGM 文件不动。

## Capabilities

### New Capabilities

（无）

### Modified Capabilities

- `platform-meta`: 音频播放通道需求扩展（循环音效通道：play/stop 语义、场景切换保险停止、循环流导入循环标记）与音效家族扩展（战局反馈音效家族：掉血/获得血瓶/吃血瓶/赋能火把；结算音效：胜利/失败 + BGM 停止与再局恢复；打字机逐字音效）。

## Impact

- `scripts/autoload/audio_manager.gd`：新增循环通道（专用播放器 + `play_loop_sfx`/`stop_loop_sfx`）；`stop_bgm`/`play_bgm` 早退判据修正；SOUNDS 字典新增 7 键（全部 `.ogg`）。
- `scripts/game_manager.gd`：`_apply_hp_damage`、`_apply_score_heal`、`_apply_war_supply_heal`、`_on_potion_button_pressed`、过关结算三处 `typewriter_effect` 调用加音。
- `scripts/ui/skill_1_ui.gd`：`_skill_power_up` 赋能设置处开循环；`_on_skill_power_reset` 停循环。
- `scripts/buff/last_stand_buff.gd`、`scripts/buff/scorched_earth_buff.gd`：直写扣血处加音。
- `scripts/end_settlement_ui.gd`：结算弹出按 result 播胜利/失败音 + `stop_bgm()`。
- `scripts/autoload/effect_manager.gd`：`typewriter_effect` 增加逐字音参数。
- `scripts/autoload/scene_transition.gd`：转场时保险停循环通道。
- `audio/sfx/`：6 个文件转 OGG，删旧格式与 `.import`；`torch_loop.ogg.import` 置 `loop=true`。
- 音量按项目惯例：默认 0dB 起步，试听校准后回写常量（参照 `STAGE_CLEAR_VOLUME_DB` 先例）。
- 不改 BGM 文件与选人/主菜单行为（它们本就无 BGM）。
