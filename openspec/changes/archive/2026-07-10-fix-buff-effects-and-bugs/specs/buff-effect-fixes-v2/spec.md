## ADDED Requirements

### Requirement: 旺盛疾跑 HP 变化时重新判断移动力

`vigor_sprint_buff.gd` SHALL 在每次玩家 HP 变化时重新判断移动力加减，而非仅在 `pre_hero_turn` 时序执行一次。HP 变化事件通过 `EventBus` 的 `hp_changed` 事件通知。vigor_sprint 在 `set_buff()` 中订阅该事件，在 `clear_buff()` 中取消订阅。`process_buff()` 的逻辑保持不变（HP≥80% 时 +1 移动力，否则移除），但由 pre_hero_turn 时序调用和 hp_changed 事件共同触发。

#### Scenario: HP 从高降到低时移除移动力
- **WHEN** 旺盛疾跑已激活且 _move_granted 为 true，玩家 HP 从 85% 降到 70%（如敌人攻击扣血）
- **THEN** hp_changed 事件触发 process_buff()，检测到 HP < 80%，移除 +1 移动力，_move_granted 变为 false

#### Scenario: HP 从低升到高时授予移动力
- **WHEN** 旺盛疾跑已激活且 _move_granted 为 false，玩家 HP 从 70% 升到 85%（如使用血瓶）
- **THEN** hp_changed 事件触发 process_buff()，检测到 HP ≥ 80%，授予 +1 移动力，_move_granted 变为 true

#### Scenario: HP 变化但未跨越80%阈值时不改变移动力
- **WHEN** 旺盛疾跑已激活且 _move_granted 为 true，玩家 HP 从 90% 降到 82%（仍 ≥ 80%）
- **THEN** hp_changed 事件触发 process_buff()，检测到 HP ≥ 80% 且 _move_granted 已为 true，不重复授予

#### Scenario: pre_hero_turn 时序仍正常触发
- **WHEN** 回合开始时 do_pre_hero_turn_buff 执行
- **THEN** vigor_sprint.process_buff() SHALL 照常被调用，保持原有回合开始判定行为

### Requirement: 诅咒焚烧 debuff 检测使用 debuff_container

`curse_burner_buff.gd` SHALL 通过遍历 `game_manager.debuff_container.get_children()` 计数有 `debuff_meta` 元数据的节点来获取 debuff 数量，而非遍历 `Current.public_lock_array` 匹配字符串模式。当 debuff 数量 > 0 时，SHALL 施加 `once_total_score * debuff_count * 0.08` 的额外得分。

#### Scenario: 有3个debuff时触发加分
- **WHEN** curse_burner.process_buff() 执行，debuff_container 中有3个带 debuff_meta 的 debuff 节点
- **THEN** 额外得分 = int(once_total_score * 3 * 0.08)，显示浮动数字，闪烁 buff 图标

#### Scenario: 无debuff时不触发
- **WHEN** curse_burner.process_buff() 执行，debuff_container 中无 debuff 节点
- **THEN** 不施加任何额外得分

#### Scenario: 不依赖 public_lock_array
- **WHEN** curse_burner.process_buff() 执行，public_lock_array 为空但 debuff_container 有2个 debuff
- **THEN** 仍 SHALL 触发加分（debuff_count = 2），因为检测源是 debuff_container 而非 public_lock_array

### Requirement: 战场补给购买buff后获得血瓶

`_apply_war_supply_heal()` SHALL 在商店购买任意 buff 后被调用，若 `war_supply` 已注册且 `potion_count < potion_max`，SHALL 增加 1 个血瓶。若运行时发现链路异常，SHALL 通过日志定位根因并修复。

#### Scenario: 拥有war_supply时购买buff获得血瓶
- **WHEN** 玩家已拥有 war_supply buff（is_buff_registered 返回 true），potion_count 为 1，potion_max 为 3，玩家从商店购买任意 buff
- **THEN** _apply_war_supply_heal() 被调用，potion_count 增加到 2

#### Scenario: 血瓶已满时不增加
- **WHEN** 玩家已拥有 war_supply buff，potion_count 为 3，potion_max 为 3，玩家从商店购买 buff
- **THEN** _apply_war_supply_heal() 被调用，但 potion_count 保持 3（已达上限）

#### Scenario: 未拥有war_supply时不触发
- **WHEN** 玩家未拥有 war_supply buff，从商店购买 buff
- **THEN** _apply_war_supply_heal() 被调用但 is_buff_registered 返回 false，不增加血瓶
