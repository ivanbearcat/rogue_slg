## Context

当前游戏存在两个影响核心玩法的BUG：

**BUG1（骰子调整技能失效）**：`game_manager.gd` 中的 `_on_dice_add_button_pressed()` 和 `_on_dice_sub_button_pressed()` 依赖 `Current.slime` 获取目标史莱姆。但当 `dice_adjust_ui` 弹出时，鼠标移出史莱姆的 `Area2D`，触发 `slime_small.gd` 的 `_on_area_2d_mouse_exited()` 将 `Current.slime` 置为 `null`。即使游戏暂停（`get_tree().paused = true`），鼠标事件仍然触发，导致 `if Current.slime:` 守卫失败，+1/-1操作被跳过。

**BUG3（击杀倍率Buff未实现）**：`config/buff.json` 中没有击杀倍率Buff条目，`scripts/buff/` 下也没有对应的 `kill_multiplier_buff.gd`。现有的 `kill_combo_buff.gd`（击杀连击）仅做加分，不影响骰型倍率。需要新增一个Buff，每击杀1个史莱姆为当前已激活骰型各+2%倍率。

现有模式参考：`slime_percent_score_increase_buff.gd` 已实现了几乎相同的倍率逻辑——遍历 `Current.active_dice_types`，对每个类型通过 `Current.set(type_to_percent[dice_type], Current.get(...) + 2)` 增加倍率。新Buff可复用此模式，加入 `slime_die_sum` 作为倍率系数。

## Goals / Non-Goals

**Goals:**
- 修复BUG1：骰子+1/-1按钮在UI弹出后仍能正确操作目标史莱姆
- 修复BUG3：实现击杀倍率Buff，使击杀数影响骰型倍率
- 两个修复均不破坏现有Buff系统、商店系统、骰型计分系统

**Non-Goals:**
- 不修复BUG2（BOSS诅咒debuff图标不显示），用户明确要求暂不处理
- 不重构骰子调整技能的整体流程
- 不修改 `slime_small.gd` 的 `_on_area_2d_mouse_exited()` 行为（该行为在其他上下文中是正确的）

## Decisions

### D1：BUG1修复方案 — 实例变量保存目标引用

**选择**：在 `coin_skill_system.gd` 中增加 `var _dice_adjust_target_slime` 实例变量，在 `dice_adjust_clicked()` 时保存 `Current.slime`，在 `dice_adjust_apply()` 时通过EventBus传递给 `game_manager` 的回调。

**备选方案**：
- A) 修改 `slime_small.gd` 的 `_on_area_2d_mouse_exited()`：暂停时不清空 `Current.slime` → **否决**，因为暂停期间其他逻辑可能依赖 `Current.slime = null` 的语义
- B) 在 `game_manager.gd` 的按钮回调中直接保存 `Current.slime` → **否决**，因为 `_on_dice_add/sub_button_pressed` 是按钮信号回调，无法在回调前保存状态
- C) 将目标史莱姆通过EventBus参数传递 → **部分采纳**，在 `dice_adjust_apply` 事件中附带目标史莱姆信息

**最终方案**：
1. `coin_skill_system.gd` 新增 `var _dice_adjust_target: Slime = null`
2. `dice_adjust_clicked()` 中保存：`_dice_adjust_target = Current.slime`
3. `dice_adjust_apply()` 中通过EventBus传递目标：`EventBus.event_emit("dice_adjust_apply", ["dice_adjust", _dice_adjust_target])`
4. `game_manager.gd` 的 `_on_dice_add_button_pressed()` 和 `_on_dice_sub_button_pressed()` 改为使用传入的目标而非 `Current.slime`
5. 取消操作时清除引用：`_on_cancel_dice_adjust_button_pressed()` 中添加 `_dice_adjust_target = null`

### D2：BUG3修复方案 — 新增 `kill_multiplier_buff.gd`

**选择**：创建独立的 `kill_multiplier_buff.gd`，作为 `post_attack_buff` 类型Buff，遵循现有Buff模式。

**逻辑**：
- 遍历 `Current.active_dice_types` 中每个已激活骰型
- 对每个骰型，增加 `slime_die_sum * 2%` 的倍率
- 使用 `Current.set()/get()` 修改对应的 percent label

**参考实现**：`slime_percent_score_increase_buff.gd`（固定+2%）+ `kill_combo_buff.gd`（使用 `slime_die_sum` 系数）

**buff.json 配置**：
```json
{
    "buff_id": "kill_multiplier",
    "buff_name": "击杀倍率",
    "buff_icon": "res://icon.svg",
    "buff_tooltip": "每击杀1个史莱姆，当前组合骰型的倍率+2%",
    "buff_res": "res://scripts/buff/kill_multiplier_buff.gd",
    "buff_type": "post_attack_buff",
    "buff_price": 7,
    "family": "combo",
    "tags": ["on_kill", "slime_count", "linear", "aggression", "rare"]
}
```

### D3：EventBus参数传递格式

EventBus.event_emit 会在参数前自动添加事件名作为第一个参数。回调函数收到的参数格式为 `[event_name, ...user_params]`。

对于 `dice_adjust_apply` 事件，当前只传递 `["dice_adjust"]`。修改后传递 `["dice_adjust", target_slime]`，回调中通过第二个参数获取目标。

## Risks / Trade-offs

- **[实例变量生命周期]** `_dice_adjust_target` 在 `dice_adjust_clicked` 时赋值，在 `dice_adjust_apply` 或取消时清除。如果游戏流程异常中断（如场景切换），该引用可能指向已释放的对象 → **缓解**：在 `process_buff` 前检查引用有效性，使用 `is_instance_valid()` 或 `!= null` 判断
- **[倍率叠加平衡]** 击杀倍率与现有 `slime_percent_score_increase_buff` 可能同时生效，叠加效果需游戏设计确认 → **当前方案**：两者独立生效，各加各的倍率，这是现有Buff系统的通用行为
- **[buff_type 选择]** 新Buff注册为 `ALWAYS` 类型（通过 `_set_buff` 函数），与现有商店购买Buff一致 → 如果需要改为一次性或关卡级别，后续可调整
