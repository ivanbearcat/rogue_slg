## 1. 清理 movement_plus_one

- [x] 1.1 从 config/buff.json 删除 movement_plus_one 条目
- [x] 1.2 删除 scripts/buff/movement_plus_one_buff.gd
- [x] 1.3 删除 scripts/buff/movement_plus_one_buff.gd.uid
- [x] 1.4 从 test/scripts/buff/test_combo_buffs.gd 删除 test_movement_plus_one_buff 函数及相关代码
- [x] 1.5 全局搜索 "movement_plus_one" 确认无残留引用

## 2. 新增 evolution_dice_boost（进化骰力）

- [x] 2.1 在 config/buff.json 新增 evolution_dice_boost 条目（buff_id, buff_name, buff_type=pre_hero_turn_buff, buff_price=7, family=evolution, tags含rare）
- [x] 2.2 创建 scripts/buff/evolution_dice_boost_buff.gd：set_buff创建UI图标，process_buff实现30%概率randi_range(1,6)随机基础分+3累积，clear_buff为空
- [x] 2.3 验证脚本：30%触发时修改Current.{n}_score += 3并显示buff_pop_effect，未触发时直接return

## 3. 新增 evolution_multiplier_boost（进化倍率）

- [x] 3.1 在 config/buff.json 新增 evolution_multiplier_boost 条目（buff_id, buff_name, buff_type=pre_hero_turn_buff, buff_price=7, family=evolution, tags含rare）
- [x] 3.2 创建 scripts/buff/evolution_multiplier_boost_buff.gd：set_buff创建UI图标，process_buff实现30%概率随机骰型倍率+3%累积，需调用game_manager._update_multiplier_dict()同步
- [x] 3.3 验证脚本：30%触发时随机选["duizi","shunzi","tongse","tongdui","tongshun"]之一，Current.{type}_percent += 3并同步dice_multiplier_dict，显示buff_pop_effect

## 4. 新增 drop_multiplier_bonus（掉落倍率）

- [x] 4.1 在 config/buff.json 新增 drop_multiplier_bonus 条目（buff_id, buff_name, buff_type=post_attack_buff, buff_price=5, family=evolution, tags含common）
- [x] 4.2 创建 scripts/buff/drop_multiplier_bonus_buff.gd：set_buff创建UI图标，process_buff按Current.dropped_dice_count循环，每次随机骰型+2%并同步dice_multiplier_dict
- [x] 4.3 验证脚本：dropped_dice_count=0时直接return，>0时循环独立随机+2%倍率

## 5. 修改 drop_bonus（+1→+2）

- [x] 5.1 修改 scripts/buff/drop_bonus_buff.gd：将每个match分支的 Current.{n}_score += 1 改为 += 2
- [x] 5.2 更新 config/buff.json 中 drop_bonus 的 buff_tooltip 描述从"+1"改为"+2"

## 6. 修改 evolution_overlord

- [x] 6.1 重写 scripts/buff/evolution_overlord_buff.gd 的 process_buff：≥4进化系时，随机基础分+1（randi_range(1,6)+match）+ 随机倍率+1%（随机骰型+1%并同步dice_multiplier_dict）
- [x] 6.2 更新 config/buff.json 中 evolution_overlord 的 buff_tooltip 描述
- [x] 6.3 验证：family_count < 4时不触发，≥4时双重随机累积生效

## 7. 验证与测试

- [x] 7.1 运行游戏验证所有新增/修改buff在商店中正确显示
- [x] 7.2 验证evolution_dice_boost和evolution_multiplier_boost的30%概率触发和累积效果
- [x] 7.3 验证drop_multiplier_bonus按掉落数量正确循环
- [x] 7.4 验证drop_bonus效果为+2
- [x] 7.5 验证evolution_overlord双重随机累积效果
- [x] 7.6 确认movement_plus_one已完全移除且游戏正常运行
