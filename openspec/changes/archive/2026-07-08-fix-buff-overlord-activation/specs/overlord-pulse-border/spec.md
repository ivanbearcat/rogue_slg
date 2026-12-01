## ADDED Requirements

### Requirement: Overlord trigger visual feedback

霸主 buff 触发（`process_buff()` 中 `bonus > 0`）时，SHALL 对同 family 所有已注册 buff 的 `buff_texture` 调用 `EffectManager.buff_pop_effect(texture)` 实现联动闪烁。闪烁 SHALL 不逐个 await（tween 并行启动），实现同族图标同时闪烁的视觉效果。霸主自身的 `buff_texture` 为 null，SHALL 被跳过不报错。

此行为替代霸主自身无图标的问题：霸主不创建图标（设计如此），但通过同族图标的联动闪烁，玩家能直观感知霸主效果的触发。

#### Scenario: Overlord triggers same-family icon flash
- **WHEN** swarm_overlord.process_buff() 计算出 bonus > 0
- **THEN** SHALL 调用 `BuffSystem.get_family_buffs("swarm")` 获取同族 buff 列表
- **AND** 对每个 `buff.buff_texture != null` 的 buff，调用 `EffectManager.buff_pop_effect(buff.buff_texture)`（不 await）
- **AND** 所有同族图标 SHALL 同时闪烁

#### Scenario: Overlord flash skips null textures
- **WHEN** swarm_overlord.process_buff() 触发闪烁，同族 buff 列表包含 swarm_overlord 自身（buff_texture 为 null）
- **THEN** SHALL 跳过 buff_texture 为 null 的 buff，不调用 buff_pop_effect
- **AND** 不 SHALL 报错或中断

#### Scenario: Overlord flash applies to all 7 overlord families
- **WHEN** 任意霸主（swarm/resonance/desperation/hunt/swift/evolution）的 process_buff() 计算出 bonus > 0
- **THEN** SHALL 对该霸主 family 的所有同族 buff_texture 触发联动闪烁
- **AND** vitality_overlord 在 `_check_stage_clear` 中触发，SHALL 同样闪烁同族图标（若 vitality_overlord 有 process_buff 则在其中处理，否则在 `_check_stage_clear` 的 vitality 分支中补充）
