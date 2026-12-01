## 1. 配置文件修改（buff.json价格+tooltip）

- [x] 1.1 更新buff.json中25个buff的buff_price字段（tax_collector→2, free_refresh→2, slime_kill_empower→3, coin_mirror_score→3, max_power_puls_one→3, hero_rush→3, mass_kill_heal→3, triple_round_toll→3, mint_press→3, hunt_pursuit→4, attack_power_slime_score_increase→4, kill_base_score_up→4, drop_bonus→4, drop_multiplier_bonus→4, life_barrier→4, phantom_dash→4, vigor_sprint→4, power_slime_plus_one→4, swarm_tithe→4, coin_storm→4, full_range_slime_double_score→5, swift_streak→5, golden_touch→5, late_bloom→5, rush_strike→5, resonance_chain→9, drop_hunter→4, color_resonance→4, power_attack_score_increase→5, comeback_king→5, blood_fury→5, war_supply→4, sustain→4, evolution_dice_boost→5, evolution_multiplier_boost→5）
- [x] 1.2 更新buff.json中所有数值改动buff的buff_tooltip字段，使其与实际效果一致（resonance_chain: 15%→10%, swarm_heart: 15%→10%, dice_mastery: 30%/60%→20%/40%, curse_burner: 12%→8%, swift_amplify: 5%→6%, slime_kill_empower: 1%→3%, coin_mirror_score描述改为×3, power_attack: 25%→30%, color_resonance: 30%→35%, late_bloom: 25%→30%, rush_strike: 25%→30%, hunt_pursuit: 25%→35%, attack_power_slime: 30%→40%, tide_crusher: 50%→60%, crisis_power: 50%→70%, last_stand: 40%→55%, rainbow_surge描述改为渐进式, chromatic_frenzy正: 20%→30%, chromatic_frenzy负: -10%→-5%, mint_press: ≥4→≥3, coin_storm: 30%→50%, triple_round_toll: +2→+3, golden_touch: 每5→每3, resonance_echo负: -2→-1, comeback_king: HP=1→HP≤2）

## 2. 得分型buff代码修改（倍率调整）

- [x] 2.1 resonance_chain_buff.gd: 将 `0.15` 改为 `0.10`
- [x] 2.2 swarm_heart_buff.gd: 将 `0.15` 改为 `0.10`
- [x] 2.3 dice_mastery_buff.gd: 将 `0.30` 改为 `0.20`，将 `0.60` 改为 `0.40`
- [x] 2.4 curse_burner_buff.gd: 将 `0.12` 改为 `0.08`
- [x] 2.5 swift_amplify_buff.gd: 将 `0.05` 改为 `0.06`
- [x] 2.6 slime_kill_empower_buff.gd: 将 `0.01` 改为 `0.03`
- [x] 2.7 coin_mirror_score_buff.gd: 将 `Current.total_coins` 改为 `Current.total_coins * 3`
- [x] 2.8 power_attack_score_increase_buff.gd: 将 `0.25` 改为 `0.30`
- [x] 2.9 color_resonance_buff.gd: 将 `0.30` 改为 `0.35`
- [x] 2.10 late_bloom_buff.gd: 将 `0.25` 改为 `0.30`
- [x] 2.11 rush_strike_buff.gd: 将 `0.25` 改为 `0.30`
- [x] 2.12 hunt_pursuit_buff.gd: 将 `0.25` 改为 `0.35`
- [x] 2.13 attack_power_slime_score_increase_buff.gd: 将 `0.30` 改为 `0.40`
- [x] 2.14 tide_crusher_buff.gd: 将 `0.50` 改为 `0.60`
- [x] 2.15 crisis_power_buff.gd: 将 `0.50` 改为 `0.70`
- [x] 2.16 last_stand_buff.gd: 将 `0.40` 改为 `0.55`
- [x] 2.17 chromatic_frenzy_buff.gd: 将正收益 `0.20` 改为 `0.30`，将负收益 `-0.10` 改为 `-0.05`

## 3. rainbow_surge渐进式重构

- [x] 3.1 重写rainbow_surge_buff.gd的process_buff方法：统计击杀范围内颜色种类数，每色+10%（即unique_colors.size() × 10%），不再要求4色全齐

## 4. 经济型buff代码修改

- [x] 4.1 mint_press_buff.gd: 将击杀阈值从≥4改为≥3
- [x] 4.2 coin_storm_buff.gd: 将概率从0.3改为0.5
- [x] 4.3 triple_round_toll_buff.gd: 将金币+2改为+3
- [x] 4.4 golden_touch_buff.gd: 在外部流程_on_stage_clear_button_pressed中将每5金改为每3金
- [x] 4.5 comeback_king_buff.gd: 将HP=1条件改为HP≤2

## 5. 负收益buff代码修改

- [x] 5.1 chromatic_frenzy_buff.gd: 已在2.17中处理（-0.10→-0.05）
- [x] 5.2 resonance_echo_buff.gd: 将≤1色时-2金改为-1金

## 6. 测试更新

- [x] 6.1 更新test_swarm_buffs.gd中swarm_heart/slime_kill_empower/attack_power_slime等断言值
- [x] 6.2 更新test_coin_buffs.gd中coin_mirror_score/mint_press/golden_touch等断言值
- [x] 6.3 更新test_resonance_buffs.gd中rainbow_surge/resonance_chain/chromatic_frenzy等断言值
- [x] 6.4 更新test_desperation_buffs.gd中crisis_power/curse_burner/last_stand/scorched_earth等断言值
- [x] 6.5 更新test_vitality_buffs.gd中comeback_king等断言值
- [x] 6.6 更新test_combo_buffs.gd中涉及修改buff的组合测试断言值
- [x] 6.7 运行全部buff测试确认通过
