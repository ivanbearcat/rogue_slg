## ADDED Requirements

### Requirement: resonance_chain 基于同色类骰型触发延迟叠层
`resonance_chain` buff SHALL 在 post_attack 时序执行。其 `process_buff()` SHALL 判定本次攻击是否触发了同色类骰型（`Current.active_dice_types` 包含 `tongse`、`tongdui` 或 `tongshun` 中的任意一个）。

#### Scenario: 触发同色类骰型
- **WHEN** 本次攻击 `Current.active_dice_types` 包含 `tongse`
- **THEN** `resonance_chain` SHALL 识别为"已触发同色类骰型"

#### Scenario: 未触发同色类骰型
- **WHEN** 本次攻击 `Current.active_dice_types` 仅包含 `duizi`、`shunzi` 或为空
- **THEN** `resonance_chain` SHALL 识别为"未触发同色类骰型"

### Requirement: 触发同色类骰型时叠层增加并作用于下次攻击
当本次攻击触发了同色类骰型时，`resonance_chain` SHALL 将叠层倍率 `chain_multiplier` 增加 0.10（无上限）。该叠层 SHALL NOT 在本次攻击产生加分，SHALL 在下一次攻击的 post_attack 时，以 `int(Current.once_total_score × chain_multiplier)` 加分到 `Current.total_score`。

#### Scenario: 首次触发不立即加分
- **WHEN** `chain_multiplier` 初始为 0.0，本次攻击触发同色类骰型，`Current.once_total_score` 为 100
- **THEN** 本次 `process_buff()` SHALL NOT 修改 `Current.total_score`
- **AND** `chain_multiplier` SHALL 变为 0.10

#### Scenario: 第二次攻击应用叠层
- **WHEN** 上次攻击后 `chain_multiplier` 为 0.10，本次攻击 `Current.once_total_score` 为 200（无论本次是否触发同色类骰型，叠层效益先应用）
- **THEN** `resonance_chain` SHALL 加 `int(200 × 0.10) = 20` 到 `Current.total_score`
- **AND** 之后 SHALL 根据本次是否触发同色类骰型调整 `chain_multiplier`

#### Scenario: 叠层无上限累加
- **WHEN** 连续 5 次攻击都触发同色类骰型
- **THEN** 第 5 次后 `chain_multiplier` SHALL 为 0.50（5 × 0.10）

### Requirement: 未触发同色类骰型时叠层衰减
当本次攻击未触发同色类骰型时，`resonance_chain` SHALL 将 `chain_multiplier` 减少 0.10，最低衰减至 0.0（SHALL NOT 变为负数）。衰减 SHALL 在应用本次叠层效益之后执行。

#### Scenario: 衰减但不低于零
- **WHEN** `chain_multiplier` 为 0.30，本次攻击未触发同色类骰型
- **THEN** 应用本次叠层加分后，`chain_multiplier` SHALL 变为 0.20

#### Scenario: 已为零时不衰减
- **WHEN** `chain_multiplier` 为 0.0，本次攻击未触发同色类骰型
- **THEN** `chain_multiplier` SHALL 保持 0.0

### Requirement: resonance_chain 跨攻击保持叠层状态
`chain_multiplier` SHALL 作为 buff 实例状态跨多次攻击保持，SHALL NOT 在每次 `process_buff()` 后重置。`clear_buff()` SHALL 将 `chain_multiplier` 重置为 0.0。

#### Scenario: 叠层跨攻击保持
- **WHEN** 第 1 次攻击触发同色类骰型（`chain_multiplier` → 0.10），第 2 次攻击再次触发
- **THEN** 第 2 次应用 `int(once × 0.10)` 加分后，`chain_multiplier` SHALL 变为 0.20

#### Scenario: clear_buff 重置叠层
- **WHEN** `chain_multiplier` 为 0.40，调用 `clear_buff()`
- **THEN** `chain_multiplier` SHALL 变为 0.0
