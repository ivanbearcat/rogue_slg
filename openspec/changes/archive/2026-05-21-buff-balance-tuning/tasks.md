## 1. Buff数值调整 (post_attack buffs)

- [x] 1.1 修改 kill_combo_buff.gd: 将 `0.05` 改为 `0.04` (5%/杀 → 4%/杀)
- [x] 1.2 修改 slime_attack_score_increase_buff.gd: 将 `0.03` 改为 `0.02` (3%/只 → 2%/只)
- [x] 1.3 修改 dice_master_buff.gd: 将 `0.50` 改为 `0.40` (50% → 40%)
- [x] 1.4 修改 coin_attack_score_increase_buff.gd: 将 `0.01` 改为 `0.02` (1%/金 → 2%/金)
- [x] 1.5 修改 attack_power_slime_score_increase_buff.gd: 将 `Current.target_score * 0.15` 改为 `Current.once_total_score * 0.30` (基于攻击得分)
- [x] 1.6 修改 slime_sum_score_increase_buff.gd: 将 `0.0015` 改为 `0.0025` (0.15% → 0.25%)
- [x] 1.7 修改 drop_hunter_buff.gd: 将 `0.15` 改为 `0.20` (15% → 20%)

## 2. Buff价格调整 (buff.json)

- [x] 2.1 涨价: kill_combo buff_price 5→7
- [x] 2.2 涨价: combo_storm buff_price 5→7
- [x] 2.3 涨价: attack_power_slime_score_increase buff_price 5→7
- [x] 2.4 涨价: slime_plus_one buff_price 5→7
- [x] 2.5 涨价: late_bloom buff_price 5→7
- [x] 2.6 涨价: dice_master buff_price 7→9
- [x] 2.7 涨价: slime_attack_score_increase buff_price 7→9
- [x] 2.8 涨价: move_attack_score_increase buff_price 7→9
- [x] 2.9 降价: coin_attack_score_increase buff_price 7→5
- [x] 2.10 降价: iron_wall buff_price 7→5
- [x] 2.11 降价: color_resonance buff_price 7→5
- [x] 2.12 降价: drop_hunter buff_price 5→3
- [x] 2.13 降价: free_refresh_one_times buff_price 5→3

## 3. 防御类调整

- [x] 3.1 修改 life_barrier_buff.gd: 将 `Current.player_hp <= 3` 改为 `Current.player_hp <= 2` (HP≤3 → HP≤2)
- [x] 3.2 修改 fragile_buff.gd: 添加回合数判断，仅在偶数回合(2,4,6,8,10)减少防御，奇数回合不减少

## 4. Debuff数值调整

- [x] 4.1 修改 attack_score_down_buff.gd: 将 `0.2` 改为 `0.15` (-20% → -15%)
- [x] 4.2 修改 current_score_down_buff.gd: 将 `0.03` 改为 `0.02` (-3% → -2%)
- [x] 4.3 修改 score_cap_buff.gd: 将 `0.30` 改为 `0.40` (30% → 40%)
- [x] 4.4 修改 dice_decay_buff.gd: 添加回合数判断，仅在偶数回合(2,4,6,8,10)减少基础分，奇数回合不减少

## 5. 新增解药型Buff

- [x] 5.1 创建 point_guard_buff.gd: 每关随机免疫1种禁用点数debuff，在set_buff时随机选择1-6点，process_buff时检查disabled_points并移除免疫的点
- [x] 5.2 创建 type_guard_buff.gd: 每关随机免疫1种禁用骰型debuff，在set_buff时随机选择骰型，process_buff时检查disabled_types并移除免疫的类型
- [x] 5.3 创建 score_shield_buff.gd: 每回合分数损失减半，需要修改current_score_down_buff.gd、slime_current_score_down_buff.gd、power_current_score_down_buff.gd来检查score_shield是否存在
- [x] 5.4 创建 sturdy_buff.gd: 防御不低于1，需要在defense修改点之后检查并clamp
- [x] 5.5 在 buff.json 中添加4个新buff的配置条目(含buff_id, buff_name, buff_icon, buff_tooltip, buff_res, buff_type, buff_price)
- [x] 5.6 为4个新buff创建图标资源(可暂时使用res://icon.svg占位)

## 6. 集成与验证

- [x] 6.1 验证所有修改后的buff脚本无语法错误(godot_validate_script)
- [x] 6.2 验证buff.json格式正确且所有buff_res路径指向存在的脚本
- [x] 6.3 运行游戏测试: 购买调整后的buff验证价格和效果
- [x] 6.4 运行游戏测试: 触发调整后的debuff验证数值
- [x] 6.5 运行游戏测试: 购买新增的4个解药型buff并验证与对应debuff的交互
- [x] 6.6 检查godot_get_errors确认无运行时错误

## 7. 额外修复（实施中发现的问题）

- [x] 7.1 修复 power_current_score_down_buff.gd 缺少 score_shield 检查（与 current_score_down 和 slime_current_score_down 保持一致）
- [x] 7.2 更新 buff.json 中过时的 tooltip 描述：slime_sum_score_increase 0.15%→0.25%, slime_attack_score_increase 3%→2%, coin_attack_score_increase 1%→2%, attack_power_slime_score_increase 目标分数15%→攻击得分30%, kill_combo 5%→4%, dice_master 50%→40%, drop_hunter 15%→20%, life_barrier HP≤3→HP≤2
