## Why

攻击后凑不成骰型掉落 2 个以上骰子时，掉落骰子选择界面（`drop_selection_ui`）当前是一个 400x160 的小面板，选项是无悬浮反馈的普通 Button，也没有隐藏/查看按钮——与升级后卡牌选择界面（`level_up_ui`）成熟的全屏布局、悬浮弹性放大、eye 隐藏按钮、标题字体风格严重不一致，交互体验割裂。需要将掉落骰子选择界面完全对齐卡牌选择场景的交互与视觉标准。

## What Changes

- 重做 `drop_selection_ui.tscn` 场景布局：从 400x160 小 Panel 改为对齐 `level_up_ui` 的全屏黑色面板布局（CanvasLayer/Control + 全屏深色背景 + 居中标题 + 居中选项行）。
- 标题"选择一个骰子保留"改用与"选择一张卡牌"相同的字体与样式（`30_fv21b` 字体、36 号、黑色描边 12）。
- 骰子选项从普通 Button（48x48、无反馈）改为大尺寸裸骰子图标展示（方案 A，不套卡面），尺寸与卡牌场景选项视觉层级相当（约 96x96）。
- 骰子选项加入与升级卡牌一致的鼠标悬浮交互：悬浮时围绕中心弹性放大至约 1.1 倍（TRANS_BACK 过冲回弹）、z_index 置顶绘制，移出时弹性恢复 1.0。
- 加入底部 eye 显示/关闭按钮（`eye2.png` = 显示 / `eye.png` = 隐藏），点击切换隐藏/显示除按钮自身外的界面内容，行为对齐 `level_up_ui` 的 `_on_hide_level_up_ui_button_pressed`。
- **BREAKING**：掉落骰子选择期间游戏 SHALL 暂停（`get_tree().paused = true`），选择完成后取消暂停——对齐升级选卡界面的暂停行为（此前不暂停，仅用 `public_lock_array` 轮询等待）。
- 保留骰子文字 tooltip（颜色名 + 点数，带颜色高亮）。
- 选择结果传递机制不变（`Current` meta `drop_selection_result` + `public_lock_array` 锁），调用方 `skill_system.gd` / `game_manager.gd` 接口零改动。
- 同步更新集成测试（对齐 `level_up_card_select_test.gd` 的验证模式：悬浮缩放、点击选择、eye 切换、暂停行为）。

## Capabilities

### New Capabilities

（无）

### Modified Capabilities

- `drop-selection-ui`: 重做界面视觉与交互——全屏布局、标题字体对齐卡牌场景、骰子选项悬浮弹性放大、eye 显示/关闭按钮、选择期间暂停游戏；保留"多骰子才弹窗、单骰子直接放入"的既有行为与 tooltip。

## Impact

- **场景**：`scenes/drop_selection_ui.tscn`（布局重做）
- **脚本**：`scripts/ui/drop_selection_ui.gd`（悬浮缩放、eye 按钮、暂停控制；`setup()` / `_on_dice_selected` 对外接口不变）
- **调用方（零改动）**：`scripts/skill_system.gd`（`_show_drop_selection`）、`scripts/game_manager.gd`（跳过回合流程）——轮询等待逻辑与暂停机制兼容：调用方等待 `public_lock_array` 锁释放，暂停只冻结树，不影响轮询协程（`Tools.time_sleep` 所在协程需确认挂起期间不受 paused 影响；升级界面流程同样使用暂停 + 轮询等待，模式已验证可行）。
- **测试**：`test/scripts/scene/` 下新增或更新掉落选择 UI 集成测试（参照 `level_up_card_select_test.gd`）。
- **资源依赖**：`res://images/ui_icon/eye2.png`、`res://images/ui_icon/eye.png`、`res://images/ui_icon/dice_<color>_<point>.tres`（均为现有资源，无新增）。
