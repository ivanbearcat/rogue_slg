## ADDED Requirements

### Requirement: Buff价格六档分配
所有可购买buff的价格SHALL按EVP归一化原则重新分配，价格档位从4档(3/5/7/9)扩展为6档(2/3/4/5/7/9)。具体映射如下：

| buff_id | 原价格 | 新价格 |
|---------|--------|--------|
| tax_collector | 3 | 2 |
| free_refresh_one_times | 3 | 2 |
| slime_kill_empower | 7 | 3 |
| coin_mirror_score | 5 | 3 |
| max_power_puls_one | 5 | 3 |
| hero_rush | 5 | 3 |
| mass_kill_heal | 5 | 3 |
| triple_round_toll | 5 | 3 |
| mint_press | 7 | 3 |
| hunt_pursuit | 7 | 4 |
| attack_power_slime_score_increase | 7 | 4 |
| kill_base_score_up | 5 | 4 |
| drop_bonus | 5 | 4 |
| drop_multiplier_bonus | 5 | 4 |
| life_barrier | 5 | 4 |
| phantom_dash | 5 | 4 |
| vigor_sprint | 5 | 4 |
| power_slime_plus_one | 5 | 4 |
| swarm_tithe | 5 | 4 |
| coin_storm | 7 | 4 |
| full_range_slime_double_score | 7 | 5 |
| swift_streak | 7 | 5 |
| golden_touch | 5 | 5 |
| late_bloom | 7 | 5 |
| rush_strike | 7 | 5 |
| resonance_chain | 7 | 9 |

其余buff价格不变（slime_tide=7, swarm_heart=7, slime_explosion=7, curse_burner=7, dice_mastery=9, scorched_earth=7, swift_amplify=7, drop_hunter=4, color_resonance=4, position_master=5, power_attack_score_increase=5, tide_crusher=7, crisis_power=7, last_stand=7, rainbow_surge=5, chromatic_frenzy=5, blood_fury=5, war_supply=4, sustain=4, comeback_king=5, iron_wall=5, iron_stomach=5, score_shield=7, evolution_dice_boost=5, evolution_multiplier_boost=5）。

#### Scenario: 价格更新后商店正确显示
- **WHEN** 玩家打开商店
- **THEN** 每个buff按钮显示的价格SHALL与上表新价格一致

#### Scenario: 折扣仍生效
- **WHEN** 玩家拥有税吏buff且buff_price_discount>0
- **THEN** 商店价格SHALL为max(0, 新价格 - buff_price_discount)
