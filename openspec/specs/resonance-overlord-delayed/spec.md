## Purpose

�����������õ����ۼӻ���
## Requirements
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

#### Scenario: ramp 无上限

- **WHEN** 累计 100 次正向贡献
- **THEN** `BuffSystem.resonance_ramp` SHALL 达到 1.00

#### Scenario: ramp 跨关卡保持

- **WHEN** 关卡结束调用 `clear_stage_buff()`
- **THEN** `BuffSystem.resonance_ramp` SHALL 保持当前值，SHALL NOT 重置为 0.0

### Requirement: resonance_overlord 延迟至下次攻击应用叠层效果

`resonance_overlord` 的 `process_buff()` SHALL 在 post_attack 时序执行，以 `roundi(Current.once_total_score × BuffSystem.resonance_ramp)` 计算额外得分并通过得分贡献申报写入得分状态。该效益作用于本次攻击的 `once_total_score`（即上一次累积 ramp 后、本次攻击结算时应用）。其加分呈现 SHALL 由攻击后得分汇总气球的 token 流承载（见 post-attack-score-balloon 规格），SHALL NOT 自行弹出得分飘字。

#### Scenario: 应用 ramp 加分

- **WHEN** `BuffSystem.resonance_ramp` 为 0.05，`Current.once_total_score` 为 1000
- **THEN** `resonance_overlord` SHALL 申报 `roundi(1000 × 0.05) = 50` 的得分贡献

#### Scenario: ramp 为 0 时不加分

- **WHEN** `BuffSystem.resonance_ramp` 为 0.0
- **THEN** `resonance_overlord` SHALL NOT 修改得分状态

#### Scenario: 显示飘字反馈

- **WHEN** `resonance_overlord` 产生正向加分
- **THEN** 该加分通过得分贡献申报进入 token 流随气球呈现，不弹出独立飘字

### Requirement: resonance_overlord 不再依赖 �? 门槛与每�?+5% 逻辑
`resonance_overlord` SHALL 移除原有�?共鸣�?buff �? 才激�?门槛�?每关 ramp +5% 上限 50%"逻辑。ramp 的累加仅�?正向贡献 +0.01"驱动。`resonance_overlord` 仍通过 `auto_activate` 机制自动注册�?
#### Scenario: 不足 4 个共�?buff 时仍累加与应�?- **WHEN** 仅有 1 个共鸣系 buff 触发正向贡献，`resonance_ramp` �?0.0
- **THEN** �?buff 贡献�?`resonance_ramp` SHALL 变为 0.01
- **AND** 下次攻击�?`resonance_overlord` SHALL 应用 `roundi(once × 0.01)` 加分（若 overlord 已注册）

#### Scenario: 移除 ramp 上限
- **WHEN** `resonance_ramp` 达到 0.50 后仍有正向贡�?- **THEN** `resonance_ramp` SHALL 继续累加（如�?0.51），SHALL NOT 被限制在 0.50

### Requirement: resonance_ramp displayed in all resonance family buff tooltips
`TooltipFormatter.format_buff()` SHALL 在格式化任何 `family == "resonance"` �?buff 时，当共鸣霸主已激活（`BuffSystem.get_family_count("resonance") >= 4`）时，自动追加一行显示当�?`resonance_ramp` 叠层。文案格�?SHALL �?"共鸣霸主·当前共振：N层（+M%�?，其�?`N = int(resonance_ramp / 0.01)`，`M = int(resonance_ramp * 100)`。该�?SHALL 集中�?`format_buff()` 中处理，而非各共鸣系 buff 各自覆写 `_get_tooltip_extra()`�?
**条件变更**：去�?`resonance_ramp > 0` 条件。共鸣系�? 时总是显示共振行，即使 ramp=0 显示 "共鸣霸主·当前共振�?层（+0%�?�?
#### Scenario: 共鸣霸主激活且有ramp时显�?- **WHEN** 共鸣系buff数量�?，resonance_ramp�?.05，任一共鸣系buff图标被hover
- **THEN** tooltip SHALL 包含 "共鸣霸主·当前共振�?层（+5%�?

#### Scenario: 共鸣霸主激活但ramp为零时显�?- **WHEN** 共鸣系buff数量�?，但resonance_ramp�?.0
- **THEN** tooltip SHALL 包含 "共鸣霸主·当前共振�?层（+0%�?（不再隐藏）

#### Scenario: 共鸣霸主未激活时不显�?- **WHEN** 共鸣系buff数量�?�?4�?- **THEN** tooltip SHALL NOT 包含共振�?
#### Scenario: 所有共鸣系buff统一生效
- **WHEN** 共鸣系≥4，分别hover dice_mastery、color_brand、resonance_chain、rainbow_surge、four_color_resonance、chromatic_frenzy 的buff图标
- **THEN** 每个tooltip SHALL 都包含相同的共振�?
#### Scenario: 与resonance_chain自身叠层行并�?- **WHEN** resonance_chain的chain_multiplier�?.30，共鸣霸主ramp�?.05，resonance_chain图标被hover
- **THEN** tooltip SHALL 同时包含 "当前叠层�?层（+30%�?（实例extra）和 "共鸣霸主·当前共振�?层（+5%�?（集中追加）两行

