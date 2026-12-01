## Purpose

提供游戏中通用的"条件不满足"反馈气泡（基于 main.tscn 已有 alert_ui 节点）：任何触达不了的输入都能通过 EventBus `ui_alert` 事件触发一次性弹出提示（如"需要能量"），以"弹出-停顿-收回"动画给出可感知、可复用的静默失败反馈，替代各处无声 return。金币不足不做气泡提示（按钮 disabled 联动已是反馈，见 proposal Non-goals）。

## ADDED Requirements

### Requirement: 提示气泡弹出动画

`alert_bubble.show_alert(text)` SHALL 将气泡从 scale 0 弹出到 scale 1，弹出段 SHALL 使用 TRANS_BACK/EASE_OUT 缓动（在到达最大值前产生过冲回弹后停稳），随后 SHALL 保持约 0.4s 停顿，最后 SHALL 以减速缩回 scale 0。动画期间气泡内容按传入文案即时更新。

#### Scenario: 触发一次弹出

- **WHEN** `show_alert("需要能量")` 被调用
- **THEN** 气泡文字 SHALL 变为"需要能量"，气泡从 scale 0 以过冲回弹方式弹出到 1，停留约 0.4s 后缩回 0

#### Scenario: 缩回后完全隐形

- **WHEN** 收回动画播放完毕
- **THEN** 气泡 scale SHALL 回到 0 且不残留可见内容

### Requirement: 复播语义为杀掉重播

气泡动画正在进行时再次收到 `show_alert` SHALL 立即终止当前动画并将气泡重置为 scale 0，随后从头播放新文案的完整弹出-停顿-收回动画（对齐项目 `_play_score_bounce`/`_stop_score_shake` 的 kill-and-recreate 惯例）。

#### Scenario: 动画中途再次触发

- **WHEN** 气泡正处于弹出或停顿段时再次调用 `show_alert("金币不足")`
- **THEN** 当前动画 SHALL 被终止，气泡立即重置并以"金币不足"文案从头重播

#### Scenario: 连点不叠加

- **WHEN** 玩家在气泡可见期间连续多次触发同一提示
- **THEN** 屏幕上 SHALL 至多有一个气泡实例，不产生叠加或互锁

### Requirement: ui_alert 事件契约

任意系统 SHALL 通过 `EventBus.event_emit("ui_alert", [text, at_mouse?])` 触发提示气泡；气泡脚本 SHALL 订阅该事件。text 为显示文案；at_mouse 为可选的触发源定位标记（bool，缺省 false，payload 尾参可省）。发射方 SHALL 不需要持有或查找气泡节点本身。

#### Scenario: 从技能 UI 发射提示

- **WHEN** `skill_1_ui` 或 `skill_3_ui` 发射 `ui_alert`
- **THEN** 气泡 SHALL 显示对应文案，发射方代码中不出现对 alert_ui 的直接引用

#### Scenario: 未知文案正常显示

- **WHEN** 发射携带任意非空中文文案的 `ui_alert`
- **THEN** 气泡 SHALL 按该文案显示，不要求预注册文案表

### Requirement: 触发源定位策略

`show_alert(text, at_mouse)` 在 at_mouse 为 false（或省略）时 SHALL 保持气泡固定位置（main.tscn 中 alert_ui 已设置的位置，即键盘/快捷键触发路径）；at_mouse 为 true 时 SHALL 读取触发瞬间的鼠标全局坐标，将气泡定位于鼠标位置上方（底边中心对齐鼠标点、保持小间距），弹出期间位置 SHALL 固定不跟随鼠标移动。

#### Scenario: 快捷键触发保持默认位置

- **WHEN** `show_alert("需要能量")` 由 Alt+1/2/3 快捷键路径或"3"动作键路径触发（不带 at_mouse）
- **THEN** 气泡 SHALL 在 alert_ui 原配置位置弹出

#### Scenario: 鼠标点击触发定位于鼠标位置上方

- **WHEN** 鼠标点击能量按钮（或悬停左键点击技能3图标）触发 `show_alert("需要能量", true)`
- **THEN** 气泡 SHALL 出现在该鼠标位置上方居中底边贴齐，动画期间位置不随鼠标移动

#### Scenario: 复播时位置随新触发源切换

