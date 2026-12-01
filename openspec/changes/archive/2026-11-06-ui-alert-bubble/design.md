## Context

- `main.tscn` 中 alert_ui 节点已就位：54x24 粉色"!"气泡（`sea_process_bar.png` 区域 10,80,42,16）+ 预填"需要能量"的 `alert_label`（font 24 + scale 0.3，项目"大字缩小"像素风惯例）；`pivot_offset_ratio = (0.5, 0.5)` 为 Godot 4.6+ 合法属性（最终 pivot = size × ratio + offset），缩放从气泡中心生长，无需重设枢轴
- 触发方分散在动态加载的 `soldier_skills.tscn`（skill_1_ui/skill_3_ui，随 `_set_hero_properties` 挂进 `hero_skill`）与 `game_manager` 根节点；项目解耦惯例为 EventBus（`subscribe`/`event_emit`）
- Godot 4.5 `BaseButton::shortcut_input` 源码首条件为 `!is_disabled()`：disabled 按钮的鼠标与快捷键输入均不触发 `pressed`——商店四按钮（buff 刷新/购买×3/金币技能购买）的"不可用"状态由 `total_coins` setter 联动维护，常规路径下 handler 的不足分支不可达，因此**金币不足不做气泡提示**（用户决定）：禁用态外观（`texture_disabled`）已是反馈，提示只会覆盖极罕见的数据时序差窗口且收益为零
- 技能3是唯一"必须赋能才能用"的技能：`mask4.visible ⇔ power_skill != 3`（`skill_1_ui._sync_power_ui` 维护的恒等式），技能1/2 无能量可用普通形态

## Goals / Non-Goals

**Goals:**

- 一处通用气泡 + 一个事件通道，静默失败点一行接入
- 动画手感对齐用户预期：0→1 最大前回弹→停顿→缩回 0，连按重播不互锁
- 提示跟手：鼠标点击触发弹在鼠标位置上方；快捷键触发保持 alert_ui 默认位置

**Non-Goals:**

- 不改 mask4/`power_skill` 恒等式与赋能结算流程
- 不做金币不足提示（按钮 disabled 已是反馈；刷新付费分支保留静默守卫）
- 不做血瓶（按钮 disabled，路径不可达）与撤回按钮提示
- 不做文案管理/翻译表、不换 Toast 队列系统

## Decisions

### D1 单实例气泡直挂 main.tscn 根，不抽独立场景

提示气泡是全局唯一演出件，直接给现有 `alert_ui` 挂 `scripts/ui/alert_bubble.gd`（ extends Control）。不学 `soldier_skills.tscn` 那样按英雄动态实例化，也不进 EffectManager。理由：单实例语义天然符合"至多一个提示"；省去实例化/回收管理。备选"每次 new 一个气泡实例做堆叠提示"被否——叠加提示会造成视觉噪音，本 change 的静默失败提示并无叠加需求。

### D2 事件契约：`EventBus.event_emit("ui_alert", [text, at_mouse?])`

订阅端：`alert_bubble._ready()` 里 `EventBus.subscribe("ui_alert", show_alert)`。签名 `show_alert(text: String = "", at_mouse: bool = false)`，payload 尾参可省（数组长度 1 时 at_mouse 取 false）。发射方只发事件、不查气泡节点——与 `skill_power_reset` 等既有事件同风格。文案不预注册：`alert_label.text = text` 即为显示路径。备选"payload 第 2 参传锚点 Control"随"锚点定位"一并废弃（金币提示移除后无锚点发射点；触发源定位用 bool 即够，不用自造 Control 宿主）。

### D3 动画：kill-and-restart + BACK/OUT 过冲

```
scale
1.15 |            /\   ← TRANS_BACK/EASE_OUT 过冲回弹后停稳
1.00 |           /  \.______
     |         /      |停顿  \
0.00 | __0___/        |       \.___ 0
     +---0.16s----+--0.4s--+--0.12s---→ t
```

```gdscript
var _tween: Tween
func show_alert(text: String = "", at_mouse: bool = false) -> void:
    if _tween: _tween.kill()
    scale = Vector2.ZERO
    alert_label.text = text
    if at_mouse: _place_at_mouse()   ## 见 D4
    _tween = create_tween()
    _tween.tween_property(self, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    _tween.tween_interval(0.4)
    _tween.tween_property(self, "scale", Vector2.ZERO, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
```

参数为脚本头常量（POP_TIME/WAIT_TIME/SHRINK_TIME），BACK 默认过冲幅度即可（约峰值 1.05~1.1）；观感不足再调，不预设自定义 overshoot。不使用 `set_loops()`、不挂 `finished` 回调。

### D4 触发源定位：鼠标位置 / 默认位置，经 gui_input 区分

**定位方式**：`at_mouse=true` 时读取 `get_global_mouse_position()`（气泡端 CanvasItem 全局坐标准确），气泡**底边中心**贴到鼠标点上方（`global_position = mouse_pos - Vector2(size.x*0.5, size.y + MOUSE_GAP)`，MOUSE_GAP≈2px），单次直写后弹出期间不跟随；`at_mouse=false`（省略）时不碰位置，气泡停在 main.tscn 中 alert_ui 已设置的位置（键盘/快捷键路径视为"中间提示点位"）。

