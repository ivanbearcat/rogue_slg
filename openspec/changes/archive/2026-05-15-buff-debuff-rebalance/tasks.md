## 1. 删除废弃文件和配置

- [x] 1.1 删除 attack_over_four_buff.gd, attack_over_five_buff.gd, attack_over_six_buff.gd
- [x] 1.2 删除 attack_coin_slime_score_increase_buff.gd
- [x] 1.3 删除 move_current_score_increase_buff.gd
- [x] 1.4 删除 move_current_score_down_buff.gd
- [x] 1.5 删除 disable_none_buff.gd, no_attack_buff.gd
- [x] 1.6 删除 green/red/blue/yellow_slime_probability_increase_buff.gd (4个文件)
- [x] 1.7 删除 one~six_point_probability_increase_buff.gd (6个文件)
- [x] 1.8 从 buff.json 中移除对应条目: attack_over_four, attack_over_five, attack_over_six, attack_coin_slime_score_increase, move_current_score_increase, green/red/blue/yellow_slime_probability_increase, one~six_point_probability_increase
- [x] 1.9 从 debuff.json 中移除 move_current_score_down 条目

## 2. 修改现有buff数值

- [x] 2.1 修改 slime_attack_score_increase_buff.gd: 0.02 → 0.03
- [x] 2.2 修改 attack_power_slime_score_increase_buff.gd: 0.10 → 0.15
- [x] 2.3 修改 power_attack_score_increase_buff.gd: 0.20 → 0.25
- [x] 2.4 修改 full_range_slime_double_score_buff.gd: 0.50 → 0.40
- [x] 2.5 修改 slime_sum_score_increase_buff.gd: 0.001 → 0.0015
- [x] 2.6 修改 slime_base_score_increase_buff.gd: 改为击杀特化（遍历scored_dice_info，被杀骰子点数基础分+1）
- [x] 2.7 修改 slime_percent_score_increase_buff.gd: 改为颜色对应骰型+2%（red→tongdui, yellow→shunzi, green→tongse, blue→tongshun）
- [x] 2.8 修改 buff.json 中对应条目的 tooltip 文本

## 3. 修改现有debuff数值

- [x] 3.1 修改 current_score_down_buff.gd: 0.05 → 0.03
- [x] 3.2 修改 slime_current_score_down_buff.gd: 从每史莱姆-1分改为每史莱姆-0.5%当前分

## 4. 新增全局状态变量

- [x] 4.1 在 current.gd 中添加 last_turn_attacked, dice_type_count, dropped_dice_count, scored_dice_info 变量
- [x] 4.2 在 skill_system.gd 的 skill_attack() 中设置 dice_type_count, scored_dice_info, last_turn_attacked
- [x] 4.3 在 game_manager.gd 的 _on_turn_button_pressed() 中重置 last_turn_attacked = false（跳过回合断连击）

## 5. 新增buff: 击杀连击 (kill_combo)

- [x] 5.1 创建 scripts/buff/kill_combo_buff.gd: post_attack_buff, 每杀1个+5%
- [x] 5.2 在 buff.json 中添加 kill_combo 条目 (price: 5, icon: icon.svg)

## 6. 新增buff: 骰型大师 (dice_master)

- [x] 6.1 创建 scripts/buff/dice_master_buff.gd: post_attack_buff, 检查骰型数量≥2则+50%
- [x] 6.2 在 buff.json 中添加 dice_master 条目 (price: 7, icon: icon.svg)

## 7. 新增buff: 掉落猎手 (drop_hunter)

- [x] 7.1 创建 scripts/buff/drop_hunter_buff.gd: post_attack_buff, 掉落格子有骰时+15%
- [x] 7.2 在 buff.json 中添加 drop_hunter 条目 (price: 5, icon: icon.svg)

## 8. 新增buff: 连击风暴 (combo_storm)

- [x] 8.1 创建 scripts/buff/combo_storm_buff.gd: post_attack_buff, last_turn_attacked为true时+20%
- [x] 8.2 在 buff.json 中添加 combo_storm 条目 (price: 5, icon: icon.svg)

## 9. 新增buff: 同色共鸣 (color_resonance)

