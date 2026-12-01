## 1. 删除game_manager.gd中的生命史莱姆逻辑

- [x] 1.1 删除`_apply_hp_damage()`中的生命史莱姆触发条件（L1250-1251: `if hp_before > 3 and Current.player_hp <= 3 and not Current.life_slime_spawned_this_stage: _create_life_slime()`）
- [x] 1.2 删除`_create_life_slime()`整个函数（L1300-1308）
- [x] 1.3 简化`_apply_hp_damage()`中的扣血计数：删除`not _slime.is_life_slime`条件（L1230），所有史莱姆统一计入
- [x] 1.4 简化`_apply_score_heal()`中comeback_king的两处史莱姆计数：删除`not _slime.is_life_slime`条件（L1269, L1292）
- [x] 1.5 简化`_check_stage_clear()`中sustain的史莱姆计数：删除`not _slime.is_life_slime`条件（L1382）
- [x] 1.6 删除关卡切换时的`Current.life_slime_spawned_this_stage = false`（L1795）

## 2. 删除slime_small.gd中的生命史莱姆属性和逻辑

- [x] 2.1 删除`var is_life_slime: bool = false`属性（L24）
- [x] 2.2 删除击杀回血逻辑（L67-73: `if is_life_slime: Current.player_hp += 3` 及浮动文字）

## 3. 删除current.gd中的生命史莱姆状态变量

- [x] 3.1 删除`var life_slime_spawned_this_stage: bool = false`（L552）及相关注释（L551）

## 4. 清理测试代码

- [x] 4.1 删除`test/scripts/buff/buff_test_helper.gd`中的`life_slime_spawned_this_stage`（L98）和`is_life_slime`（L251）
- [x] 4.2 删除`test/scripts/buff/mock_current.gd`中的`life_slime_spawned_this_stage`（L115）及重置行（L171中的`life_slime_spawned_this_stage = false`）
- [x] 4.3 删除8个测试文件中的`slime.is_life_slime = false`（L37）: test_buff_system.gd, test_coin_buffs.gd, test_combo_buffs.gd, test_debuffs.gd, test_desperation_buffs.gd, test_resonance_buffs.gd, test_swarm_buffs.gd, test_vitality_buffs.gd

## 5. 更新文档

- [x] 5.1 更新`openspec/specs/vitality-buffs/spec.md`: 生机霸主增幅范围从"血瓶使用、以战养战过关回血、生命史莱姆击杀回血"改为"血瓶使用、以战养战过关回血"
- [x] 5.2 检查`GAMEPLAY_DESIGN_CURRENT.md`中是否有生命史莱姆描述需要删除

## 6. 验证

- [x] 6.1 运行游戏验证：HP穿过≤3时不再触发生命史莱姆
- [x] 6.2 运行游戏验证：所有史莱姆统一计入扣血数量（不再有排除逻辑）
- [x] 6.3 运行游戏验证：击杀史莱姆不再有+3HP回血
- [x] 6.4 运行buff测试验证：测试文件无编译/运行错误