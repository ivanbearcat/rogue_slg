## MODIFIED Requirements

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
