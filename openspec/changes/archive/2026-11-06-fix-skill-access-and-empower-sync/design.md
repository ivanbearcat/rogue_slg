## Context

两条互不相干的 UI 状态链各有断点（动机见 proposal）：

- **链 A（读档可操作性）**：三个技能 UI（`skill_1/2/3_ui.gd`）的 `_input` gate 都写死 `Current.clicked_hero == null → return`。`clicked_hero` 全项目唯一写入点是 `idle.exit()`。新开局经 `_turn_process → _pre_hero_turn_begin` 的 `for hero ... transition_to("idle")` 意外命中该赋值（transition_to 无同态守卫，必定重走 exit），读档路径 `_restore_run_from_save` 缺这一步。
- **链 B（赋能图标同步）**：三个能量按钮（toggle + 共享 ButtonGroup + Alt 快捷键）切换时，引擎静默 unpress 旧按钮并只触发新按钮的 `pressed`；`_skill_power_up()` 虽先调 `_on_skill_power_reset()`，但该函数只重置 hero_ui_1/2 的 shader enable 与 `power_skill`，不重开 `mask4`。`mask4` 的隐/显只分别在"赋能嘲讽"的 enter/disarm 分支被触碰，是从未被 `_on_skill_power_reset` 覆盖的孤儿资源。`power_skill` 还在存档快照里（回合边界可能非 0），恢复后场景重建的按钮/mask 是"全锁定"初值，构成三方失步。

相关既有事实：`mask4` 同时被 `skill_1_ui.gd` 与 `skill_3_ui.gd` 以 `%mask4` 引用（同场景同一节点）；嘲讽选择与否由 `skill_3_ui._input` 的 `mask4.visible == true → return` gate 决定；赋能消耗在 `skill_system.skill_attack/skill_move` 的 `if Current.power_skill:` 处。

## Goals / Non-Goals

**Goals:**

- 读档恢复完成后与新开局同一可用性：技能图标/热键直接响应。
- 赋能 UI（mask4、hero_ui_1/2 发光、按钮按下态）与 `Current.power_skill` 单一真相一致，任何触发点（切换/复位/恢复）共用同一同步入口。
- 修复范围严格收敛在两个报告的 BUG；不改变战斗数值、能量经济与存档格式。

**Non-Goals:**

- 不重构技能 UI 多着笔：不拆分三个 `_input` gate、不改 ButtonGroup 机制、不引入新的 UI 组件。
- 不处理"赋能未用跨越回合是否过期"的设计问题（现行为：`power_skill` 不随 `_turn_clean` 复位；保持现状，留作独立讨论）。
- 不处理执行端任意技能消耗任意赋能的低级歧义（如 power_skill==3 时用横斩；现状允许且消耗）——赋能消耗归属留给后续 change。
- 不新增存档字段（`.openspec` 三处清单不动）。

## Decisions

**D1 — 读档补"英雄状态重置"而非直接赋值 `clicked_hero`**
恢复收口段加 `_pre_hero_turn_begin` 同款循环：

```
for hero in Current.all_hero_array:
    hero.hero_state_machine.transition_to("idle")
```

经 `idle.exit()` 赋值 `clicked_hero`，与新开局的机制完全同构（同一行代码语义）；若未来引入多英雄/初始状态变更，行为自然一致。备选 `Current.clicked_hero = hero` 更"直接"，但绕过了状态机语义（初始态若改则失配），弃置。
落点：`_restore_run_from_save` 第 9 步（`CursorManager.reset_cursor()` 附近、`finish_restore()` 之前），避免与 `do_pre_hero_turn_buff` 的时序互扰。

**D2 — 赋能同步收口为 `_sync_power_ui()`**（新函数，`skill_1_ui.gd`）
以 `Current.power_skill` 为唯一真相，一次性写全部五个视觉位：

| 真相 | 视觉位 |
|---|---|
| `power_skill == 1` | `hero_ui_1` 发光（shader enable） |
| `power_skill == 2` | `hero_ui_2` 发光 |
| `power_skill != 3` | `mask4.show()`（否则 `.hide()`） |
| 逐项 | `skill_i_button.button_pressed = (power_skill == i)` |

调用点改写为收口：`_skill_power_up()` 末尾（分支内部 `show/hide` 的散写全部移入）；`_on_skill_power_reset()`（先置 `power_skill = 0` 再收口）。事件链 `skill_power_reset` / `skill_button_reset` 的配对语义不变，结果幂等。
备选"在各调用点补一行 `mask4.show()`"改动最小，但孤儿资源问题依旧（下次新增赋能相关 UI 仍会漏）；单点同步是防复发形态，故取此。

**D3 — 恢复端复用 D2 入口而非新事件**
`_restore_run_from_save` 装配完成后（UI 引用已就绪）对 `hero_skill_ui` 调一次同步（经 `power_skill` 真相刷新），不新增 EventBus 事件。新事件意味着订阅时序要走 `_ready` 竞态审查； Draws on: `_set_hero_properties` 已把 `hero_skill_ui` 指向 `%skill_1` 挂点，直接调用无时序风险。

**D4 — 按钮按下态由同步函数直写**
ButtonGroup 只在"点击另一个"时静默 unpress，直写 `button_pressed` 不触发 `pressed` 信号（本项目只连了 `pressed`），无递归/双回调风险；`skill_power_reset` 事件路径因 D2 顺带幂等复位。容错：`button_pressed` 赋值会触发 `toggled`，无订阅者，无副作用。

## Risks / Trade-offs

- **[transition_to("idle") 在恢复末段跑一次"离开idle/进入idle"日志] → 无害**：进/出 idle 的副作用仅动画播放与 `clicked_hero` 赋值；恢复窗口玩家输入尚未生效，无动画竞态。
- **[D2 对"执行时消耗"路径的改变] → 语义保持**：`skill_system` 消耗后的 `skill_power_reset` + `skill_button_reset` 配对经收口后结果不变（全灭+弹起+锁定），玩家可见行为无差异。
- **[恢复端同步依赖节点引用就绪时序] → 落点约束**：同步调用必须晚于 `_set_hero_properties`（引用装配）且早于 `finish_restore()`（收口）；任务清单里显式标注该位置约束。
- **[测试对 UI 节点的依赖] → headless 可行性**：`test/scripts/skill_hover_diag.tscn` 已实例化 soldier_skills 场景可复用；赋能断言驱动 `_skill_power_up` 需 Power>0，测试里直写 `Current.power`（mock 链路已有先例）。
