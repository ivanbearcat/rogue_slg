## MODIFIED Requirements

### Requirement: 嗜血战意(blood_fury)效果
嗜血战意buff SHALL 提供单一效果：获得血瓶时溢出分数保留到新阈值条而非清零（accumulated -= effective_threshold）。溢出保留有封顶：当血瓶已满(potion_count >= potion_max)时，accumulated SHALL NOT超过effective_threshold（截断为min(accumulated, effective_threshold)）。不再提供阈值-5效果。

#### Scenario: 溢出保留
- **WHEN** 阈值50，累计值60，拥有blood_fury，血瓶未满
- **THEN** 获得1血瓶，累计值 = 60 - 50 = 10（溢出保留）

#### Scenario: 无blood_fury时溢出丢弃
- **WHEN** 阈值50，累计值60，无blood_fury
- **THEN** 获得1血瓶，累计值 = 0（溢出丢弃）

#### Scenario: 连续获得血瓶时溢出逐步保留
- **WHEN** 阈值50，累计值120，拥有blood_fury，血瓶未满
- **THEN** 第一次：获得血瓶，累计值=120-50=70，阈值变65；第二次（70≥65）：获得血瓶，累计值=70-65=5，阈值变80

#### Scenario: 血瓶已满时累计封顶
- **WHEN** 阈值50，累计值80，拥有blood_fury，potion_count >= potion_max
- **THEN** 累计值截断为min(80, 50) = 50，不再增长

#### Scenario: 血瓶已满时累计未超阈值不截断
- **WHEN** 阈值50，累计值30，拥有blood_fury，potion_count >= potion_max
- **THEN** 累计值保持30（未超过阈值，无需截断）

#### Scenario: 嗜血战意不降低阈值
- **WHEN** 当前阈值为50，拥有1个blood_fury
- **THEN** 有效阈值 = 50（不再-5）

#### Scenario: 多个blood_fury不叠加阈值降低
- **WHEN** 当前阈值为50，拥有2个blood_fury
- **THEN** 有效阈值 = 50（阈值降低效果已删除）

### Requirement: 嗜血战意(blood_fury)数据定义
blood_fury SHALL 在buff.json中定义：buff_id为"blood_fury"，buff_name为"嗜血战意"，family为"vitality"，buff_type为"post_hero_move_buff"，buff_price为7，tags包含["on_turn_end", "hp", "ramping", "aggression", "rare"]。

#### Scenario: buff.json中blood_fury条目正确
- **WHEN** game_manager加载buff.json
- **THEN** 存在buff_id="blood_fury"的条目，family="vitality"，buff_price=7，buff_type="post_hero_move_buff"

## REMOVED Requirements

### Requirement: 嗜血战意阈值-5效果
**Reason**: 嗜血战意简化为单功能buff(仅溢出保留)，删除阈值-5以降低强度。
**Migration**: 删除_apply_score_heal()中blood_fury_count阈值降低逻辑。价格从10降至7匹配新价值。
