## ADDED Requirements

### Requirement: resonance_chain tooltip displays current chain multiplier
`resonance_chain` buff SHALL 覆写 `_get_tooltip_extra()` 方法，在 hover 时动态返回包含当前 `chain_multiplier` 的 BBCode 文本行。该行 SHALL 实时读取实例当前的 `chain_multiplier` 值（hover 时重生成，不依赖缓存）。文案格式 SHALL 为 "当前叠层：N层(N%)"，其中 N = int(chain_multiplier / 0.01)。文本 SHALL 使用共鸣系家族色 #42A5F5 着色。

#### Scenario: 有叠层时显示
- **WHEN** resonance_chain 的 chain_multiplier 为 0.30，buff图标被hover
- **THEN** tooltip SHALL 包含 "当前叠层：30层(30%)" 且以 #42A5F5 着色

#### Scenario: 零叠层时显示
- **WHEN** resonance_chain 的 chain_multiplier 为 0.0，buff图标被hover
- **THEN** tooltip SHALL 包含 "当前叠层：0层(0%)" 且以 #42A5F5 着色

#### Scenario: 叠层变化后tooltip更新
- **WHEN** resonance_chain 的 process_buff 将 chain_multiplier 从 0.10 调整为 0.20，随后buff图标被hover
- **THEN** tooltip SHALL 显示 "当前叠层：20层(20%)"

#### Scenario: 复用 dynamic-buff-tooltip 机制
- **WHEN** resonance_chain 的 buff_texture 节点被hover
- **THEN** rich_tooltip._on_mouse_entered() SHALL 通过 buff_instance meta 调用 _get_tooltip_extra()
- **AND** 返回的 extra 文本 SHALL 传入 TooltipFormatter.format_buff(meta, extra)
