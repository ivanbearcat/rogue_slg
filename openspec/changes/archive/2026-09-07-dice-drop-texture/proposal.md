## Why

掉落骰子目前用文字（"绿3"式颜色名+点数）显示，信息可读性差且与游戏其他骰子视觉（图片帧）不统一。美术已绘制彩色骰子图集 `images/ui_icon/color_dice.png`（149×99，6列×4行，每格24×24，格间1px），需要接入 UI 替换文字显示。

## What Changes

- 删除 `current.gd::_update_drop_slot_ui()` 中的文字渲染逻辑（`color_name_map` + `font_color` 染色 + 空格子"-"占位）
- 掉落格子面板（`main.tscn` 的 `drop_slot_panel_frame`）改用 `TextureRect` 显示对应骰子图片
- 掉落骰子选择弹窗（`drop_selection_ui.gd`）按钮从文字"绿3"改为图标显示（tooltip 保留文字信息）
- 新增 24 个 AtlasTexture 资源 `images/ui_icon/dice_<color>_<point>.tres`（照 `dice_one.tres` 既有模式）
- 空掉落格子显示空白（不再显示"-"占位符）

## Capabilities

### New Capabilities
- `drop-selection-ui`: 掉落骰子选择弹窗的显示要求——多选弹窗中每个候选骰子 SHALL 以图集贴图图标显示，tooltip 保留颜色+点数文字信息

### Modified Capabilities
- `drop-slot-panel-row`: 掉落格子行的显示方式变更——由"颜色名+点数文字"改为 24×24 图集切片贴图；空格子由灰色"-"占位改为显示空白

## Impact

- **代码**：
  - `scripts/autoload/current.gd`（L325-337 `_update_drop_slot_ui` 重写）
  - `scripts/ui/drop_selection_ui.gd`（`setup()` 按钮图标化）
  - `scripts/game_manager.gd`（L52-53 节点引用调整）
- **场景**：`scenes/main.tscn`（`drop_slot_panel_frame/HBoxContainer` 内 Label → TextureRect）
- **资源**：新增 24 个 `.tres`（AtlasTexture），引用 `images/ui_icon/color_dice.png`
- **不受影响**：`Current.drop_slot_dice` 数据结构（`[color, point]`）、掉落/选择/消耗游戏规则（`drop-slot` 规格）、tooltip 文字
