## ADDED Requirements

### Requirement: Evolution multiplier boost buff triggers probability-based multiplier increase

进化倍率buff SHALL 在每回合英雄回合开始时(pre_hero_turn时机)，以30%概率触发随机一项骰型倍率+3%的效果。触发后的倍率增加 SHALL 为累积型（永久保留，不随回合结束消失）。

#### Scenario: Probability triggers successfully
- **WHEN** pre_hero_turn时机执行且randf() < 0.3
- **THEN** 随机选择["duizi", "shunzi", "tongse", "tongdui", "tongshun"]中的一项，将对应Current.{type}_percent += 3，并通过game_manager._update_multiplier_dict()同步dice_multiplier_dict，显示buff_pop_effect动画效果

#### Scenario: Probability does not trigger
- **WHEN** pre_hero_turn时机执行且randf() >= 0.3
- **THEN** 不修改任何骰型倍率，不显示动画效果

#### Scenario: Cumulative accumulation across rounds
- **WHEN** 第2回合触发(如duizi_percent+3)，第5回合再次触发(如tongse_percent+3)
- **THEN** duizi_percent和tongse_percent的+3 SHALL 同时保留，不互斥不覆盖

#### Scenario: Multiplier dict sync
- **WHEN** 进化倍率buff触发并修改了某骰型的_percent值
- **THEN** Current.dice_multiplier_dict中所有dice_sum键下对应骰型的值 SHALL 同步更新

### Requirement: Evolution multiplier boost buff configuration

进化倍率buff SHALL 在config/buff.json中配置如下属性：
- buff_id: "evolution_multiplier_boost"
- buff_name: "进化倍率"
- buff_type: "pre_hero_turn_buff"
- buff_price: 7
- family: "evolution"
- tags: ["on_spawn", "slime_count", "linear", "aggression", "rare"]

#### Scenario: Buff loaded from config
- **WHEN** game_manager从config/buff.json加载buff列表
- **THEN** evolution_multiplier_boost条目 SHALL 可被正确解析，family为evolution，tags包含aggression和rare

### Requirement: Evolution multiplier boost buff UI display

进化倍率buff SHALL 在set_buff时创建buff_texture图标并注册到game_manager.buff_container，并设置rich_tooltip为格式化的buff信息。

#### Scenario: Buff icon created on purchase
- **WHEN** 玩家购买进化倍率buff
- **THEN** buff_texture SHALL 添加到buff_container，tooltip SHALL 显示buff名称和效果描述
