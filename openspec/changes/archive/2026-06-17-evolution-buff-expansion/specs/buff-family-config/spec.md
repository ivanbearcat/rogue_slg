## MODIFIED Requirements

### Requirement: Drop bonus effect value increased

drop_bonus buff SHALL 将效果从"每掉落1个骰子随机1个点数基础分+1"改为"每掉落1个骰子随机1个点数基础分+2"。价格和时序不变。

#### Scenario: One dice dropped with new value
- **WHEN** post_attack时机执行且Current.dropped_dice_count == 1
- **THEN** 随机选择1-6中的一项点数，将对应Current.{n}_score += 2（原为+1）

#### Scenario: Multiple dice dropped with new value
- **WHEN** post_attack时机执行且Current.dropped_dice_count == 3
- **THEN** 执行3次独立的随机+2操作（原为+1），每次独立随机选择点数

#### Scenario: Price unchanged
- **WHEN** 查看config/buff.json中drop_bonus的buff_price
- **THEN** 价格 SHALL 仍为5

### Requirement: Evolution overlord buff effect redefined

evolution_overlord buff SHALL 将效果从"进化系Buff≥4时激活，所有基础分额外+1"改为"进化系Buff≥4时激活，每回合随机一项基础点数分值+1，每回合随机一项骰型倍率+1%"。两种增益均为累积型。

#### Scenario: Overlord activates with less than 4 evolution buffs
- **WHEN** process_buff执行且BuffSystem.get_family_count("evolution") < 4
- **THEN** 不触发任何效果，直接return

#### Scenario: Overlord activates with 4 or more evolution buffs
- **WHEN** process_buff执行且BuffSystem.get_family_count("evolution") >= 4
- **THEN** 随机选择1-6中的一项点数，将对应Current.{n}_score += 1；同时随机选择["duizi", "shunzi", "tongse", "tongdui", "tongshun"]中的一项，将对应Current.{type}_percent += 1，并通过game_manager._update_multiplier_dict()同步dice_multiplier_dict

#### Scenario: Cumulative accumulation across rounds
- **WHEN** 第1回合触发(+1到three_score, +1%到duizi_percent)，第2回合触发(+1到five_score, +1%到tongse_percent)
- **THEN** 所有加成 SHALL 同时保留，不互斥不覆盖

#### Scenario: Overlord does not create UI icon
- **WHEN** set_buff执行
- **THEN** 不创建buff_texture（领主buff只做逻辑注册，与现有overlord一致）
