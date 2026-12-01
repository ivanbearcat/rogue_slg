## 1. BUG1修复：骰子调整技能目标引用保存

- [x] 1.1 在 `scripts/coin_skill_system.gd` 中添加实例变量 `var _dice_adjust_target: Slime = null`
- [x] 1.2 修改 `dice_adjust_clicked()` 函数：在 `if Current.slime:` 分支内添加 `_dice_adjust_target = Current.slime` 保存目标引用
- [x] 1.3 修改 `dice_adjust_apply()` 函数：将EventBus事件从 `EventBus.event_emit("dice_adjust_apply", ["dice_adjust"])` 改为 `EventBus.event_emit("dice_adjust_apply", ["dice_adjust", _dice_adjust_target])`，传递目标史莱姆
- [x] 1.4 修改 `scripts/game_manager.gd` 的 `_on_dice_add_button_pressed()`：将 `if Current.slime:` 改为使用EventBus传递的目标参数，从回调参数中获取目标史莱姆（第2个参数），用该引用替代 `Current.slime`
- [x] 1.5 修改 `scripts/game_manager.gd` 的 `_on_dice_sub_button_pressed()`：同1.4，使用传递的目标参数替代 `Current.slime`
- [x] 1.6 修改 `scripts/game_manager.gd` 的 `_on_cancel_dice_adjust_button_pressed()`：添加 `coin_skill_system._dice_adjust_target = null` 或通过EventBus清除引用
- [ ] 1.7 验证BUG1修复：运行场景，选择骰子调整技能，点击有骰子的格子，移开鼠标后点击▲/▼按钮，确认骰子点数正常变化

## 2. BUG3修复：击杀倍率Buff实现

- [x] 2.1 创建 `scripts/buff/kill_multiplier_buff.gd`：继承 `Buff`，实现 `set_buff()`（创建buff_texture）、`process_buff()`（遍历 `Current.active_dice_types`，对每个骰型 `Current.set(type_to_percent[dice_type], Current.get(...) + Current.slime_die_sum * 2)`）、`clear_buff()`
- [x] 2.2 在 `config/buff.json` 末尾添加击杀倍率Buff配置条目：`buff_id: "kill_multiplier"`, `buff_name: "击杀倍率"`, `buff_res: "res://scripts/buff/kill_multiplier_buff.gd"`, `buff_type: "post_attack_buff"`, `buff_price: 7`, `family: "combo"`, `tags: ["on_kill", "slime_count", "linear", "aggression", "rare"]`
- [ ] 2.3 验证BUG3修复：运行场景，购买击杀倍率Buff，进行攻击击杀史莱姆，确认骰型板倍率数值正确增加（每击杀1个史莱姆+2%）

## 3. 集成验证

- [ ] 3.1 确认两个修复均不破坏现有Buff系统、商店系统、骰型计分系统
- [x] 3.2 确认 `godot_validate_script` 对所有修改的 `.gd` 文件无语法错误
