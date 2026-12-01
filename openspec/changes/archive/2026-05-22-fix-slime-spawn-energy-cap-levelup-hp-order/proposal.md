## Why

游戏中存在3个影响核心玩法的BUG：1）关卡切换时预生成史莱姆未正确重置，导致上一关结尾的6个史莱姆错误地出现在下一关开头（应出现3个）；2）能量值可以突破上限2，违反了能量系统的核心约束；3）击杀史莱姆触发升级时，升级加血的顺序错误——先加了升级的HP再扣场上史莱姆造成的伤害，导致玩家多回了血。

## What Changes

- 修复关卡切换时 `_slime_create_array` 未清空的BUG：在 `_on_stage_clear_button_pressed` 中调用 `_clear_all_slimes()` 后，`_pre_create_slime()` 应基于新关卡的 `slime_create_num=3` 生成，但上一关预生成的6个史莱姆残留在 `_slime_create_array` 中未被清除
- 修复能量突破上限的BUG：`slime_small.gd` 中 `Current.power += 1` 没有上限检查，需要增加 `mini(power + 1, max_power)` 的约束
- 修复升级加血顺序BUG：`_check_and_level_up()` 中 `Current.player_hp += 1` 在 `_apply_hp_damage()` 之前执行，应改为先扣血再加升级HP

## Capabilities

### New Capabilities
- `slime-spawn-reset`: 关卡切换时正确重置预生成史莱姆，确保新关卡按正确数量生成
- `energy-cap-enforcement`: 能量增加时强制执行上限约束，防止能量溢出
- `levelup-hp-order`: 升级加血与场上扣血的正确执行顺序

### Modified Capabilities

## Impact

- `scripts/game_manager.gd`: `_on_stage_clear_button_pressed()`、`_check_and_level_up()`、`_apply_hp_damage()` 调用顺序
- `scripts/slime_small.gd`: `_on_animated_sprite_2d_animation_finished()` 中能量增加逻辑
- `scripts/autoload/current.gd`: `power` setter 可能需要增加上限约束
