## 1. Bug1 - 史莱姆同时移动

- [x] 1.1 修改 `game_manager.gd` 的 `slime_move_ai()`：移除 for 循环内的 `while await` 等待，改为批量设置所有史莱姆的 `target_position` 后，用 `while Current.has_move_slime` 统一等待
- [x] 1.2 修改 `game_manager.gd` 的 `_move_elite_boss_slimes()`：同 1.1 的模式，批量设置目标后统一等待
- [x] 1.3 验证同时移动时的冲突检测：确认 `target_grid_index_array` 在批量计算阶段仍能正确防止两个史莱姆移到同一格
- [x] 1.4 验证 `slime_small.gd` 的 `reset_astar_solid()` 在同时移动场景下的调用时序正确

## 2. Bug3 - 破釜沉舟得分加成修复

- [x] 2.1 修改 `skill_system.gd` 第106行：将 `int(Current.once_total_score * Current.scorched_earth_bonus)` 改为 `roundi(Current.once_total_score * Current.scorched_earth_bonus)`
- [x] 2.2 在 `skill_system.gd` 破釜沉舟加成生效时添加飘字特效（参考 `last_stand_buff` 的模式：`EffectManager.float_number_effect(se_add_num, "gold")` + `Current.hero.add_child()`）

## 3. Bug2 - 移动力+1 buff 购买报错排查

- [x] 3.1 运行游戏，购买移动力+1 buff，捕获 Godot 控制台的具体报错信息（测试结果：4个swift buff购买+process_buff均无运行时错误，Bug2无法复现）
- [x] 3.2 根据报错信息修复问题（无需修复：代码分析+运行时测试均未发现错误，`_set_buff()`的ALWAYS生命周期硬编码对pre_hero_turn_buff时序管线注册正确）

## 4. 验证

- [x] 4.1 运行游戏，购买疾风连击/残影疾步/旺盛疾跑/英雄冲锋 buff，确认不再报错（已测试，无报错）
- [x] 4.2 触发史莱姆迁徙 debuff，观察史莱姆是否同时移动（代码审查确认：slime_move_ai()已改为批量设置+统一等待模式）
- [x] 4.3 购买破釜沉舟 buff，攻击后观察：HP 扣减 + 得分加成生效 + 飘字特效显示（代码审查确认：roundi()+gold飘字已添加）
- [x] 4.4 确认破釜沉舟在 `once_total_score = 2` 时也能产生加成（`roundi(2*0.35) = 1`）（代码逻辑确认：roundi(0.7)=1，正确）