- **WHEN** 上一次提示位于鼠标位置，本次由快捷键触发（不带 at_mouse）
- **THEN** 气泡 SHALL 弹回 alert_ui 默认位置重新播放

### Requirement: 气泡不阻挡输入

alert_ui 及其子节点 SHALL 设置 `mouse_filter = IGNORE`，动画播放期间不吸收任何鼠标事件；其 z_index 保持既有值使气泡显示在技能条之上。

#### Scenario: 气泡弹出期间点击不丢失

- **WHEN** 气泡覆盖在某可点击区域上方时玩家按下鼠标
- **THEN** 点击 SHALL 穿透气泡命中下方控件，气泡自身不消费该事件

### Requirement: 能量按钮零能量时的按入提示

能量按钮 skill_1/2/3_button 的按入处理（点击与 Alt+1/2/3 快捷键共用的 `_skill_power_up`）在本次为"按入意图"（`button_pressed == true`）且 `Current.power <= 0` 时，SHALL 发射 `ui_alert`，文案"需要能量"。触发源 SHALL 区分：鼠标点击（经按钮 gui_input 记录的鼠标左键按下标记）SHALL 携带 `at_mouse=true`；Alt+1/2/3 快捷键 SHALL 不携带（省略尾参）。取消赋能（按入意图为 false）时 SHALL 不弹出任何提示。既有幂等逻辑（按下后由 `_sync_power_ui` 按真相弹回）保持不变，且鼠标按下标记 SHALL 在 handler 内读取后清除、无残留。

#### Scenario: 零能量鼠标点击能量按钮

- **WHEN** `Current.power == 0` 且玩家鼠标点击任一赋能按钮产生按入意图
- **THEN** 事件 `ui_alert` SHALL 携带"需要能量"与 `at_mouse=true` 被发射，能量仍为 0、无技能被赋能，气泡弹出在该鼠标位置上方

#### Scenario: 零能量 Alt 快捷键赋能

- **WHEN** `Current.power == 0` 且玩家按 Alt+1/2/3 产生按入意图
- **THEN** 事件 `ui_alert` SHALL 携带"需要能量"且不携带 at_mouse（气泡弹出在默认位置），能量仍为 0、无技能被赋能

#### Scenario: 点击已赋能按钮取消赋能不提示

- **WHEN** `Current.power_skill != 0` 且玩家点击已按下的能量按钮以取消赋能
- **THEN** SHALL 正常取消赋能且不弹出提示

### Requirement: 技能3未赋能时的使用尝试提示

技能3图标区在 `mask_4.visible == true`（未赋能遮罩可见）时收到会触发使用的输入——悬停左键按下 或 按下"3"动作键——SHALL 发射 `ui_alert`，文案"需要能量"。触发源 SHALL 区分：悬停左键按下环节 SHALL 携带 `at_mouse=true`；`"3"` 动作键环节 SHALL 不携带（省略尾参）。其他输入（鼠标移动、hover 事件等）SHALL 不触发提示，且该分支既有的"不进入 skill_3 状态"行为保持不变。提示判定 SHALL 显式括号化输入条件，不复用既有未加括号的表达式。

#### Scenario: 未赋能时点击技能3图标

- **WHEN** `mask_4.visible == true` 且鼠标悬停在技能3图标上按下左键
- **THEN** 事件 `ui_alert` SHALL 携带"需要能量"与 `at_mouse=true` 被发射，不切换到 skill_3 状态

#### Scenario: 未赋能时按"3"键

- **WHEN** `mask_4.visible == true` 且玩家按下"3"动作键
- **THEN** SHALL 同样弹出"需要能量"提示（不带 at_mouse，气泡在默认位置）且不进入 skill_3 状态

#### Scenario: 划过不提示

- **WHEN** `mask_4.visible == true` 且玩家仅移动或悬停鼠标（无左键按下、未按"3"）
- **THEN** SHALL 不发射 ui_alert，不出现提示气泡

#### Scenario: 快捷键赋能路径提示与图标路径互斥

- **WHEN** `Current.power == 0` 且玩家按下 Alt+3
- **THEN** 该输入走能量按钮路径弹出"需要能量"，skill_3 图标路径 SHALL 不重复弹出（同一次输入仅一个气泡实例）
