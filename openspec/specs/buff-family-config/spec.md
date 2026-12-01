## Purpose

定义 buff 家族分类规则与家族级效果契约：封闭的 8 家族集合与单家族归属，以及 drop_bonus、进化霸主等家族相关 buff 的行为契约；家族计数是霸主激活的唯一开关。

## Requirements

### Requirement: Buff family classification

The buff system SHALL support exactly 8 families: swarm, coin, resonance, desperation, vitality, hunt, swift, evolution. The families "slaughter" and "combo" SHALL NOT exist. No buff SHALL belong to more than one family (the family field SHALL be a single string, not a comma-separated list).

#### Scenario: Former slaughter buffs belong to hunt family
- **WHEN** a buff that previously had family "slaughter" is loaded
- **THEN** its family field SHALL be "hunt" and it SHALL contribute to hunt family count for overlord activation

#### Scenario: Former dual-family buff with slaughter updates
- **WHEN** mass_kill_heal (屠戮盛宴) is loaded
- **THEN** its family field SHALL be `"vitality"` (single family) and it SHALL contribute to vitality family count only

#### Scenario: Hunt overlord activation threshold unchanged
- **WHEN** hunt family count reaches 4 or more
- **THEN** hunt overlord SHALL activate with its existing effect (猎杀系得分额外+50%)

#### Scenario: Vitality overlord activation includes mass_kill_heal
- **WHEN** mass_kill_heal is registered and vitality family count reaches 4 or more
- **THEN** vitality overlord SHALL activate with its existing effect (过关时hp+1；若满血则max_hp+1)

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

### Requirement: Evolution overlord effect and icon contract

evolution_overlord buff SHALL 在进化系 Buff ≥4 时激活，效果为每回合随机一项基础点数分值+1、每回合随机一项骰型倍率+1%（两种增益均为累积型）；其 `set_buff()` SHALL 创建自身图标节点并挂入 BUFF 栏（与其他霸主一致：家族色脉冲边框、触发时闪自身）。

#### Scenario: Overlord activates with less than 4 evolution buffs
- **WHEN** process_buff执行且BuffSystem.get_family_count("evolution") < 4
- **THEN** 不触发任何效果，直接return

#### Scenario: Overlord activates with 4 or more evolution buffs
- **WHEN** process_buff执行且BuffSystem.get_family_count("evolution") >= 4
- **THEN** 随机选择1-6中的一项点数，将对应Current.{n}_score += 1；同时随机选择["duizi", "shunzi", "tongse", "tongdui", "tongshun"]中的一项，将对应Current.{type}_percent += 1，并通过game_manager._update_multiplier_dict()同步dice_multiplier_dict

#### Scenario: Cumulative accumulation across rounds
- **WHEN** 第1回合触发(+1到three_score, +1%到duizi_percent)，第2回合触发(+1到five_score, +1%到tongse_percent)
- **THEN** 所有加成 SHALL 同时保留，不互斥不覆盖

#### Scenario: set_buff creates overlord icon
- **WHEN** set_buff执行
- **THEN** 创建 evolution_overlord 自身的图标节点挂入 BUFF 栏（与其他霸主一致：家族色脉冲边框、触发时闪自身）
