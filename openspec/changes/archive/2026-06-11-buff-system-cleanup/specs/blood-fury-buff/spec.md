## ADDED Requirements

### Requirement: 嗜血战意(blood_fury)效果
嗜血战意buff SHALL 同时提供两个效果：(1)血瓶获取阈值永久降低5，(2)获得血瓶时溢出分数保留到新阈值条而非清零。多个blood_fury的阈值降低效果可叠加。此buff合并了原blood_thirst（阈值降低）和battle_fury（溢出保留）的功能，消除硬依赖链。

#### Scenario: 阈值降低
- **WHEN** 当前阈值为50，拥有1个blood_fury
- **THEN** 有效阈值 = 50 - 5 = 45

#### Scenario: 叠加阈值降低
- **WHEN** 当前阈值为50，拥有2个blood_fury
- **THEN** 有效阈值 = 50 - 10 = 40

#### Scenario: 溢出保留
- **WHEN** 阈值35，累计值52，拥有blood_fury
- **THEN** 获得1血瓶，阈值变为50，累计值 = 52 - 35 = 17（溢出保留）

#### Scenario: 无blood_fury时溢出丢弃
- **WHEN** 阈值35，累计值52，无blood_fury
- **THEN** 获得1血瓶，阈值变为50，累计值 = 0（溢出丢弃）

#### Scenario: 连续获得血瓶时溢出逐步保留
- **WHEN** 阈值35，累计值100，拥有blood_fury
- **THEN** 第一次：获得血瓶，累计值=100-35=65，阈值变50；第二次（65≥50）：获得血瓶，累计值=65-50=15，阈值变65

#### Scenario: 阈值最低为1
- **WHEN** 当前阈值为6，拥有2个blood_fury
- **THEN** 有效阈值 = max(1, 6 - 10) = 1

### Requirement: 嗜血战意(blood_fury)数据定义
blood_fury SHALL 在buff.json中定义：buff_id为"blood_fury"，buff_name为"嗜血战意"，family为"vitality"，buff_type为"post_hero_move_buff"，buff_price为10，tags包含["on_turn_end", "hp", "ramping", "aggression", "rare"]。

#### Scenario: buff.json中blood_fury条目正确
- **WHEN** game_manager加载buff.json
- **THEN** 存在buff_id="blood_fury"的条目，family="vitality"，buff_price=10，buff_type="post_hero_move_buff"
