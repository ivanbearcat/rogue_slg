## Why

两个实际游玩 BUG：

1. **继续游戏后不能直接用技能**：读档恢复停在"我方回合可操作"，但技能图标/热键（1/2/3）无响应，必须先点英雄（进入移动）才恢复。根因：`Current.clicked_hero` 全项目唯一赋值点在 `idle.exit()`；新开局流程的 `_turn_process → _pre_hero_turn_begin` 会强制重跑英雄 idle（顺带完成自动选中），而 `_restore_run_from_save` 只重放 buff 一侧的 `do_pre_hero_turn_buff`，漏掉英雄状态重置——读档后 `clicked_hero` 为 null，技能 UI 的输入 gate 全部静默吞掉。
2. **嘲讽技能被赋能后不会"暗掉"**：赋能嘲讽（Alt+3/能量按钮，`mask4` 隐藏=解锁亮态）后，再按其他技能的能量按钮或 Alt+1/Alt+2，嘲讽图标仍是亮态。根因：三个能量按钮共享 ButtonGroup，切换时引擎只会**静默 unpress** 嘲讽按钮；而每次赋能切换都先走的 `_on_skill_power_reset()` 只重置 hero_ui_1/2 材质与 `power_skill`，从不重开 `mask4`——UI 与 `Current.power_skill` 失步，甚至导致后续嘲讽可被无授权选中并烧掉属于其他技能的能量。

## What Changes

- **读档恢复补英雄自动选中**：`_restore_run_from_save` 收口处补跑 `_pre_hero_turn_begin` 的"重置英雄状态"环节（`for hero in Current.all_hero_array: transition_to("idle")`），经 `idle.exit()` 完成 `clicked_hero` 赋值；恢复完成后技能图标/热键立即可用，与新开局一致。
- **赋能 UI 单点同步**：在 `skill_1_ui.gd` 建立以 `Current.power_skill` 为唯一真相的同步入口（material enable / `mask4` 显隐 / 按钮按下态），`_skill_power_up` 与 `_on_skill_power_reset` 全部收口到该函数；不变式：`mask4.visible ⇔ power_skill != 3`，`hero_ui_1/2 赋能发光 ⇔ power_skill == 1/2`。
- **恢复后赋能 UI 刷新**：`power_skill` 随存档持有，但按钮按下态/mask4 不入档；恢复收口时按 `Current.power_skill` 刷一次赋能 UI，消除读档后的三方失步（如保存点嘲讽处于已赋能未使用状态）。

## Capabilities

### New Capabilities

- `hero-skill-empower-ui`: 英雄技能能量赋能（单选互斥、图标遮罩/发光同步规则、无能量拒绝、执行消耗与重置）的行为规格；当前无任何能力规格覆盖该 UI 语义。

### Modified Capabilities

- `save-system`: "读档重建战局"需求的"流程停在'我方回合可操作'"验收补齐——恢复后英雄 SHALL 处于已选中态，技能图标/热键 SHALL 直接可用（含赋能遮罩与 `power_skill` 一致），不再要求先手动点英雄。

## Impact

- `scripts/game_manager.gd`：`_restore_run_from_save` 收口段补英雄状态重置（与 `_pre_hero_turn_begin` 同款循环）。
- `scripts/ui/skill_1_ui.gd`：新增 `_sync_power_ui()` 同步函数；`_skill_power_up` / `_on_skill_power_reset` 改为收口调用。
- 场景 `scenes/soldier_skills.tscn` 不改结构（ButtonGroup/toggle/快捷键既有行为保持）。
- 验证：headless 测试基建已有（`test/scripts/save_flow_test`、`test/scripts/skill_hover_diag`），分别补断言：读档后 `clicked_hero` 非空且技能 gate 通过；赋能切换后 mask4/材质/按钮与 `power_skill` 一致。
