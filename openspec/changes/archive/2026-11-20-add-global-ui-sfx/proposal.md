## Why

游戏在 UI 交互（按钮悬停/按压）、骰子波浪滚动、场景转场、过关金币滚动、提示气泡弹出上目前完全无声：`AudioManager.SOUNDS` 已预注册 `button_hover`/`dice_shake`/`change_scene`/`click2`/`coin`/`error` 六个音效键，但没有任何调用点。本变更补上这层可听反馈，统一接在已有系统上，同时补齐 AudioManager 缺失的播放控制能力。

## What Changes

- **AudioManager API 扩展**（默认行为向后兼容，遵守既有 `impact-frame-sfx` 中"未启用参数的音效行为不变"要求）：
  - `play_sfx` 增加可选 `volume_db`（按次音量）
  - 增加固定基准 `pitch`（非随机抖动；coin 变速压短用）
  - 增加按需 `stop` 能力与延迟触发（回声叠层用）
- **UI 音效中央挂钩**：以统一入口自动挂接全部 `BaseButton` 的 `mouse_entered` / `button_down` / `button_up`（实现方式：挂在现有 autoload 内，避免新注册 autoload，详见 design）。已禁用（`disabled`）的按钮悬停与点击 SHALL 静默。
- **音频素材产线**（离线处理，一次性）：
  - `click2.ogg` 切分为 `click2_press.ogg`（咔A）+ `click2_release.ogg`（咔B），一并清掉尾部 0.48s 静音
  - 新增 `change_scene_reverse.ogg`（原 `change_scene.ogg` 时间反转）
  - 现存 `click1.ogg` 保持未使用、不删除
- **六处接线**：
  1. 按钮 hover → `button_hover`（同键去重窗 0.1s，防扫过连响）
  2. 按钮按下 → `click2_press`（click2 咔A）；弹起 → `click2_release`（click2 咔B）
  3. 骰子滚动 → `dice_shake` **按"波"播不按"只"播**：生成波/重置波各在波起点播一次主声 + 2 层轻叠回声（+60ms/+120ms、-12dB、音高抖 ±0.04）；单体 `_roll_dice` 重掷各播一次（纯主声）
  4. 转场：帘子铺下（cover tween 起）播 `change_scene`；拉开（reveal tween 起）播 `change_scene_reverse`
  5. coin → 过关结算界面（clear_stage_ui 的 4 行金币数字滚动）**每行滚动开始时播一次**，pitch 基准 ≈1.5 使 0.75s 音压进 0.5s 与滚动同长；终局结算（end_settlement_ui）不挂
  6. error → `alert_bubble.show_alert` 弹出时播（dedup 0.2s，配合 kill-and-restart 复播语义）

## Capabilities

### New Capabilities

- `global-ui-sfx`: 全局 UI/事件音效接线——按钮悬停与按压双声、骰子波浪滚动的分层播放、转场双向配乐、过关金币滚动配速、提示气泡错误音，以及为支撑以上接线而扩展 AudioManager 播放能力（音量/基准音高/停发/延迟）所约定的行为兼容性。

### Modified Capabilities

<!-- 无：既有能力的需求文本均不变。coin 仅挂过关界面、点击音为新增行为，均由新能力承载。 -->

## Impact

- **代码**：
  - `scripts/autoload/audio_manager.gd`：SOUNDS 键更新（`click2_press`/`click2_release` 替换 `click2`，新增 `change_scene_reverse`），`play_sfx` 参数扩展、stop/延迟能力
  - `scripts/game_manager.gd`：两处生成波骰子循环、`_roll_dice`、`_do_stage_clear_effect` 四处滚动调用点
  - `scripts/autoload/scene_transition.gd`：cover/reveal tween 起点各加一次播放
  - `scripts/ui/alert_bubble.gd`：`show_alert` 开头加 error 播放
  - 新增中央挂钩逻辑（位于 AudioManager 内或一个随其初始化的脚本，design 定）
- **资产**：`audio/sfx/` 下新增 3 个文件（`click2_press.ogg`、`click2_release.ogg`、`change_scene_reverse.ogg`）
- **风险**：click2 切分点若切在非静音处会咔喇（已测得静音区间 0.026~0.110s 与尾部，切在其中风险低）；中央挂钩需防对同一按钮重复连接；回声叠层依赖新 volume_db 参数（先加参数再接线，任务顺序上约束）
