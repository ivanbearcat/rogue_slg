## ADDED Requirements

### Requirement: Evolution dice boost buff triggers probability-based base score increase

进化骰力buff SHALL 在每回合英雄回合开始时(pre_hero_turn时机)，以30%概率触发随机一项基础点数分值+3的效果。触发后的分值增加 SHALL 为累积型（永久保留，不随回合结束消失）。

#### Scenario: Probability triggers successfully
- **WHEN** pre_hero_turn时机执行且randf() < 0.3
- **THEN** 随机选择1-6中的一项点数，将对应Current.{n}_score += 3，并显示buff_pop_effect动画效果

#### Scenario: Probability does not trigger
- **WHEN** pre_hero_turn时机执行且randf() >= 0.3
- **THEN** 不修改任何基础分值，不显示动画效果

#### Scenario: Cumulative accumulation across rounds
- **WHEN** 第1回合触发(如+3到three_score)，第3回合再次触发(如+3到five_score)
- **THEN** three_score和five_score的+3 SHALL 同时保留，不互斥不覆盖

### Requirement: Evolution dice boost buff configuration

进化骰力buff SHALL 在config/buff.json中配置如下属性：
- buff_id: "evolution_dice_boost"
- buff_name: "进化骰力"
- buff_type: "pre_hero_turn_buff"
- buff_price: 7
- family: "evolution"
- tags: ["on_spawn", "slime_count", "linear", "aggression", "rare"]

#### Scenario: Buff loaded from config
- **WHEN** game_manager从config/buff.json加载buff列表
- **THEN** evolution_dice_boost条目 SHALL 可被正确解析，family为evolution，tags包含aggression和rare

### Requirement: Evolution dice boost buff UI display

进化骰力buff SHALL 在set_buff时创建buff_texture图标并注册到game_manager.buff_container，并设置rich_tooltip为格式化的buff信息。

#### Scenario: Buff icon created on purchase
- **WHEN** 玩家购买进化骰力buff
- **THEN** buff_texture SHALL 添加到buff_container，tooltip SHALL 显示buff名称和效果描述
