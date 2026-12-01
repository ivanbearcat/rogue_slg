## 1. AudioManager 参数化

- [x] 1.1 扩展 `play_sfx(key, pitch_jitter := 0.0, dedup_window := 0.0)`：去重窗口内同键丢弃本次调用、抖动时设播放器 `pitch_scale`、无抖动时强制复位 `pitch_scale = 1.0`；验证：默认参数调用等价旧行为，UI 音（button_hover 等）音高正常

## 2. 音效触发点迁移

- [x] 2.1 hero.gd 新增 `FRAME_SFX` 全局注册表（键=完整动画名，当前仅 `"soldier_skill_1": {2: "attack"}` 与 `"soldier_skill_2": {3: "attack"}` 两项，`skill_3` 暂不绑）与 `_on_animated_sprite_2d_frame_changed()` 处理函数（动画名查表无条目即返回，帧下标匹配 → `play_sfx("attack")`）；验证：脚本解析无错
- [x] 2.2 hero.tscn 给 `Area2D/AnimatedSprite2D` 加 `[connection signal="frame_changed" ...]` 连接；验证：编辑器载入无连接报错
- [x] 2.3 slime_small.gd 新增 `"die"→{3: "slime_die"}` 帧表与帧处理函数（调用 `play_sfx("slime_die", 0.15, 0.05)`）；验证：脚本解析无错
- [x] 2.4 slime_small.tscn / slime_small_red.tscn / slime_small_yellow.tscn / slime_small_blue.tscn 逐一新增 `frame_changed` 连接；验证：四场景载入无连接报错
- [x] 2.5 skill_system.gd 删除第 66 行 `play_sfx("attack")` 与 134-136 行含旧键名 "hit" 的注释死代码，`await 0.6` 保留；验证：全局 grep `play_sfx` 仅剩帧回调与 UI 处调用

## 3. 命中帧标定（眉听微调）

- [x] 3.1 在 hero 帧处理函数临时加 `print(anim, " ", frame)`，对 skill_1/skill_2 逐个对镜挥砍/听声，确认命中帧号（`skill_3` 未绑无需标定），删 print 并修正常量表；验证：两技能音效与挥中同帧、无提前无滞后感

## 4. 行为验证（对应 specs 场景）

- [x] 4.1 单次攻击：结算开始瞬间无声、命中帧起声；验证：观察 skill_1（帧2≈0.4s）触发点
- [x] 4.2 一波多杀：≥3 只同死只有一声干脆爆浆（去重生效）；验证：skill_1 全灭小怪听感
- [x] 4.3 错开死亡：间隔 >0.05s 的死亡各出其声且音高有差异；验证：分两波击杀听感
- [x] 4.4 待机/滚动/骰子动画全程无音效触发；验证：空转与移动期间静音
- [x] 4.5 `godot --headless` 脚本解析（或编辑器载入主场景）无报错；验证：控制台无 warning/error
