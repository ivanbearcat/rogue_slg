# Design: 升级卡牌点击选择与悬浮放大

## Context

`main.tscn` 中 `level_up_ui`（CanvasLayer，`process_mode = 2`）在选卡期间 `get_tree().paused = true`。当前 `card1/2/3` 为 `TextureRect`（含 name/description 子节点），选择通过下方 `HBoxContainer2` 的 3 个 `Button` 触发 `game_manager.gd` 中三个近似的 `_on_card_N_button_pressed()`。弹性手感参数已与用户确认（过冲回弹）。

## Goals / Non-Goals

**Goals:**
- 点击卡牌本体即可选卡，三个 handler 合一。
- 悬浮弹性放大（Tween 过冲回弹），暂停下可用。
- 移除按钮行并回收其布局空间。

**Non-Goals:**
- 不改 `level_up_three_card_array` 数据流、卡牌 JSON、`_apply_card_effect`。
- 不动"隐藏/显示"按钮及 `public_lock_array` 并发协议。
- 不使用 FX 引擎（`fx-*` specs）做该特效——单纯 Tween 足够且更轻。

## Decisions

### D1: cardN 类型纹理 → `TextureButton`
将 `card1/2/3` 从 `TextureRect` 改为 `TextureButton`，原 `texture` 移到 `texture_normal`，`ignore_texture_size` + `stretch_mode = 5(KEEP_ASPECT_CENTERED)` 保持现有布局尺寸。子节点布局不变。
- 为什么不是保留 TextureRect + 自行解析 `gui_input` 左键点击：TextureButton 原生 `pressed` 信号，无需手写点击判定；且自带的 focus/pressed 状态语义正确。
- 必须同步把 `cardN_description`（RichTextLabel，默认拦截鼠标）设为 `mouse_filter = IGNORE`，`cardN_name`（Label 默认已 IGNORE）与 `cardN_texture` 建议显式 IGNORE，防止子节点吞点击。

### D2: 弹性 Tween 参数
- 悬浮：`card.pivot_offset = card.size / 2`（居中缩放），Tween `scale` → `Vector2(1.1, 1.1)`，时长约 0.18s，`TRANS_BACK` + `EASE_OUT`（过冲后回收 = 弹性手感）。
- 移出：Tween `scale` → `Vector2.ONE`，约 0.15s，`TRANS_BACK` + `EASE_IN`。
- Tween 绑定卡牌节点（`card.create_tween()`）：Tween 默认 pause 行为为 `TWEEN_PAUSE_BOUND`，跟随节点；卡牌在 `level_up_ui` 子树（process_mode=2 含选择期运行）内，暂停时动画继续。game_manager 自身创建的默认 Tween 会随暂停冻结——不采用。
- 每次进入/离开先 `kill` 旧 Tween（存成员或用 card 元数据），避免连续进出时动画叠加冲突。
- 悬浮时提升绘制层级盖住邻卡：`card.z_index = 1`，移出恢复 0。**不采用 `move_to_front()`**——三卡是 HBoxContainer 子节点，子节点顺序即布局顺序，move_to_front 会重排布局导致卡位互换、连锁 hover 风暴（实测 BUG：悬浮卡 1/2 时卡面/效果"变化"、放大动画被打断；卡 3 恰好排最后不受影响）。HBox separation=0，悬浮卡放大后轻微遮挡邻卡是预期弹卡效果。

### D3: 信号连接与 handler 合并
- `pressed` 通过 bind(index) 连接到 `_on_card_card_clicked(index)`；`mouse_entered/mouse_exited` 同样 bind(index) 连接统一处理函数，连接写在 `game_manager` `_ready`（三卡循环绑定）或场景 connection bind——采用 `_ready` 循环，改动集中且不易因场景编辑丢失绑定。可以去掉 CardN Node 的 unique_name 引用之外新增引用 `%card1..3`（节点已有 unique_name_in_owner，直接用）。
- `_apply_level_up_card(index)`：应用 effects → `get_tree().paused = false` → `level_up_ui.hide()` → `erase("level_up_ui")`。删除旧的三个 `_on_card_N_button_pressed` 与场景 connection。

### D4: 布局回收
删除 `HBoxContainer2` 后，卡的显示高度增加约一行按钮高度：`MarginContainer` 的 `margin_bottom` 由 190 调大（约 120 视觉验证）并把消失的空间留给卡牌行（HBoxContainer `size_flags_vertical = 3` 已随容器拉伸）。数值在运行查看后微调。

## Risks / Trade-offs

- [AccessibilityTextureRect→TextureButton 后 stretch 行为差异导致卡面变形/错位] → 保留 `expand_mode=2/ignore_texture_size + stretch_mode=5` 等价设置，运行截图核对。
- [暂停冻结] → Tween 绑定卡牌节点；若仍冻结则回退方案为 Tween 上显式 `set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)`。
- [连续悬浮/移出 Tween 冲突跳变] → 进入/离开各自 kill 旧 Tween 后新建。
- [DataView卡陈述三卡区高度变化后卡牌与底部"隐藏"按钮重叠] → 调整 margin_bottom 后运行核对；`hide_level_up_ui_button` 独立于 MarginContainer，不受容器收缩影响。

## Migration Plan

1. 场景改动（main.tscn）与脚本改动（game_manager.gd）同一提交。
2. 无数据迁移；回滚=还原两文件。
3. 验证：运行游戏触发升级选卡 → 点击卡牌确认效果应用/暂停解除；悬浮/移出确认弹性动画与绘制层级；确认按钮行消失、隐藏按钮正常。

## Open Questions

无——弹性手感采用 TRANS_BACK，具体过冲强度（1.1 基准）按现场观感微调即可。
