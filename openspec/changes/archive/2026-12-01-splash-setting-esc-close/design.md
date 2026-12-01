## Context

- "ESC 关设置"目前唯一实现在 `scenes/pause_ui.gd` 的 `_unhandled_input`（action `"esc"`，InputMap 自定义，见 project.godot）。`pause_ui.tscn` 只被 `main.tscn` 实例化。
- `setting_ui.tscn` 被 `splash.tscn` 与 `main.tscn` 共同实例化；面板 `_ready` 时 `EventBus.subscribe('setting_ui', ...)` 并加入 group `"setting_ui"`。
- process_mode 现状（已提交的场景，本变更不改任何 `.tscn`）：基础 `setting_ui.tscn` 根节点为 `PROCESS_MODE_ALWAYS`；`main.tscn` 的 setting_ui 实例覆盖为 `PROCESS_MODE_WHEN_PAUSED`（未暂停收不到输入、暂停时可处理）；`splash.tscn` 实例沿用基础值 ALWAYS。
- 关闭路径现状分裂：X 按钮 `_on_texture_button_pressed` 直接 `hide()`；ESC（经 pause_ui）与 pause_ui 按钮路径走 `EventBus.event_emit('setting_ui', ['hide'])`。
- `EventBus.event_emit` 在信号未注册时静默跳过、`subscribe` 自动 `add_user_signal`（event_bus.gd L30-48），改为事件路径无崩溃风险。
- `_unhandled_input` 按逆树序派发：main.tscn 中 setting_ui 实例排在 pause_ui 之后，逆序下先于 pause_ui 收到事件（仅在 setting_ui 可处理时生效，见 D4）。
- 动机见 proposal.md 的 Why；行为契约见 specs/setting-ui/spec.md。

## Goals / Non-Goals

**Goals:**
- 面板自带 ESC 关闭，行为随面板实例化自动出现在任何宿主场景（含 splash）。
- 关闭动作单一事件出口（`EventBus 'setting_ui' ['hide']`）。
- 战局场景（main）现有行为逐场景不变（含暂停态）。

**Non-Goals:**
- 不修改 `pause_ui.gd`、任何 `.tscn`、InputMap。
- 不给 splash 引入暂停语义（ESC 不可见时不做任何事）。
- 不做 ESC 打开/切换面板（toggle）。
- 打开路径已是事件驱动，不动。

## Decisions

**D1 — ESC 关闭放进 `setting_ui.gd` 自身（方案 A）**，而非 splash 实例化 pause_ui（方案 B）或抽共享 esc-closer 节点（方案 C）。
- B 会让"暂停面板 + 返回主菜单按钮 + `get_tree().paused`"整套语义进入标题画面，需加禁用旗标，耦合与荒谬度都高。
- C 需要重构 pause_ui 并新建场景/脚本，改动面远超 6~8 行收益。
- A 的载体是两个场景共同实例化的面板节点，行为内聚，未来新宿主场景自动获得。

**D2 — 仅面板可见时处理 ESC 并 `set_input_as_handled()`**；不可见时直接放行。
- 保住 main 场景"面板隐藏时 ESC 切暂停"的现状（pause_ui 依赖该事件穿透）。

**D3 — 三条关闭路径（X 按钮、ESC、pause_ui 触发）统一经 `EventBus 'setting_ui' ['hide']`**。
- 与 pause_ui 现有注释的意图一致（"用现有事件关闭，保持它自己的收尾逻辑"），出口唯一。
- 备选：X 保持直接 `hide()`（少一层间接，但出口分裂，未来加收尾逻辑会漏）。

**D4 — 不改 setting_ui 的 process_mode**，直接依赖场景既有 process_mode 语义分治（初稿误记 setting_ui 为 INHERIT；实际基础 tscn 已是 ALWAYS、main 实例覆盖为 WHEN_PAUSED，故无需新增任何 flag）：
- splash：setting_ui（ALWAYS）收到 ESC → 自关并吃掉事件，splash 由此自动获得 ESC 关闭能力。
- main 未暂停：setting_ui（WHEN_PAUSED=不可处理）收不到输入，仍由 pause_ui（PROCESS_MODE_ALWAYS）的"第一优先"分支关闭——与现状一致。
- main 已暂停：setting_ui（WHEN_PAUSED=可处理）先于 pause_ui（逆树序）收到 ESC → 自关并吃掉事件，保持暂停（现状该态由 pause_ui 第一优先分支关闭，最终行为相同：面板关、保持暂停，仅触发路径不同）。
- 面板不可见时一律放行，ESC 穿透给 pause_ui 正常切换暂停。

**D5 — 判定用 `is_action_pressed("esc")`**（项目自定义 action），不硬编码 `KEY_ESCAPE`；与项目所有现存 ESC 逻辑一致，改键位不漏。

**D6 — 验证方式：headless SceneTree 守护脚本**（沿用 `test/check_*.gd` 惯例）：实例化 splash，注入 `InputEventKey`（物理 ESC 码）走 `Input.parse_input_event` 路径断言面板可见性翻转；同时监听 EventBus 断言 `hide` 事件发出。

## Risks / Trade-offs

- [main 场景双监听器的派发顺序依赖树序] → main.tscn 中 setting_ui 在 pause_ui 之后是既成事实；即使未来实例顺序调整使 pause_ui 先收到，其"第一优先关设置"分支保证最终行为不变（仅触发路径变化）。守护测试覆盖未暂停/暂停两侧。
- [未暂停态与暂停态由两个脚本分治] → 边界由 process_mode 语义划定（D4），测试场景逐条对应 spec 的 4 个 ESC scenario。
- [X 按钮改走事件后依赖面板自身订阅] → 面板 `_ready` 先 subscribe 再可能收到 emit，回调即 `hide`；EventBus 无订阅者时静默跳过，无崩溃面。
- [OptionButton 下拉弹开时按 ESC] → Popup 自身消费 ESC 关闭下拉，`_unhandled_input` 不会触发，面板不误关（Godot 内置行为），无需处理。

## Migration Plan

纯行为代码变更，无数据/存档迁移。回滚 = 还原 `scripts/setting_ui.gd` 单文件。

## Open Questions

无——X 按钮统一事件已获用户确认，其余决策在探索阶段已定。
