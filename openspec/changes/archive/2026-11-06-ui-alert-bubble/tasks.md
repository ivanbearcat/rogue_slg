## 1. 提示气泡组件

- [x] 1.1 新建 `scripts/ui/alert_bubble.gd`（extends Control）：`@onready alert_label = %alert_label`；`show_alert(text: String = "", at_mouse: bool = false)`；`_ready()` 中 `EventBus.subscribe("ui_alert", show_alert)`；整理 payload 尾参可省（长度1时 at_mouse=false）
- [x] 1.2 `show_alert` 内实现 D3 动画：kill 旧 tween → `scale = Vector2.ZERO` → 换文案/重定位 → BACK/EASE_OUT 0.16s 弹到 1 → 停顿 0.4s → QUAD/EASE_IN 0.12s 缩回 0；三段时长做成头部常量
- [x] 1.3 触发源定位（design D4）：`at_mouse=true` 时 `_place_at_mouse()` 以 `get_global_mouse_position()` 底边中心贴鼠标点上方（MOUSE_GAP≈2px）直写 `global_position`，弹出后不更新；`at_mouse=false`（快捷键路径）不碰位置，保持 main.tscn 中 alert_ui 已设置位置
- [x] 1.4 `scenes/main.tscn` 给 alert_ui 挂脚本；alert_ui 与内部 TextureRect 补 `mouse_filter = 2 (IGNORE)`；确认 `pivot_offset_ratio` 保留不动
- [x] 1.5 层级方案（用户选定）：`alert_ui` 本身改建为 `CanvasLayer`（layer=101，压 SkillTooltipPopup layer=100）；动画脚本挂其下新建 `alert_box`（Control，54×24/pivot/mouse_filter/弹出动画属性迁入），TextureRect/alert_label 归 `alert_box` 子树；`_ready` 待机 `scale=0` 防启动常驻

## 2. 无能量触发点

- [x] 2.1 `scripts/ui/skill_1_ui.gd`：`_ready` 给三个能量按钮连 `gui_input`（记录 InputEventMouseButton 左键按下 → `set_meta("mouse_press_pending", true)`）；`_skill_power_up` 零能量按入时读取并清除标记：鼠标触发发射 `["需要能量", true]`，快捷键（无标记）发射 `["需要能量"]`；随后既有 `_sync_power_ui()` 幂等弹回逻辑不变；取消赋能（press_wanted=false）不发射
- [x] 2.2 `scripts/ui/skill_3_ui.gd` `_input` mask4 分支重写：保留"不进入 skill_3 状态"的 return，但先按 `mask_4.visible and ((鼠标悬停左键按下) or event.is_action_pressed("3"))` 判定有效输入再发射——悬停左键按下走 `["需要能量", true]`，按"3"走 `["需要能量"]`——括号显式化，鼠标移动不触发
- [x] 2.3 核对 Alt+1/2/3 快捷键路径与图标路径不重复发射（Alt+3 仅走能量按钮路径；"3" 动作键仅走图标路径）

## 3. 金币不足守卫（不发射提示，用户决定）

- [x] 3.1 移除（用户回滚）`game_manager._on_buff_shop_button_1/2/3_pressed` 与 `_on_shop_coin_skill_button_pressed` 的"金币不足"发射：金币防御检查保持原有 return（静默），按钮 disabled 联动已是反馈
- [x] 3.2 `game_manager._on_buff_refresh_button_pressed` 付费分支加静默守卫：`Current.total_coins < buff_refresh_cost` 时不扣费、不换品、不抬升费用，直接 return（不发射任何 ui_alert）；免费分支（`zero_coin_refresh_times > 0`）不经过判断

## 4. 场景清理

- [x] 4.1 删除 `scenes/soldier_skills.tscn` 中 mask4 下 `visible=false` 的"需要能量"Label 节点
- [x] 4.2 grep 确认测试与脚本无引用该 Label（skill_hover_diag/save_flow_test 引用的是 mask_4 本体）

## 5. 验证

- [x] 5.1 新增提示触发测试（参照 `test/scripts/scene/skill_hover_diag.gd` 模式）：零能量按入所有能量按钮 → 发射且 `power_skill == 0`、能量不变、按钮弹回；触发源分路（直调=键盘路径不带 at_mouse / gui_input 记录=鼠标路径带 at_mouse=true、标记无残留）；已赋能按钮点击取消 → 不发射；mask4 可见时按"3" → 发射（默认位置）/悬停左键点击 → 发射（at_mouse=true）且不进 skill_3 状态；仅鼠标移动 → 不发射；商店 handler 金币置低于价格直调 → **不发射**且金额/商品不变、buff_refresh 不扣费不抬费；免费刷新不发射
- [x] 5.3 回归 `skill_hover_diag`（--mode=empower 与 --skill=1/2/3）与 `save_flow_test`（phase1: 63/63、phase2: 57/57）场景测试通过（悬停探针卡死与 save_flow 3.3 图标口径为预存缺陷，已另行修复）
- [x] 5.2 手动实机检查：弹出回弹/停顿/收回节奏；连按重播不互锁；**鼠标点击触发弹在鼠标位置上方、快捷键触发停在 alert_ui 默认位置**两种定位；**气泡盖在 SkillTooltipPopup 之上**（layer 101 > 100）；气泡不遮挡下方点击；无平息态残留；金币不足购买/刷新全程无言气泡（按钮 disabled 即反馈）
