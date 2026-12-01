## ADDED Requirements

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
