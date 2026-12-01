## ADDED Requirements

### Requirement: Buff requires declaration
每个 Buff SHALL 在 buff.json 配置中声明 `requires` 字段，值为 buff_id 字符串数组，表示该 Buff 依赖的其他 Buff。未声明的 Buff 默认 `requires` 为空数组（无依赖，始终激活）。

#### Scenario: Buff with requires
- **WHEN** buff.json 中某个 Buff 条目包含 `"requires": ["slime_plus_one"]`
- **THEN** 该 Buff 实例化后 `buff_meta["requires"]` 为 `["slime_plus_one"]`

#### Scenario: Buff without requires
- **WHEN** buff.json 中某个 Buff 条目不包含 `requires` 字段
- **THEN** 该 Buff 实例化后 `buff_meta["requires"]` 为 `[]`

### Requirement: Dependency check on process
当 Buff 的 `requires` 中列出的 buff_id 未在 buff_system 中注册时，该 Buff SHALL 处于"沉睡"状态：`set_buff()` 不执行，`process_buff()` 不执行，不占用计算资源。

#### Scenario: Requires satisfied
- **WHEN** `swarm_heart` 的 requires 为 `["slime_plus_one"]`，且 `slime_plus_one` 已注册在 buff_system 中
- **THEN** `swarm_heart` 正常执行 `set_buff()` 和 `process_buff()`

#### Scenario: Requires not satisfied
- **WHEN** `swarm_heart` 的 requires 为 `["slime_plus_one"]`，但 `slime_plus_one` 未注册
- **THEN** `swarm_heart` 不执行 `set_buff()` 和 `process_buff()`，保持沉睡状态

### Requirement: Dynamic activation
当之前不满足 requires 的 Buff，因新注册了依赖 Buff 而满足条件时，SHALL 在下一次 `do_*_buff()` 调用时自动激活（执行 `set_buff()`）。

#### Scenario: Requires becomes satisfied mid-run
- **WHEN** 玩家先购买了 `swarm_heart`（requires: slime_plus_one），后购买了 `slime_plus_one`
- **THEN** 下一次 `do_pre_enemy_turn_buff()` 时 `swarm_heart` 自动激活并执行 `set_buff()`

### Requirement: Requires check API
buff_system.gd SHALL 提供 `is_requires_satisfied(buff: Buff) -> bool` 方法，检查该 Buff 的所有 requires 是否已在系统中注册。

#### Scenario: Check requires
- **WHEN** 调用 `is_requires_satisfied(buff_instance)` 且该 Buff 的 requires 为 `["slime_plus_one"]`
- **THEN** 若 `slime_plus_one` 已注册返回 `true`，否则返回 `false`

### Requirement: Five cross-family dependency chains
系统 SHALL 定义 5 条跨族依赖链，作为家族之间的纽带：

1. **无尽潮汐**（潮涌×铸币）：swarm_heart requires slime_plus_one; mint_press requires slime_plus_one
2. **虹光折射**（共鸣×连击）：resonance_chain requires color_resonance; rush_strike requires movement_plus_one; dice_harmony requires dice_master; combo_frenzy requires combo_storm
3. **亡命之徒**（绝境×潮涌）：crisis_power requires life_barrier; tide_crusher requires slime_plus_one
4. **金色风暴**（铸币×连击）：golden_touch requires turn_coin_increase; combo_overlord requires 连击系≥4
5. **逆命共鸣**（绝境×共鸣）：crisis_power requires life_barrier; resonance_chain requires color_resonance

#### Scenario: Cross-family dependency activation
- **WHEN** 玩家拥有 color_resonance（共鸣系）和 movement_plus_one（连击系），并购买了 resonance_chain 和 rush_strike
- **THEN** resonance_chain 和 rush_strike 同时激活，形成跨族飞轮