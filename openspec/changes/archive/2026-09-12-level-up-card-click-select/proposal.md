# Proposal: 升级卡牌点击选择与悬浮放大

## Why

升级选卡界面目前用卡牌下方的 3 个"选择"按钮确认选择，与"点击卡牌本身"/card game 的常见交互惯例不符，且按钮与卡牌分离增加了一次视觉定位。改造为直接点击卡牌选择，并为悬浮增加放大特效，提升交互直觉与手感。

## What Changes

- `main.tscn` 中 `level_up_ui` 的 `card1/2/3` 从 `TextureRect` 改为可点击的卡片控件（`TextureButton`），点击卡牌本身即选用该卡（应用 `level_up_three_card_array` 对应效果 → 取消暂停 → 隐藏 UI → 解锁 `public_lock_array`）。
- 卡牌子节点（`cardN_texture` / `cardN_name` / `cardN_description`）设置 `mouse_filter = IGNORE`，保证点击穿透到卡牌本体。
- 悬浮卡牌时卡牌放大（scale ≈ 1.1）并带**弹性手感**（Tween 过冲回弹），移出后弹回原尺寸；悬浮卡 `move_to_front()` 保证放大后绘制在邻卡之上。
- 删除 `HBoxContainer2` 及 `card1_button/card2_button/card3_button` 及其信号连接。
- `game_manager.gd` 中三个几乎相同的 `_on_card_N_button_pressed()` 合并为统一的 `_apply_level_up_card(index: int)`；新增悬浮/移出缩放处理。
- 按钮行删除后适当调整卡牌区布局（`MarginContainer` margin_bottom 不再为按钮行预留空间）。

## Capabilities

### New Capabilities
- `level-up-card-select-ui`: 升级选卡 UI 的交互行为——点击卡牌本身完成选择、悬浮弹性放大特效、按钮行移除后的界面行为。

### Modified Capabilities
（无——`level-up-cards` 规格仅约束卡牌池内容/效果，不涉及选卡 UI；本改动为纯 UI 交互变更。）

## Impact

- 受影响文件：`scenes/main.tscn`（`level_up_ui` 子树）、`scripts/game_manager.gd`（选择与悬浮处理逻辑）。
- 不影响 `level_up_three_card_array` 数据流、`_apply_card_effect`、卡牌 JSON 配置与现有测试（测试未引用卡牌按钮）。
- 需注意选卡期间 `get_tree().paused = true`：缩放 Tween 须绑定在 `level_up_ui` 子树内可运行节点上（process_mode=2 子树）以免被暂停冻结。
