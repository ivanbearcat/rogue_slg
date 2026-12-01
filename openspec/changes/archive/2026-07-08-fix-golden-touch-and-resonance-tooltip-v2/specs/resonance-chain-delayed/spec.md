## MODIFIED Requirements

### Requirement: resonance_chain tooltip displays current chain multiplier
`resonance_chain` buff SHALL 覆写 `_get_tooltip_extra()` 方法，在 hover 时动态返回包含当�?`chain_multiplier` �?BBCode 文本行。文案格�?SHALL �?"当前叠层：N层（+M%�?，其�?`N = int(chain_multiplier / 0.10)`（每 0.10 为一层），`M = int(chain_multiplier * 100)`。文�?SHALL 使用共鸣系家族色 #42A5F5 着色�?
#### Scenario: 零叠层时显示
- **WHEN** resonance_chain �?chain_multiplier �?0.0，buff图标被hover
- **THEN** tooltip SHALL 包含 "当前叠层�?层（+0%�? 且以 #42A5F5 着�?
#### Scenario: 一层叠层时显示
- **WHEN** resonance_chain �?chain_multiplier �?0.10，buff图标被hover
- **THEN** tooltip SHALL 包含 "当前叠层�?层（+10%�? 且以 #42A5F5 着�?
#### Scenario: 三层叠层时显�?- **WHEN** resonance_chain �?chain_multiplier �?0.30，buff图标被hover
- **THEN** tooltip SHALL 包含 "当前叠层�?层（+30%�? 且以 #42A5F5 着�?
#### Scenario: 叠层变化后tooltip更新
- **WHEN** resonance_chain �?process_buff �?chain_multiplier �?0.10 调整�?0.20，随后buff图标被hover
- **THEN** tooltip SHALL 显示 "当前叠层�?层（+20%�?
