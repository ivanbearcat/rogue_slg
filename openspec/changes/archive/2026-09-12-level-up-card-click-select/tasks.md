## 1. 场景改动（main.tscn）

- [x] 1.1 将 `level_up_ui` 下 `card1/card2/card3` 由 `TextureRect` 改为 `TextureButton`：原 `texture` 移到 `texture_normal`，设置 `ignore_texture_size` 与 `stretch_mode = 5`，保持布局尺寸；运行后确认卡面显示无变形
- [x] 1.2 将 `cardN_texture`、`cardN_name`、`cardN_description` 的 `mouse_filter` 设为 `IGNORE`，验证点击文字区域可穿透到卡牌本体
- [x] 1.3 删除 `HBoxContainer2` 及 `card1_button/card2_button/card3_button` 节点与其 `pressed` 信号连接；运行验证按钮行消失
- [x] 1.4 调整 `MarginContainer` 的 `margin_bottom`（190 → 约 120）回收按钮行空间，运行验证卡牌区无与"隐藏/显示"按钮重叠

## 2. 脚本改动（game_manager.gd）

- [x] 2.1 新增 `_apply_level_up_card(index: int)`：应用 `level_up_three_card_array[index]["card_effects"]` → 取消暂停 → `level_up_ui.hide()` → `Current.public_lock_array.erase("level_up_ui")`；删除旧的 `_on_card_1/2/3_button_pressed`
- [x] 2.2 在 `_ready` 循环对 `%card1..%card3` 连接 `pressed`（bind index）、`mouse_entered` / `mouse_exited`（bind node）信号，验证信号连接生效（无报错）
- [x] 2.3 实现悬浮弹性缩放：进入时设置 `pivot_offset = size / 2`、`move_to_front()`，Tween `scale → Vector2(1.1, 1.1)`，`TRANS_BACK` + `EASE_OUT` 约 0.18s；离开时 Tween 回 `Vector2.ONE`，`TRANS_BACK` + `EASE_IN` 约 0.15s；每次先 kill 旧 Tween。Tween 绑定卡牌节点（`card.create_tween()`）以在 `get_tree().paused` 下运行
- [x] 2.4 运行验证：暂停期间悬浮/移出动画正常播放且无跳变冲突

## 3. 集成验证

- [x] 3.1 运行游戏触发升级选卡：点击第一张卡确认效果应用、暂停解除、界面隐藏、锁移除（观察控制台与游戏状态）
- [x] 3.2 点击第二、三张卡同样验证选择链路；再次验证三张卡悬浮均放大并绘制在邻卡之上、移出弹回
- [x] 3.3 验证"隐藏/显示"按钮原有行为不受影响；运行现有场景测试套件确认无回归