**触发源区分**：
- `skill_3_ui._input` 持有原始 event：悬停左键按下 → `["需要能量", true]`；按"3" → `["需要能量"]`
- 能量按钮的 `pressed` 信号不携带鼠标/快捷键来源，且鼠标点击与 Alt 快捷键都会最终走 `pressed`。方案：`skill_1_ui._ready` 给三个能量按钮连 `gui_input`，收到 `InputEventMouseButton` 左键按下时对该按钮 `set_meta("mouse_press_pending", true)`；GUI 事件流中 `gui_input` 先于按钮 pressed 信号到达，`_skill_power_up` 里读取标记（读后即 remove）判断为鼠标触发，无标记则为快捷键（或测试直调）。连接 gui_input 对引擎事件流是只读观察，不拦截不消费，不影响按钮既有行为；TypeScript 式的"complete 入口重写"（把点击改走 _input 分派）工程量大且要手动复刻 toggle/ButtonGroup 语义，被否。

### D5 各触发点接线

| 触发点 | 位置 | 条件（括号化） | payload |
|---|---|---|---|
| 能量按钮（鼠标） | `skill_1_ui._skill_power_up` | `press_wanted and Current.power <= 0` 且 gui_input 鼠标标记 | `["需要能量", true]` |
| 能量按钮（快捷键） | 同上 | 同上且无鼠标标记 | `["需要能量"]` |
| 技能3 图标（鼠标） | `skill_3_ui._input` mask4 分支 | `mask_4.visible and 悬停左键按下` | `["需要能量", true]` |
| 技能3（按 3） | 同上 | `mask_4.visible and event.is_action_pressed("3")` | `["需要能量"]` |

技能3 分支重写为：先判 mask4 可见，再在**括号化**的"有效输入"条件上发射事件后 return——不复用原 `A and B and C or D` 裸表达式，鼠标划过（motion）不触发。Alt+3 走能量按钮路径产生提示；同一次输入不会双弹（图标路径判定的是悬停左键 + "3" 动作键，Alt+3 不在其中）。金币不足类（buff 购买×3/金币技能购买）不加提示（disabled 联动已反馈）；刷新付费分支保留静默守卫（不扣费/不换品/不抬费后 return，无发射）。

### D6 场景微调

- 内部 TextureRect 置 `mouse_filter = IGNORE`（Label 默认 IGNORE 不用改）
- **层级方案（用户选定）**：`alert_ui` 节点**本身即 CanvasLayer**（`layer = 101`，压过 SkillTooltipPopup 的 TooltipManager layer=100），不直接挂 `alert_bubble.gd`（动画的 scale/pivot 依赖 Control，CanvasLayer 无此能力）——其下新增 `alert_box`（Control）作为脚本宿主承载 54×24 盒子、`pivot_offset_ratio`、`mouse_filter=2` 与弹出动画原属性，TextureRect/alert_label 挂 `alert_box` 下；`%alert_label` 走 owner 唯一名映射不受 parent 变化影响。注意：CanvasLayer 上不能挂 Control 脚本（类型不匹配导致脚本失效），也不能在编辑器里把 `scale/transform` 错转写进 layer 节点
- **待机隐藏**：`alert_bubble._ready()` 将自身 `scale` 置 0（不用 `visible=false`——编辑器会序列化该状态导致气泡永久消失；曾因此排查"看不到弹出"）
- 删除 `soldier_skills.tscn` 中 mask4 下 `visible = false` 的"需要能量"Label（旧静态方案残留，功能已被气泡取代；测试引用的是 mask_4 本体，删子 Label 无影响）

### D7 不加血瓶 handler 守卫的论证

没血瓶/满血时 `potion_button.disabled = true`（`total_coins` setter 与 `_update_potion_button_state` 双点维护）且引擎保证 disabled 不响应鼠标与快捷键——handler 守卫是永 false 死代码。若未来有人移除禁用逻辑复现该分支，届时再补提示（写入甘特范围外）。

## Risks / Trade-offs

- **鼠标/键盘触发源区分依赖 gui_input 标记**：GUI 事件流保证 `gui_input` 先于 `pressed` 到达同帧 handler，正常路径无竞态；若未来引入"非鼠标/非 shortcut 的按钮触发源"（如代码直调 pressed），会被判为键盘路径——描述为默认位置语义，可接受。
- **守卫路径测试简单化**：刷新守卫无发射，测试只断言"不射 + 数据不变"（金额/商品/费用），反断言天然免时序差复现；联动本身在既有测试（skill_hover_diag/save_flow_test）覆盖。
- **BACK 过冲观感依赖手动验证**：数值是初值，实机看效果微调；不影响行为断言（scale 收敛回 0）。
- **鼠标位置在 headless 环境恒为 (0,0)**：位置断言不可跨环境稳定，测试只断言 payload 的 at_mouse 分路与发射次数，位置由 5.2 实机验收。
- **提示与 tooltip 同屏可能性**：气泡弹出于点击瞬间，tooltip 一般在点击流程中被 reset/移出；极端情况下气泡(z=5, 根节点内)与 tooltip popup(CanvasLayer) 同屏，可接受，不为此做互斥。
- **连发提示互相覆盖**：全局单实例语义下，几乎同时的两次提示只留最后一条——当前触发点在单次输入只产生一条，无实际冲突。
- **pivot_offset_ratio 为 4.6+ 属性**：项目 features 标注 "4.7"，编辑器已序列化该属性，运行时正常；若引擎版本回退需改回像素 `pivot_offset`（风险极低）。
