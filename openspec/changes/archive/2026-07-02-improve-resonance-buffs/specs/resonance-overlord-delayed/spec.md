## ADDED Requirements

### Requirement: resonance_overlord 永久叠层累加
`resonance_overlord` SHALL 在每次共鸣系 buff 的 `process_buff()` 产生正向得分贡献时，将 `BuffSystem.resonance_ramp` 增加 0.01。"正向得分贡献"定义为该 buff 执行前后 `Current.total_score` 的增量 > 0。`resonance_ramp` SHALL 无上限累加，SHALL NOT 在 `clear_stage_buff()` 或 `clear_elite_buff()` 时重置（永久跨关卡保留）。

#### Scenario: 正向贡献累加 ramp
- **WHEN** 某共鸣系 buff 的 `process_buff()` 使 `Current.total_score` 增加 50
- **THEN** `BuffSystem.resonance_ramp` SHALL 增加 0.01

#### Scenario: 无贡献不累加
- **WHEN** 某共鸣系 buff 的 `process_buff()` 未改变 `Current.total_score`（增量为 0）
- **THEN** `BuffSystem.resonance_ramp` SHALL NOT 增加

#### Scenario: 负贡献不累加
- **WHEN** 某共鸣系 buff 的 `process_buff()` 使 `Current.total_score` 减少（如 chromatic_frenzy 的 -5%）
- **THEN** `BuffSystem.resonance_ramp` SHALL NOT 增加

#### Scenario: ramp 无上限
- **WHEN** 累计 100 次正向贡献
- **THEN** `BuffSystem.resonance_ramp` SHALL 为 1.00

#### Scenario: ramp 跨关卡保留
- **WHEN** 关卡结束调用 `clear_stage_buff()`
- **THEN** `BuffSystem.resonance_ramp` SHALL 保持当前值，SHALL NOT 重置为 0.0

### Requirement: resonance_overlord 延迟至下次攻击应用叠层效益
`resonance_overlord` 的 `process_buff()` SHALL 在 post_attack 时序执行，以 `roundi(Current.once_total_score × BuffSystem.resonance_ramp)` 计算额外得分并加到 `Current.total_score`。该效益作用于"本次"攻击的 `once_total_score`（即上一次累加 ramp 后、本次攻击结算时应用）。

#### Scenario: 应用 ramp 加分
- **WHEN** `BuffSystem.resonance_ramp` 为 0.05，`Current.once_total_score` 为 1000
- **THEN** `resonance_overlord` SHALL 加 `roundi(1000 × 0.05) = 50` 到 `Current.total_score`

#### Scenario: ramp 为 0 时不加分
- **WHEN** `BuffSystem.resonance_ramp` 为 0.0
- **THEN** `resonance_overlord` SHALL NOT 修改 `Current.total_score`

#### Scenario: 显示飘字反馈
- **WHEN** `resonance_overlord` 产生正向加分
- **THEN** SHALL 通过 `EffectManager.float_number_effect` 显示加分数值

### Requirement: resonance_overlord 不再依赖 ≥4 门槛与每关 +5% 逻辑
`resonance_overlord` SHALL 移除原有的"共鸣系 buff ≥4 才激活"门槛与"每关 ramp +5% 上限 50%"逻辑。ramp 的累加仅由"正向贡献 +0.01"驱动。`resonance_overlord` 仍通过 `auto_activate` 机制自动注册。

#### Scenario: 不足 4 个共鸣 buff 时仍累加与应用
- **WHEN** 仅有 1 个共鸣系 buff 触发正向贡献，`resonance_ramp` 为 0.0
- **THEN** 该 buff 贡献后 `resonance_ramp` SHALL 变为 0.01
- **AND** 下次攻击时 `resonance_overlord` SHALL 应用 `roundi(once × 0.01)` 加分（若 overlord 已注册）

#### Scenario: 移除 ramp 上限
- **WHEN** `resonance_ramp` 达到 0.50 后仍有正向贡献
- **THEN** `resonance_ramp` SHALL 继续累加（如变 0.51），SHALL NOT 被限制在 0.50
