## 1. 音频素材产线（离线 ffmpeg）

- [x] 1.1 生成切分文件：`click2_press.ogg`（原片 0.000–0.030s + ~5ms 淡出）、`click2_release.ogg`（原片 0.104–0.146s + ~5ms 淡出）入库。验证：ffprobe 时长 ≈0.030s / ≈0.042s，Godot 编辑器导入成功并生成 .import，试听两片各无咔喇杂音
- [x] 1.2 生成反转文件：`change_scene_reverse.ogg`（对 `change_scene.ogg` 做 areverse）入库。验证：ffprobe 时长 ≈0.380s，试听为原声时间反转，编辑器导入成功
- [x] 1.3 确认 `click1.ogg` 保持原样未入库任何新引用。验证：`rg click1` 仅命中素材文件自身，SOUNDS 表无该键

## 2. AudioManager 能力扩展

- [x] 2.1 更新 `SOUNDS` 键表：移除 `click2`，新增 `click2_press`、`click2_release`、`change_scene_reverse`。验证：项目启动 preload 全部成功，运行中无"音效 key 不存在"警告
- [x] 2.2 `play_sfx` 扩展参数 `volume_db := 0.0` 与 `base_pitch := 1.0`（抖动围绕基准语义并入 pitch 计算，注释写明），既有调用与默认行为逐比特不变。验证：attack/slime_die/footstep 现有三处调用照旧播放（音量、音高无变化）
- [x] 2.3 新增 `stop_sfx(key)`：池内按当前 stream 对应键反查并 stop；play 时记录键与播放器映射。验证：临时脚本播一声后 stop_sfx 立即静音，对无此键在响的播放器无影响
- [x] 2.4 新增 `play_sfx_delayed(key, delay_sec, ...)`（create_timer 后走常规 play_sfx）与 `play_dice_shake_wave()`（主声 + 2 层回声常量：+60ms/+120ms、-12dB、抖 ±0.04）。验证：临时调用听到一组三层、层数恒为 3

## 3. 按钮中央挂钩

- [x] 3.1 `audio_manager._ready` 挂 `get_tree().node_added`：`node is BaseButton` 时连接 `mouse_entered`/`button_down`/`button_up`（连接前 `is_connected` 防护，对齐 tooltip_manager 惯例）；回调内 `disabled` 即静默。验证：主菜单按钮 hover/按下/弹起三声齐全；buff 调试面板等代码生成的按钮同样齐全；结算面板禁用按钮 hover 无声
- [x] 3.2 hover 触发带 0.1s 去重窗（`play_sfx("button_hover", 0.0, 0.1)`）。验证：快速扫过一排按钮只响一声，慢速逐个粘滞仍各有其声

## 4. 骰子波/单体接线

- [x] 4.1 `game_manager` 两处波触发循环（生成波、重置波）改为波起点调用 `AudioManager.play_dice_shake_wave()`；`_roll_dice` 单体重掷处加 `AudioManager.play_sfx("dice_shake")`（默认无抖动）。验证：入局多只史莱姆同时滚只闻一组三层；单体色变/骰面重掷只一声；帧变化不发任何新声（守住 impact-frame-sfx 既有约束）

## 5. 转场双向接线

- [x] 5.1 `scene_transition.transition_to`：cover_tween 启动处播 `change_scene`，reveal_tween 启动处播 `change_scene_reverse`；不 stop、不循环、不 await。验证：转场降幕/升幕各一声且升幕为反向音色，转场总时长与动画参数逐比特一致

## 6. 过关金币滚动配音

- [x] 6.1 `effect_manager.label_num_rolling_effect` 增加 `coin_sfx`（默认 false）与 `max_coin_sfx := 20`：开启时随显示整数递增同步播 coin（数值为几播几声，上限 20 声均匀分布，`COIN_ROLL_PITCH := 1.5` 置于 effect_manager）；`game_manager._do_stage_clear_effect` 四处调用（含汇总行）传 `coin_sfx=true`。验证：数值 0/3/15 → 0/3/15 声，150/1000 → 恰 20 声且逐帧分布不堆叠；终局结算三行滚动完全无声

## 7. 气泡错误音

- [x] 7.1 `alert_bubble.show_alert` 在 kill-and-restart 重置后、开启动画前播 `AudioManager.play_sfx("error", 0.0, 0.2)`。验证：能量不足触发气泡弹出即响且与 0.16s 弹出段同步收尾；连续触发只响一声

## 8. 全流程手验

- [x] 8.1 手验清单：splash → 选人确认 → 入局（生成波/单体重掷/波重置）→ 转场 → 商店与按钮群 hover/点击 → 能量不足气泡 → 过关结算四行（按数值配声）→ 终局结算三行 → 再玩一次/退出；暂听两个结算界面与气泡在 paused 中照响；检查点击二声不早至。验证：清单全绿、无 key 缺失警告、既有战斗音效（攻击/死亡/脚步）回归无感
