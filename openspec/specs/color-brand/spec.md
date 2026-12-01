## Purpose

��غ���ɫ��ŵ�ӳ�ϵͳ�������ϻغϻ�ɱ��ɫ�ṩ25%�÷ּӳ�
## Requirements
### Requirement: color_brand buff 提供跨回合颜色承诺加�?系统 SHALL 提供 `color_brand` buff（post_attack_buff, ALWAYS 生命周期, price 4, resonance family）。该 buff SHALL 维护实例变量 `branded_color: String`（初始为空字符串），记录上一回合击杀的史莱姆主色。`process_buff()` 执行�?SHALL 先检�?`branded_color` 是否存在�?`Current.killed_slime_colors` 中，若存在则�?`int(Current.once_total_score × 0.25)` �?`Current.total_score` 并显示飘字效果。加成计算完成后 SHALL 统计 `Current.killed_slime_colors` 中出现次数最多的颜色作为新主色，若存在唯一主色（无平票）则更新 `branded_color`，若平票或击杀列表为空则保�?`branded_color` 不变�?
#### Scenario: 首次攻击无烙印不加分
- **WHEN** `branded_color` 为空字符串，`Current.killed_slime_colors` �?`["green", "green", "green"]`
- **THEN** color_brand SHALL NOT 修改 `Current.total_score`
- **AND** `branded_color` SHALL 被更新为 `"green"`

#### Scenario: 烙印色匹配时�?5%
- **WHEN** `branded_color` �?`"green"`，`Current.killed_slime_colors` 包含 `"green"`，`Current.once_total_score` �?1000
- **THEN** color_brand SHALL �?`int(1000 × 0.25) = 250` �?`Current.total_score`
- **AND** 飘字效果 SHALL 显示 "250"

#### Scenario: 烙印色不匹配时不加分
- **WHEN** `branded_color` �?`"green"`，`Current.killed_slime_colors` �?`["red", "red"]`（不�?green�?- **THEN** color_brand SHALL NOT 修改 `Current.total_score`
- **AND** `branded_color` SHALL 被更新为 `"red"`

#### Scenario: 击杀主色平票时不更新烙印
- **WHEN** `branded_color` �?`"green"`，`Current.killed_slime_colors` �?`["green", "red"]`（green �?red �?1 只，平票�?- **THEN** `branded_color` SHALL 保持�?`"green"`（不平票�?- **AND** color_brand SHALL 检�?`"green"` 是否�?`killed_slime_colors` 中并�?25% 加成（因�?green 确实在击杀列表中）

#### Scenario: 无击杀时不更新烙印
- **WHEN** `branded_color` �?`"green"`，`Current.killed_slime_colors` 为空数组
- **THEN** `branded_color` SHALL 保持�?`"green"`
- **AND** color_brand SHALL NOT 修改 `Current.total_score`（killed_slime_colors 不含 green�?
#### Scenario: 使用 public lock 处理
- **WHEN** `branded_color` 匹配�?`process_buff()` 执行加分
- **THEN** `"color_brand_buff"` SHALL 被追加到 `Current.public_lock_array`，加分完成后 SHALL 被移�?
#### Scenario: clear_buff 重置烙印
- **WHEN** `clear_buff()` 被调�?- **THEN** `branded_color` SHALL 被重置为空字符串 `""`

### Requirement: color_brand tooltip dynamically displays current branded color
The `color_brand` buff SHALL display the current `branded_color` in its tooltip, with the color name rendered using the corresponding brand color code via BBCode. When `branded_color` is empty, the tooltip SHALL display a grey "当前烙印：无" row. The branded-color row SHALL be appended to the standard buff tooltip via the dynamic extra mechanism (`_get_tooltip_extra()`), so it is regenerated on hover from the current instance state rather than a cached snapshot.

The color mappings SHALL be:
- `green` → "绿" displayed in `#4CAF50`
- `red` → "红" displayed in `#F44336`
- `blue` → "蓝" displayed in `#2196F3`
- `yellow` → "黄" displayed in `#FFD700`
- empty → "无" displayed in `#888888`

#### Scenario: Tooltip shows branded color when brand is set
- **WHEN** `branded_color` is `"green"` and the color_brand buff icon is hovered
- **THEN** the tooltip SHALL include a row rendered as `[color=#4CAF50]当前烙印：绿[/color]`

#### Scenario: Tooltip shows grey none when no brand
- **WHEN** `branded_color` is `""` (empty, e.g. before any kill or after clear_buff) and the color_brand buff icon is hovered
- **THEN** the tooltip SHALL include a row rendered as `[color=#888888]当前烙印：无[/color]`

#### Scenario: Branded color updates after process_buff changes brand
- **WHEN** `process_buff()` runs and `_update_branded_color()` sets `branded_color` from `"green"` to `"red"` (because red became the new kill majority), and the icon is subsequently hovered
- **THEN** the tooltip SHALL render `[color=#F44336]当前烙印：红[/color]` (reflecting the new brand, not the old)

#### Scenario: clear_buff resets branded color display
- **WHEN** `clear_buff()` sets `branded_color` to `""` and the icon is subsequently hovered
- **THEN** the tooltip SHALL render `[color=#888888]当前烙印：无[/color]`

#### Scenario: Each brand color renders in its own color code
- **WHEN** `branded_color` is `"blue"` and the icon is hovered
- **THEN** the tooltip SHALL render `[color=#2196F3]当前烙印：蓝[/color]`
- **WHEN** `branded_color` is `"yellow"` and the icon is hovered
- **THEN** the tooltip SHALL render `[color=#FFD700]当前烙印：黄[/color]`

