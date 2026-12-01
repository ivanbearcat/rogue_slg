## Why

当前所有"条件不满足"的玩家操作都会**静默失败**：零能量时点能量按钮只看到按钮弹回、未赋能时点技能3被 `_input` 无声拦截（`skill_3_ui.gd:22` 处留有"提示要能量才能使用"的旧 TODO 注释）。alert_ui 气泡节点已在 `main.tscn` 搭好视觉外壳（粉色"!"气泡 + "需要能量"文字）但尚无脚本驱动。需要把这套壳变成通用提示机制，并接入无能量静默失败点。

## What Changes

- 新增通用提示气泡 `scripts/ui/alert_bubble.gd`（挂在已有 `alert_ui` 节点上）：`show_alert(text, at_mouse)` 驱动弹出动画——scale 从 0 弹出（TRANS_BACK/EASE_OUT，自带最大前过冲回弹）→ 停顿 → 缩回 0；复播采用 kill-tween-重头播语义（对齐项目 `_play_score_bounce`/`_stop_score_shake` 惯例）
- 新增 EventBus `ui_alert` 事件通道（payload: 文案 + 可选鼠标定位标记），触发方无需知道气泡存在
- 接入触发点（无能量）：
  - 能量按钮 skill_1/2/3_button（含 Alt+1/2/3 快捷键，共用 `_skill_power_up`）：`press_wanted` 且 `Current.power <= 0` → 弹"需要能量"；触发源经按钮 `gui_input` 的鼠标按下标记区分——**鼠标点击**带 `at_mouse=true`，**Alt+1/2/3** 不带
  - 技能3 图标左键点击或按"3"（`skill_3_ui._input`）：`mask_4.visible` 时弹"需要能量"；**悬停左键点击**带 `at_mouse=true`，**按"3"** 不带；仅限会触发使用的事件，鼠标划过不弹
- 位置策略（触发源定位）：`at_mouse=true` 时气泡弹出在**触发瞬间的鼠标位置上方**；不带 `at_mouse`（键盘/快捷键路径）时气泡保持 `alert_ui` 在主场景中已设置的位置不移动
- 金币不足守卫（无提示）：`_on_buff_refresh_button_pressed` 付费分支新增金币守卫——`Current.total_coins < buff_refresh_cost` 时不扣费、不换品、不抬升费用，静默 return（setter 联动已挡住常规路径，守卫兜"换关后新货更贵而金额未再变化"等 setter/商店数据时序差）
- 场景清理：`alert_ui` 与内部 TextureRect 置 `mouse_filter = IGNORE`（演出层不挡输入）；删除 `soldier_skills.tscn` mask4 下残留的隐藏"需要能量"Label（提示职责移交气泡）

### Non-goals

- **金币不足不做气泡提示**（用户决定）：没金币时商店按钮已被 `total_coins` setter 联动 `disabled`（有专门 `texture_disabled` 外观），禁用本身就是反馈；防御路径只保留刷新付费分支的静默守卫防扣负，不发射任何 ui_alert
- **血瓶按钮不加提示**：没血瓶/满血时按钮本就被 `disabled`，Godot 4 中 disabled 按钮的鼠标与快捷键输入均不触发 `pressed`，handler 的不足分支不可达，加提示是死代码
- **撤回移动按钮不加提示**（按用户决定不做；该按钮在其他条件下同样走 disabled）
- 不改 mask4 与 `power_skill` 的既有恒等式与仿真逻辑
- 不做文案管理/翻译表（气泡文案各语言下显示中文原文）、不换 Toast 队列系统

## Capabilities

### New Capabilities

- `ui-alert-bubble`: 通用 UI 提示气泡——弹出/收回/复播动画规则、`ui_alert` 事件契约（text + 可选 at_mouse）、触发源定位策略（鼠标位置上方 / alert_ui 默认位置），以及能量按钮与技能3的"需要能量"触发规则

### Modified Capabilities

- `shop-refresh-button`: 新增付费刷新金币不足静默守卫（时序差兜底防扣负）的要求，明确该分支不发射提示

## Impact

- **新文件**：`scripts/ui/alert_bubble.gd`
- **修改**：`scripts/ui/skill_1_ui.gd`（_skill_power_up 不足分支发事件 + gui_input 触发源记录）、`scripts/ui/skill_3_ui.gd`（mask4 分支改为判定有效输入后分路发事件）、`scripts/game_manager.gd`（buff 刷新付费分支静默金币守卫）、`scenes/main.tscn`（alert_ui 挂脚本、mouse_filter=IGNORE）、`scenes/soldier_skills.tscn`（删 mask4 残留 Label）
- **既有行为不变**：mask4 恒等式、`total_coins` setter 的按钮联动禁用（金币不足的主反馈路径）、tooltip 体系均不动
- **测试**：现有技能 UI 测试（skill_hover_diag、save_flow_test）不受影响；新增气泡触发断言（含触发源分路与金币路径不发射断言）
