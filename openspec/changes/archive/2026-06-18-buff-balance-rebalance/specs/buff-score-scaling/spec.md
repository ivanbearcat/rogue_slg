## MODIFIED Requirements

### Requirement: 得分型buff倍率系数归一化
得分型buff的倍率系数SHALL按EVP归一化到3.0-5.0区间调整。具体修改如下：

| buff_id | 原倍率 | 新倍率 | 修改文件 |
|---------|--------|--------|---------|
| resonance_chain | 叠层×15% | 叠层×10% | resonance_chain_buff.gd |
| swarm_heart | (史莱姆/3)×15% | (史莱姆/3)×10% | swarm_heart_buff.gd |
| dice_mastery | ≥2色+30%, ≥3+60% | ≥2色+20%, ≥3+40% | dice_mastery_buff.gd |
| curse_burner | debuff×12% | debuff×8% | curse_burner_buff.gd |
| swift_amplify | 移动力×5% | 移动力×6% | swift_amplify_buff.gd |
| slime_kill_empower | 击杀×1% | 击杀×3% | slime_kill_empower_buff.gd |
| coin_mirror_score | +金币数 | +金币数×3 | coin_mirror_score_buff.gd |
| power_attack_score_increase | +25% | +30% | power_attack_score_increase_buff.gd |
| color_resonance | +30% | +35% | color_resonance_buff.gd |
| late_bloom | +25% | +30% | late_bloom_buff.gd |
| rush_strike | +25% | +30% | rush_strike_buff.gd |
| hunt_pursuit | +25% | +35% | hunt_pursuit_buff.gd |
| attack_power_slime_score_increase | +30% | +40% | attack_power_slime_score_increase_buff.gd |
| tide_crusher | +50% | +60% | tide_crusher_buff.gd |
| crisis_power | +50% | +70% | crisis_power_buff.gd |
| last_stand | +40% | +55% | last_stand_buff.gd |
| chromatic_frenzy(正) | ≥3色+20% | ≥3色+30% | chromatic_frenzy_buff.gd |

#### Scenario: resonance_chain叠层倍率降低
- **WHEN** resonance_chain_buff process_buff执行且_chain_count=3
- **THEN** 额外得分SHALL为int(once_total_score × 3 × 0.10)

#### Scenario: crisis_power HP低时高分
- **WHEN** crisis_power_buff执行且Current.player_hp ≤ 2
- **THEN** 额外得分SHALL为int(once_total_score × 0.70)

#### Scenario: slime_kill_empower每杀加成提升
- **WHEN** slime_kill_empower_buff执行且击杀数=4
- **THEN** 额外得分SHALL为int(once_total_score × 4 × 0.03)

#### Scenario: coin_mirror_score金币三倍
- **WHEN** coin_mirror_score_buff执行且Current.total_coins=8
- **THEN** 额外得分SHALL为8 × 3 = 24
