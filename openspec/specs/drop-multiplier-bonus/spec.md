## ADDED Requirements

### Requirement: Drop multiplier bonus buff adds multiplier per dropped dice

掉落倍率buff SHALL 在攻击后(post_attack时机)，每有1个掉落骰子，随机一项骰型倍率+2%。

#### Scenario: One dice dropped
- **WHEN** post_attack时机执行且Current.dropped_dice_count == 1
- **THEN** 随机选择["duizi", "shunzi", "tongse", "tongdui", "tongshun"]中的一项，将对应Current.{type}_percent += 2，并通过game_manager._update_multiplier_dict()同步dice_multiplier_dict，显示buff_pop_effect动画效果

#### Scenario: Multiple dice dropped
- **WHEN** post_attack时机执行且Current.dropped_dice_count == 3
- **THEN** SHALL 执行3次独立的随机+2%倍率操作（每次独立随机选择骰型），每次都显示buff_pop_effect

#### Scenario: No dice dropped
- **WHEN** post_attack时机执行且Current.dropped_dice_count == 0
- **THEN** 不修改任何骰型倍率，不显示动画效果，直接return

#### Scenario: Multiplier dict sync
- **WHEN** 掉落倍率buff触发并修改了某骰型的_percent值
- **THEN** Current.dice_multiplier_dict中所有dice_sum键下对应骰型的值 SHALL 同步更新

### Requirement: Drop multiplier bonus buff configuration

掉落倍率buff SHALL 在config/buff.json中配置如下属性：
- buff_id: "drop_multiplier_bonus"
- buff_name: "掉落倍率"
- buff_type: "post_attack_buff"
- buff_price: 5
- family: "evolution"
- tags: ["on_attack", "movement", "linear", "aggression", "common"]

#### Scenario: Buff loaded from config
- **WHEN** game_manager从config/buff.json加载buff列表
- **THEN** drop_multiplier_bonus条目 SHALL 可被正确解析，family为evolution

### Requirement: Drop multiplier bonus buff UI display

掉落倍率buff SHALL 在set_buff时创建buff_texture图标并注册到game_manager.buff_container，并设置rich_tooltip为格式化的buff信息。

#### Scenario: Buff icon created on purchase
- **WHEN** 玩家购买掉落倍率buff
- **THEN** buff_texture SHALL 添加到buff_container，tooltip SHALL 显示buff名称和效果描述
