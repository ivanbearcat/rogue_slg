## 1. 修复关卡切换史莱姆生成数量

- [x] 1.1 在 `_on_stage_clear_button_pressed()` 中，在 `_clear_all_slimes()` 之后、`_pre_create_slime()` 之前，添加 `Current.slime_create_num = 3` 重置语句
- [x] 1.2 验证：在第8-10回合过关后，新关卡第一回合预生成3个史莱姆（而非6个）
- [x] 1.3 验证：新关卡第二回合开始时，`_turn_process` 正常重置 `slime_create_num=3` 并根据回合数和buff应用加成

## 2. 修复能量突破上限

- [x] 2.1 在 `current.gd` 的 `power` setter 中，将 `_player_hp = mini(v, max_hp)` 模式应用到 power：在 setter 开头添加 `_power = mini(v, max_power)` 约束（注意：当前 setter 没有使用中间变量，需要参照 player_hp 的模式重构）
- [x] 2.2 在 `slime_small.gd` 的 `_on_animated_sprite_2d_animation_finished()` 中，将 `Current.power += 1` 改为 `Current.power = mini(Current.power + 1, Current.max_power)` 作为双重保险
- [x] 2.3 验证：击杀能量史莱姆时能量不超过 max_power（2）
- [x] 2.4 验证：能量瓶（`Current.power = Current.max_power`）功能正常
- [x] 2.5 验证：buff增加 max_power 后，能量上限正确提升

## 3. 修复升级加血与扣血顺序

- [x] 3.1 在 `_check_and_level_up()` 中，将 `Current.player_hp += 1` 和 `if Current.level % 5 == 0: Current.max_hp += 1; Current.player_hp += 1` 的HP增加逻辑移除，改为设置标记变量 `_pending_level_up_hp_bonus = 1` 和 `_pending_level_up_max_hp_bonus = 0`（每5级+1）
- [x] 3.2 在 `game_manager.gd` 中新增函数 `_apply_level_up_hp_bonus()`，读取标记变量并应用HP增加
- [x] 3.3 在 `skill_attack()` 中，将 `_apply_hp_damage()` 调用移到升级检查完成之后，并在 `_apply_hp_damage()` 之后调用 `_apply_level_up_hp_bonus()`
- [x] 3.4 在 `_on_turn_button_pressed()` 中，同样调整 `_apply_hp_damage()` 和 `_apply_level_up_hp_bonus()` 的调用顺序
- [x] 3.5 确保 `_apply_level_up_hp_bonus()` 在 `_pre_hero_turn_begin()` 的游戏失败判定之前执行
- [x] 3.6 验证：击杀史莱姆触发升级时，先扣血再加升级血
- [x] 3.7 验证：扣血至0但升级回血后不判定游戏失败
- [x] 3.8 验证：跳过回合时升级加血顺序正确
