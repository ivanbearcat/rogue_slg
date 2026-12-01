## MODIFIED Requirements

### Requirement: Overlord activation condition
族主 Buff SHALL 在同族已激活 Buff 数量≥4 时激活乘法效果。激活条件仅依赖 `get_family_count(family) >= 4`，SHALL NOT 要求领主BUFF本身已注册。激活条件在每次 `do_*_buff()` 调用时通过 `_apply_overlord_multiplier()` 检查。

#### Scenario: Overlord activated by family count alone
- **WHEN** 蜂群系已注册BUFF数量为4（无论swarm_overlord是否已注册）
- **THEN** `_apply_overlord_multiplier()` SHALL 追加 `int(accumulated * 0.5)` 额外得分

#### Scenario: Overlord not activated below threshold
- **WHEN** 蜂群系已注册BUFF数量为3
- **THEN** `_apply_overlord_multiplier()` SHALL NOT 追加额外得分

### Requirement: Overlord multiplier effect
族主激活时，SHALL 对该族所有 Buff 在本次 `do_*_buff()` 中累积贡献的百分比加成施加 ×1.5 乘法。具体实现：在管线末尾追加 `该族累积加成 × 0.5` 的额外得分。此要求行为不变，仅激活条件简化。

#### Scenario: Swarm overlord multiplier
- **WHEN** 潮涌系 4 个 Buff 在 do_post_attack_buff 中共累积贡献了 100 分，且 family_count >= 4
- **THEN** 追加 50 分（100 × 0.5），等效于所有潮涌系加成 ×1.5

## REMOVED Requirements

### Requirement: Overlord registration check
**Reason**: 领主BUFF改为条件自动激活，不再需要"已注册"作为激活前提。`_is_overlord_registered()`方法及其所有调用点被移除。
**Migration**: 所有`_is_overlord_registered(family)`调用替换为`get_family_count(family) >= 4`。