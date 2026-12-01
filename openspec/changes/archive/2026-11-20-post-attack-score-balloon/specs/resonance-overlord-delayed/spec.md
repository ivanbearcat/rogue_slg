## MODIFIED Requirements

### Requirement: resonance_overlord 永久叠层累加

`resonance_overlord` SHALL 在每次共鸣系 buff 的 `process_buff()` 申报正向得分贡献时，给 `BuffSystem.resonance_ramp` 增加 0.01。"正向得分贡献"定义为该 buff 通过得分贡献申报机制提交的有符号增量为正（> 0）。`resonance_ramp` SHALL 无上限累加，SHALL NOT 在 `clear_stage_buff()` 或 `clear_elite_buff()` 时重置（永久跨关卡保留）。

#### Scenario: 正向贡献累加 ramp

- **WHEN** 某共鸣系 buff 在 `process_buff()` 中申报 +50 得分贡献
- **THEN** `BuffSystem.resonance_ramp` SHALL 增加 0.01

#### Scenario: 无贡献不累加

- **WHEN** 某共鸣系 buff 在 `process_buff()` 中未申报得分贡献
- **THEN** `BuffSystem.resonance_ramp` SHALL NOT 增加

#### Scenario: 负贡献不累加

- **WHEN** 某共鸣系 buff 在 `process_buff()` 中申报负向得分贡献（如 chromatic_frenzy 的减分效果）
- **THEN** `BuffSystem.resonance_ramp` SHALL NOT 增加

#### Scenario: ramp 无上�?- **WHEN** 累计 100 次正向贡�?- **THEN** `BuffSystem.resonance_ramp` SHALL �?1.00

- **WHEN** 累计 100 次正向贡献
- **THEN** `BuffSystem.resonance_ramp` SHALL 达到 1.00

#### Scenario: ramp 跨关卡保�?- **WHEN** 关卡结束调用 `clear_stage_buff()`

- **WHEN** 关卡结束调用 `clear_stage_buff()`
- **THEN** `BuffSystem.resonance_ramp` SHALL 保持当前值，SHALL NOT 重置为 0.0

### Requirement: resonance_overlord 延迟至下次攻击应用叠层效果

`resonance_overlord` 的 `process_buff()` SHALL 在 post_attack 时序执行，以 `roundi(Current.once_total_score × BuffSystem.resonance_ramp)` 计算额外得分并通过得分贡献申报写入得分状态。该效益作用于本次攻击的 `once_total_score`（即上一次累积 ramp 后、本次攻击结算时应用）。其加分呈现 SHALL 由攻击后得分汇总气球的 token 流承载（见 post-attack-score-balloon 规格），SHALL NOT 自行弹出得分飘字。

#### Scenario: 应用 ramp 加分

- **WHEN** `BuffSystem.resonance_ramp` 为 0.05，`Current.once_total_score` 为 1000
- **THEN** `resonance_overlord` SHALL 申报 `roundi(1000 × 0.05) = 50` 的得分贡献

#### Scenario: ramp �?0 时不加分

- **WHEN** `BuffSystem.resonance_ramp` 为 0.0
- **THEN** `resonance_overlord` SHALL NOT 修改得分状态

#### Scenario: 显示飘字反馈

- **WHEN** `resonance_overlord` 产生正向加分
- **THEN** 该加分通过得分贡献申报进入 token 流随气球呈现，不弹出独立飘字

## RENAMED Requirements

- FROM: ### Requirement: resonance_overlord 延迟至下次攻击应用叠层效�?`resonance_overlord` �?`process_buff()` SHALL �?post_attack 时序执行，以 `roundi(Current.once_total_score × BuffSystem.resonance_ramp)` 计算额外得分并加�?`Current.total_score`。该效益作用�?本次"攻击�?`once_total_score`（即上一次累�?ramp 后、本次攻击结算时应用）�?
- TO: ### Requirement: resonance_overlord 延迟至下次攻击应用叠层效果
