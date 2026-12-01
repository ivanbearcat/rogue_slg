## ADDED Requirements

### Requirement: resonance_chain consumes _get_tooltip_extra mechanism
`resonance_chain` buff SHALL 作为 `dynamic-buff-tooltip-extra` 建立的 `_get_tooltip_extra()` 虚方法机制的新消费者，覆写该方法以提供实例级动态 tooltip 文本。该覆写 SHALL 复用已有的 `buff_instance` meta + `rich_tooltip._on_mouse_entered()` 调用链，不引入新的 tooltip 机制。

#### Scenario: resonance_chain 覆写 _get_tooltip_extra
- **WHEN** resonance_chain_buff.gd 的 _get_tooltip_extra() 被调用
- **THEN** SHALL 返回非空 BBCode 字符串（包含当前 chain_multiplier 信息）
- **AND** SHALL NOT 返回基类默认的空字符串

#### Scenario: resonance_chain buff_instance meta 已设置
- **WHEN** game_manager._set_buff() 创建 resonance_chain 后
- **THEN** buff_texture 节点 SHALL 持有 buff_instance meta 指向 resonance_chain 实例
- **AND** hover 时 is_instance_valid(inst) SHALL 为 true

#### Scenario: 不影响其他未覆写的buff
- **WHEN** 一个未覆写 _get_tooltip_extra() 的 buff（如 rainbow_surge）被hover
- **THEN** 其 _get_tooltip_extra() SHALL 返回空字符串（基类默认）
- **AND** tooltip 行为 SHALL 与本次变更前一致（不含实例级extra行）
