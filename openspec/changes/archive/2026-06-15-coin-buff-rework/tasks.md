## 1. 折扣基础设施

- [x] 1.1 在Current/autoload(current.gd)中新增`buff_price_discount: int = 0`属性，带setter触发game_manager按钮状态更新
- [x] 1.2 在game_manager.gd的`_on_buff_shop_button_1_pressed`/`_2`/`_3_pressed`中应用折扣：`实际价格 = max(0, buff_price - Current.buff_price_discount)`，扣减后`Current.buff_price_discount = 0`
- [x] 1.3 在game_manager.gd的`_set_shop_buff()`中更新价格标签显示，考虑折扣后价格
- [x] 1.4 在Current.gd的`total_coins` setter中更新3个buff按钮的金币不足判断逻辑，使用折扣后价格

## 2. turn_coin_increase 改造

- [x] 2.1 修改`scripts/buff/turn_coin_increase_buff.gd`的`process_buff`：加`if Current.count_round % 3 == 0:`判断，满足时`Current.total_coins += 2`
- [x] 2.2 更新`config/buff.json`中turn_coin_increase的`buff_tooltip`为"3的倍数回合+2金币"

## 3. coin_attack_score_increase 改造

- [x] 3.1 修改`scripts/buff/coin_attack_score_increase_buff.gd`的`process_buff`：改为`Current.total_score += Current.total_coins`
- [x] 3.2 更新`config/buff.json`中coin_attack_score_increase的`buff_type`从`post_attack_buff`改为`pre_enemy_turn_buff`，`buff_tooltip`更新为"每回合获得金币数量的分数"

## 4. mint_press 改造

- [x] 4.1 修改`scripts/buff/mint_press_buff.gd`的`process_buff`：改为`if Current.slime_die_sum >= 4:`判断，满足时`Current.total_coins += 2`
- [x] 4.2 更新`config/buff.json`中mint_press的`buff_tooltip`为"单次击杀史莱姆≥4时，金币+2"

## 5. golden_touch 改造

- [x] 5.1 修改`scripts/buff/golden_touch_buff.gd`：`process_buff`改为pass，添加注释说明效果在外部流程`_on_stage_clear_button_pressed`中执行
- [x] 5.2 在game_manager.gd的`_on_stage_clear_button_pressed`中（`Current.total_coins += Current.count_add_coins`之后）添加golden_touch检查：`if BuffSystem.is_buff_registered("golden_touch"): Current.total_coins += int(Current.total_coins / 5)`
- [x] 5.3 更新`config/buff.json`中golden_touch的`buff_tooltip`为"关卡结束时，每有5个金币，金币+1"

## 6. coin_storm 改造

- [x] 6.1 修改`scripts/buff/coin_storm_buff.gd`的`process_buff`：改为`if randf() < 0.3: Current.total_coins += 2`
- [x] 6.2 更新`config/buff.json`中coin_storm的`buff_tooltip`为"每回合30%概率获得2金币"

## 7. tax_collector 改造

- [x] 7.1 修改`scripts/buff/tax_collector_buff.gd`的`set_buff`：添加`Current.buff_price_discount += 1`；`process_buff`改为pass（不再是攻击加成）
- [x] 7.2 修改`scripts/buff/tax_collector_buff.gd`的`clear_buff`：添加`Current.buff_price_discount = max(0, Current.buff_price_discount - 1)`（清理时回退折扣）
- [x] 7.3 更新`config/buff.json`中tax_collector：`buff_price`改为3，`buff_tooltip`改为"接下来购买buff的价格-1"，family保持""不变

## 8. gold_empire 改造

- [x] 8.1 修改`scripts/buff/gold_empire_buff.gd`的`process_buff`：改为计算`bonus = roundi(Current.once_total_score * (Current.total_coins / 5) * 0.10)`，coin系≥4时`Current.total_score += bonus`，移除金币+2逻辑
- [x] 8.2 更新`config/buff.json`中gold_empire的`buff_tooltip`为"coin系≥4时激活，每有5个金币，击杀获得10%的得分加成"

## 9. 测试更新

- [x] 9.1 更新`test/scripts/buff/test_coin_buffs.gd`：为7个buff添加/修改测试用例以匹配新效果
- [x] 9.2 运行buff测试套件确认所有测试通过
