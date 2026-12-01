## REMOVED Requirements

### Requirement: Evolution overlord buff effect redefined
**Reason**: 需求内场景"Overlord does not create UI icon"（set_buff 不创建 buff_texture）与新霸主图标契约（霸主拥有并常驻自身图标）直接冲突；行为效果与图标契约合并后以更名方式重组。
**Migration**: 见 ADDED 的 Evolution overlord effect and icon contract（行为场景原样迁移，图标场景改为"set_buff 创建自身图标"）。

## ADDED Requirements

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
