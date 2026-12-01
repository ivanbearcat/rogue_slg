## 1. 得分累计回血核心机制

- [x] 1.1 在 `current.gd` 中新增得分回血变量：`score_heal_accumulated`(累计值)、`score_heal_threshold`(当前阈值)、`score_heal_base_threshold`(起步阈值=20)、`score_heal_threshold_increase`(每次回血后涨幅=15)、`iron_stomach_reduction`(铁胃减伤值)、`deadline_walker_active`(死线行者是否激活)
- [x] 1.2 在 `current.gd` 中新增 `score_heal_threshold` setter，关卡开始时根据关卡数计算起步阈值 `base_threshold × 1.2^(stage-1)`
- [x] 1.3 在 `game_manager.gd` 的回合结算流程中（`skill_attack()` 和 `_on_turn_button_pressed()`），在扣血之前插入得分累计回血结算：累计得分→检查阈值→回血→阈值上涨→循环检查是否连续回血
- [x] 1.4 在 `game_manager.gd` 的过关结算流程中（`_check_stage_clear()` 相关），重置累计值和阈值
- [x] 1.5 在回血结算中集成生机霸主增幅：检查vitality系buff≥4时，回血量×1.5向上取整
- [x] 1.6 在回合结算区域UI中添加得分回血进度显示（累计值/阈值）

## 2. 移除升级加血机制

- [x] 2.1 在 `game_manager.gd` 的 `_check_and_level_up()` 中移除 `_pending_level_up_hp_bonus += 1` 和每5级的 `_pending_level_up_hp_bonus += 1`
- [x] 2.2 移除 `_apply_level_up_hp_bonus()` 函数及其所有调用点
- [x] 2.3 移除 `var _pending_level_up_hp_bonus: int = 0` 变量
- [x] 2.4 保留每5级 `Current.max_hp += 1` 的逻辑（仅上限成长，不回血）

## 3. 铁胃和死线行者的扣血修正

- [x] 3.1 修改 `_apply_hp_damage()` 函数，在计算原始伤害后应用铁胃减伤：`damage = max(0, original_damage - Current.iron_stomach_reduction)`
- [x] 3.2 在 `_apply_hp_damage()` 中应用死线行者：当 `Current.player_hp <= 2` 且死线行者激活时，`damage = floor(damage / 2)`
- [x] 3.3 在 `iron_stomach_buff.gd` 的 `set_buff()` 中设置 `Current.iron_stomach_reduction = 1`，`clear_buff()` 中恢复为0
- [x] 3.4 在 `deadline_walker_buff.gd` 的 `set_buff()` 中设置 `Current.deadline_walker_active = true`，`clear_buff()` 中恢复为false

## 4. 嗜血本能和逆境翻盘的阈值修正

- [x] 4.1 在回血阈值计算流程中，减去 `blood_thirst` 的阈值降低量（每个-5）
- [x] 4.2 在回血阈值计算流程中，减去 `comeback_king` 的阈值降低量（超过防御值的史莱姆每只-3）
- [x] 4.3 确保 `comeback_king` 的阈值修正不影响基础阈值的上涨计算（上涨基于原始阈值+15，不是修正后的阈值+15）

## 5. 战意高昂的额外回血

- [x] 5.1 在得分回血结算后，检查是否有 `battle_fury` buff激活，计算超出阈值部分的得分，每10分额外回1HP
- [x] 5.2 额外回血也受生机霸主×1.5增幅

## 6. 以战养战的过关回血

- [x] 6.1 在过关结算流程中（`_check_stage_clear()`），检查是否有 `sustain` buff激活，场上每只残余史莱姆回1HP
- [x] 6.2 过关回血也受生机霸主×1.5增幅

## 7. 战场补给的购买回血

- [x] 7.1 在商店购买buff的处理函数中（`_on_buff_shop_button_*_pressed()` 等），购买后检查是否有 `war_supply` buff激活，回1HP
- [x] 7.2 购买回血也受生机霸主×1.5增幅
- [x] 7.3 刷新商店不触发战场补给回血

## 8. 生机家族BUFF配置

- [x] 8.1 创建 `iron_stomach_buff.gd`：set_buff设置减伤标记，process_buff无操作(pre_enemy_turn类型)，clear_buff恢复减伤标记
- [x] 8.2 创建 `blood_thirst_buff.gd`：set_buff创建图标，process_buff无操作(阈值修正在外部流程)，clear_buff无操作
- [x] 8.3 创建 `battle_fury_buff.gd`：set_buff创建图标(requires blood_thirst)，process_buff无操作(额外回血在外部流程)，clear_buff无操作
- [x] 8.4 创建 `comeback_king_buff.gd`：set_buff创建图标，process_buff无操作(阈值修正在外部流程)，clear_buff无操作
- [x] 8.5 创建 `sustain_buff.gd`：set_buff创建图标，process_buff无操作(过关回血在外部流程)，clear_buff无操作
- [x] 8.6 创建 `deadline_walker_buff.gd`：set_buff设置低血减半标记(requires iron_stomach)，process_buff无操作，clear_buff恢复标记
- [x] 8.7 创建 `war_supply_buff.gd`：set_buff创建图标，process_buff无操作(购买回血在外部流程)，clear_buff无操作
- [x] 8.8 创建 `vitality_overlord_buff.gd`：复用现有overlord逻辑模式(swarm_overlord等)，族主×1.5在回血结算流程中实现

## 9. BUFF配置和系统集成

- [x] 9.1 在 `config/buff.json` 中新增8个vitality家族buff定义（含buff_id、family、tags、requires、price等完整元数据）
- [x] 9.2 在 `buff_system.gd` 的 `_is_overlord_registered()` 的 `overlord_map` 中新增 `"vitality": "vitality_overlord"` 映射
- [x] 9.3 在 `game_manager.gd` 的 `_set_buff()` 中确保新buff类型能正确注册到对应的buff时序数组

## 10. 测试与调参

- [ ] 10.1 运行游戏验证：关1得分回血阈值20是否合理（典型前期得分10-25范围）
- [ ] 10.2 验证铁胃减伤在扣血公式中的叠加逻辑正确
- [ ] 10.3 验证死线行者+铁胃的叠加减伤逻辑正确
- [ ] 10.4 验证升级不再加血，5级里程碑max_hp+1仍然生效
- [ ] 10.5 验证生机霸主×1.5增幅在各类回血场景中正确生效
- [ ] 10.6 验证过关清零和阈值重置逻辑正确
- [ ] 10.7 根据实际测试调整起步阈值(20)和涨幅(15)参数