- [x] 9.1 创建 scripts/buff/color_resonance_buff.gd: post_attack_buff, 攻击范围全同色+30%
- [x] 9.2 在 buff.json 中添加 color_resonance 条目 (price: 7, icon: icon.svg)

## 10. 新增buff: 残血收割 (late_bloom)

- [x] 10.1 创建 scripts/buff/late_bloom_buff.gd: post_attack_buff, count_round≥7时+25%
- [x] 10.2 在 buff.json 中添加 late_bloom 条目 (price: 5, icon: icon.svg)

## 11. 新增buff: 走位大师 (position_master)

- [x] 11.1 创建 scripts/buff/position_master_buff.gd: post_attack_buff, 攻击范围内每覆盖1个史莱姆+3%
- [x] 11.2 在 buff.json 中添加 position_master 条目 (price: 5, icon: icon.svg)

## 12. 新增buff: 掉落奖励 (drop_bonus)

- [x] 12.1 创建 scripts/buff/drop_bonus_buff.gd: post_attack_buff, 每掉落1个骰子随机+1基础分
- [x] 12.2 在 buff.json 中添加 drop_bonus 条目 (price: 5, icon: icon.svg)

## 13. 新增buff: 金币共鸣 (coin_resonance)

- [x] 13.1 创建 scripts/buff/coin_resonance_buff.gd: post_attack_buff, 每存活1个金币史莱姆+3%
- [x] 13.2 在 buff.json 中添加 coin_resonance 条目 (price: 5, icon: icon.svg)

## 14. 新增buff: 颜色锁定 (4色)

- [x] 14.1 创建 scripts/buff/color_lock_buff.gd: pre_enemy_turn_buff, 保证场上≥1个对应颜色史莱姆
- [x] 14.2 在 buff.json 中添加 green_lock, red_lock, blue_lock, yellow_lock 条目 (price: 5, icon: icon.svg)

## 15. 新增buff: 点数锁定 (6点)

- [x] 15.1 创建 scripts/buff/point_lock_buff.gd: pre_enemy_turn_buff, 保证场上≥1个对应点数史莱姆
- [x] 15.2 在 buff.json 中添加 one_lock~six_lock 条目 (price: 3, icon: icon.svg)

## 16. 新增debuff: 禁用掉落格子 (no_drop_slot)

- [x] 16.1 创建 scripts/buff/no_drop_slot_buff.gd: pre_hero_turn_buff, 禁用掉落格子
- [x] 16.2 在 debuff.json 中添加 no_drop_slot 条目 (icon: icon.svg)

## 17. 新增debuff: 得分上限 (score_cap)

- [x] 17.1 创建 scripts/buff/score_cap_buff.gd: post_attack_buff, 单次攻击不超过目标分30%
- [x] 17.2 在 debuff.json 中添加 score_cap 条目 (icon: icon.svg)

## 18. 新增debuff: 颜色混乱 (color_chaos)

- [x] 18.1 创建 scripts/buff/color_chaos_buff.gd: pre_enemy_turn_buff, 随机1色权重×2另1色=0
- [x] 18.2 在 debuff.json 中添加 color_chaos 条目 (icon: icon.svg)

## 19. 新增debuff: 骰子衰退 (dice_decay)

- [x] 19.1 创建 scripts/buff/dice_decay_buff.gd: pre_enemy_turn_buff, 所有点数基础分-1(最低1)
- [x] 19.2 在 debuff.json 中添加 dice_decay 条目 (icon: icon.svg)

## 20. 新增debuff: 掉落惩罚 (drop_penalty)

- [x] 20.1 创建 scripts/buff/drop_penalty_buff.gd: post_attack_buff, 每掉落1个骰子当前分-3%
- [x] 20.2 在 debuff.json 中添加 drop_penalty 条目 (icon: icon.svg)

## 21. 集成修改

- [x] 21.1 修改 skill_system.gd: skill_attack()中设置 dice_type_count 和 scored_dice_info
- [x] 21.2 修改 skill_system.gd: skill_attack()中设置 dropped_dice_count 和 last_turn_attacked
- [x] 21.3 修改 skill_system.gd: _process_dropped_dice()中检查no_drop_slot debuff，如果存在则跳过掉落选择直接丢弃
- [x] 21.4 验证所有新增buff/debuff在游戏中正确触发和显示