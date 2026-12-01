## ADDED Requirements

### Requirement: color_brand buff 提供跨回合颜色承诺加成
系统 SHALL 提供 `color_brand` buff（post_attack_buff, ALWAYS 生命周期, price 4, resonance family）。该 buff SHALL 维护实例变量 `branded_color: String`（初始为空字符串），记录上一回合击杀的史莱姆主色。`process_buff()` 执行时 SHALL 先检查 `branded_color` 是否存在于 `Current.killed_slime_colors` 中，若存在则加 `int(Current.once_total_score × 0.25)` 到 `Current.total_score` 并显示飘字效果。加成计算完成后 SHALL 统计 `Current.killed_slime_colors` 中出现次数最多的颜色作为新主色，若存在唯一主色（无平票）则更新 `branded_color`，若平票或击杀列表为空则保持 `branded_color` 不变。

#### Scenario: 首次攻击无烙印不加分
- **WHEN** `branded_color` 为空字符串，`Current.killed_slime_colors` 为 `["green", "green", "green"]`
- **THEN** color_brand SHALL NOT 修改 `Current.total_score`
- **AND** `branded_color` SHALL 被更新为 `"green"`

#### Scenario: 烙印色匹配时加25%
- **WHEN** `branded_color` 为 `"green"`，`Current.killed_slime_colors` 包含 `"green"`，`Current.once_total_score` 为 1000
- **THEN** color_brand SHALL 加 `int(1000 × 0.25) = 250` 到 `Current.total_score`
- **AND** 飘字效果 SHALL 显示 "250"

#### Scenario: 烙印色不匹配时不加分
- **WHEN** `branded_color` 为 `"green"`，`Current.killed_slime_colors` 为 `["red", "red"]`（不含 green）
- **THEN** color_brand SHALL NOT 修改 `Current.total_score`
- **AND** `branded_color` SHALL 被更新为 `"red"`

#### Scenario: 击杀主色平票时不更新烙印
- **WHEN** `branded_color` 为 `"green"`，`Current.killed_slime_colors` 为 `["green", "red"]`（green 和 red 各 1 只，平票）
- **THEN** `branded_color` SHALL 保持为 `"green"`（不平票）
- **AND** color_brand SHALL 检查 `"green"` 是否在 `killed_slime_colors` 中并加 25% 加成（因为 green 确实在击杀列表中）

#### Scenario: 无击杀时不更新烙印
- **WHEN** `branded_color` 为 `"green"`，`Current.killed_slime_colors` 为空数组
- **THEN** `branded_color` SHALL 保持为 `"green"`
- **AND** color_brand SHALL NOT 修改 `Current.total_score`（killed_slime_colors 不含 green）

#### Scenario: 使用 public lock 处理
- **WHEN** `branded_color` 匹配且 `process_buff()` 执行加分
- **THEN** `"color_brand_buff"` SHALL 被追加到 `Current.public_lock_array`，加分完成后 SHALL 被移除

#### Scenario: clear_buff 重置烙印
- **WHEN** `clear_buff()` 被调用
- **THEN** `branded_color` SHALL 被重置为空字符串 `""`
