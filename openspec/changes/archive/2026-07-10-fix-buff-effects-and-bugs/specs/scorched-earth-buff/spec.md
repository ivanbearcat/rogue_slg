## ADDED Requirements

### Requirement: 破釜沉舟得分加成时闪烁 buff 图标

破釜沉舟的得分加成（在 `skill_system.gd` 的 `scorched_earth_bonus` 代码块中触发） SHALL 在施加额外得分时，同时触发破釜沉舟 buff 图标的闪烁效果（通过 `EffectManager.buff_pop_effect(buff_texture)`）。buff 实例 SHALL 通过 `BuffSystem.get_buff_instance("scorched_earth")` 获取。

#### Scenario: 加分时触发 buff 图标闪烁
- **WHEN** 玩家本回合有 scorched_earth_bonus > 0（pre_hero_turn 时已扣血激活），且本次攻击 once_total_score > 0
- **THEN** skill_system.gd 计算 se_add_num 后，SHALL 获取 scorched_earth buff 实例并调用 EffectManager.buff_pop_effect(buff.buff_texture)
- **AND** buff 图标 SHALL 闪烁，与扣血时的闪烁行为一致

#### Scenario: 加分为0时不闪烁
- **WHEN** 玩家本回合有 scorched_earth_bonus > 0 但 once_total_score == 0（空攻）
- **THEN** se_add_num 为 0，SHALL NOT 触发 buff 图标闪烁（无加分可闪烁）

#### Scenario: scorched_earth 未注册时不报错
- **WHEN** scorched_earth_bonus > 0 但 BuffSystem.get_buff_instance("scorched_earth") 返回 null（理论上不应发生）
- **THEN** SHALL 跳过 buff_pop_effect 调用，不报错，加分逻辑正常执行
