## ADDED Requirements

### Requirement: 连击涌潮(combo_surge)效果
连击涌潮buff SHALL 在post_hero_move时序触发，根据连续得分回合数提供叠层加成：每连续1个得分回合+7%，上限30%（即5+回合封顶）。连续得分回合数通过检查Current.consecutive_score_rounds获取。

#### Scenario: 1回合连续得分
- **WHEN** consecutive_score_rounds = 1，拥有combo_surge
- **THEN** 攻击分倍率 += 7%

#### Scenario: 3回合连续得分
- **WHEN** consecutive_score_rounds = 3，拥有combo_surge
- **THEN** 攻击分倍率 += 21%

#### Scenario: 5+回合连续得分封顶
- **WHEN** consecutive_score_rounds = 6，拥有combo_surge
- **THEN** 攻击分倍率 += 30%（上限）

#### Scenario: 0回合连续得分
- **WHEN** consecutive_score_rounds = 0，拥有combo_surge
- **THEN** 无加成

### Requirement: 连击涌潮(combo_surge)数据定义
combo_surge SHALL 在buff.json中定义：buff_id为"combo_surge"，buff_name为"连击涌潮"，family为"combo"，buff_type为"post_hero_move_buff"，buff_price为8，tags包含["on_turn_end", "combo", "ramping", "aggression", "rare"]。

#### Scenario: buff.json中combo_surge条目正确
- **WHEN** game_manager加载buff.json
- **THEN** 存在buff_id="combo_surge"的条目，family="combo"，buff_price=8，buff_type="post_hero_move_buff"
