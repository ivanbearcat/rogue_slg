## ADDED Requirements

### Requirement: resonance_ramp displayed in all resonance family buff tooltips
`TooltipFormatter.format_buff()` SHALL 在格式化任何 `family == "resonance"` 的 buff 时，当共鸣霸主已激活（`BuffSystem.get_family_count("resonance") >= 4`）且 `BuffSystem.resonance_ramp > 0` 时，自动追加一行显示当前 `resonance_ramp` 叠层。文案格式 SHALL 为 "当前共振：N层(N%)"，其中 N = int(resonance_ramp / 0.01)。该行 SHALL 集中在 `format_buff()` 中处理，而非各共鸣系 buff 各自覆写 `_get_tooltip_extra()`。

#### Scenario: 共鸣霸主激活且有ramp时显示
- **WHEN** 共鸣系buff数量≥4，resonance_ramp为0.05，任一共鸣系buff图标被hover
- **THEN** tooltip SHALL 包含 "当前共振：5层(5%)"

#### Scenario: 共鸣霸主未激活时不显示
- **WHEN** 共鸣系buff数量为3（<4），resonance_ramp为0.0
- **THEN** tooltip SHALL NOT 包含共振行

#### Scenario: ramp为零但霸主已激活时不显示
- **WHEN** 共鸣系buff数量≥4，但resonance_ramp为0.0
- **THEN** tooltip SHALL NOT 包含 "当前共振：0层(0%)"（避免无意义显示）

#### Scenario: 所有共鸣系buff统一生效
- **WHEN** 共鸣系≥4且ramp>0，分别hover dice_mastery、color_brand、resonance_chain、rainbow_surge、four_color_resonance、chromatic_frenzy 的buff图标
- **THEN** 每个tooltip SHALL 都包含相同的共振行

#### Scenario: 与resonance_chain自身叠层行并存
- **WHEN** resonance_chain的chain_multiplier为0.30，共鸣霸主ramp为0.05，resonance_chain图标被hover
- **THEN** tooltip SHALL 同时包含 "当前叠层：30层(30%)"（实例extra）和 "当前共振：5层(5%)"（集中追加）两行
