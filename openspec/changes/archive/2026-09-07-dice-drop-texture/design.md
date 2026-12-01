## Context

掉落骰子的显示逻辑现存在于两处，均为"颜色名+点数"文字渲染：

1. **掉落格子面板**：`current.gd` L325-337 `_update_drop_slot_ui()`，由 `drop_slot_dice` setter 触发，写入 `main.tscn` 中 `dice_package_ui/scale/NinePatchRect/scale/drop_slot_panel_frame/HBoxContainer/drop_slot_panel_point`（Label，约 26×22 面板 @ scale 0.7）。
2. **掉落选择弹窗**：`drop_selection_ui.gd` `setup()`，为每个候选骰子创建 `Button`，文字"绿3"+字体染色+tooltip。

数据结构 `Current.drop_slot_dice = [color, point]`（color 为 `"green"/"blue"/"red"/"yellow"` 字符串，point 为 1-6 整数）保持不变。

项目已有 AtlasTexture 切片先例：`images/dice_one.tres`（atlas = `dice_type.png`，region = Rect2(4, 0, 24, 11)）。

## Goals / Non-Goals

**Goals:**
- 掉落格子面板与选择弹窗均用图片骰子显示（24×24 图集切片）
- 空掉落格子显示空白
- 复用项目现有 AtlasTexture .tres 模式

**Non-Goals:**
- 不改 `drop_slot_dice` 数据结构与掉落/选择/消耗规则（`drop-slot` 规格）
- 不改 tooltip 的文字内容
- 不处理 `slime_small.gd` 场上角色的骰子显示（已是图片帧）
- 不修改其他骰子文字 UI（如骰型倍率行）

## Decisions

### D1: 方案 B —— 24 个 AtlasTexture .tres 资源（用户选定）

照 `dice_one.tres` 模式，预生成 `images/ui_icon/dice_<color>_<point>.tres` × 24（green/blue/red/yellow × 1-6）。

- **为什么不选运行时切片（方案 A）**：运行时 `AtlasTexture.new()` 公式藏在代码里，编辑器中不可视、不可单独替换；.tres 符合项目惯例且可用 `load()` 一行取用。
- 备选被否：TextureAtlas 单资源查询 API（Godot 无此内置 conveniences，需自建索引，复杂度不划算）。

### D2: 图集切片公式

`color_dice.png` 实测 149×99 = 6列×24px + 5×1px 间隙 / 4行×24px + 3×1px 间隙：

```
region(color, point) = Rect2((point - 1) × 25, color_row(color) × 25, 24, 24)
color_row = { "green": 0, "blue": 1, "red": 2, "yellow": 3 }
```

行序按用户图集定义：第1行绿、第2行蓝、第3行红、第4行黄；列序 = 点数 1→6。

### D3: 掉落格子面板节点改造

`main.tscn`：在 `drop_slot_panel_frame/HBoxContainer` 中**删除** `drop_slot_panel_point`（Label），**新增** `drop_slot_panel_icon`（TextureRect，`unique_name_in_owner = true`，stretch_mode = 5 keep_aspect_centered，texture_filter = nearest 保持像素风）。

- **为什么删除而非保留 Label**：空格子改为空白显示后，Label 再无任何职责；`drop_slot_panel_point` 的引用仅 2 处（`game_manager.gd` L53、`current.gd` L328），随本次一并清理，不留死代码。
- `game_manager.gd` 增 `@onready var drop_slot_panel_icon: TextureRect = %drop_slot_panel_icon`。

### D4: `_update_drop_slot_ui()` 重写

```gdscript
func _update_drop_slot_ui():
    if game_manager.drop_slot_panel_icon:
        var icon: TextureRect = game_manager.drop_slot_panel_icon
        if _drop_slot_dice == null:
            icon.texture = null        # 空格子 = 空白
        else:
            icon.texture = load("res://images/ui_icon/dice_%s_%d.tres" % [_drop_slot_dice[0], _drop_slot_dice[1]])
```

空格子职责从"灰色-"文字"变为 `texture = null`（TextureRect 不渲染任何内容）。

### D5: 选择弹窗按钮图标化

`drop_selection_ui.gd` `setup()`：Button 保留（点击信号逻辑不动），`button.text = ""`，`button.icon = load(...)`（同一个 .tres 取用式），`expand_icon = true`、`icon_alignment = HORIZONTAL_ALIGNMENT_CENTER`，`custom_minimum_size` 由 (80, 50) 调整为 (48, 48)。`_color_value_map` 字体染色随文字一起删除；`_color_name_map`/`_color_hex_map` 仅 tooltip 仍用 hex map，name map 保留给 tooltip。

- **为什么 Button.icon 而非 TextureButton**：TextureButton 需要正常/按下/悬停多态贴图，图集只提供单态；Button.icon + 主题默认态已够用且改动最小。

### D6: 空格子显示空白（用户选定）

掉落格子无骰子时 TextureRect `texture = null`（弹窗不涉及空态，弹窗只在有候选时出现）。

## Risks / Trade-offs

- [24 个 .tres 引用同一 png，若图集重排（行序/间隙变化）需重生成 region] → 在 design 与 tasks 中固化 D2 公式；重排属美术约定变更，届时统一改 24 个 region 即可
- [TextureRect 24×24 在 0.7 缩放面板中显示约 17px，可能偏小] → TextureRect 设 `expand_mode = 1 (ignore_size)` + keep_aspect_centered，由容器决定尺寸；实现后跑游戏目检确认
- [删除 `%drop_slot_panel_point` 后若有未发现的隐式引用（如测试）] → 已全项目 grep 确认仅 2 处代码引用（.TMP 为编辑器残留）；实施后跑现有测试套件兜底
- [Button.icon 在部分主题下与 expand_icon 组合渲染异常] → 实施后运行游戏验证弹窗视觉；必要时改用 TextureRect 包裹在 Button 内的备选写法

## Migration Plan

单次提交内完成：新增 24 .tres → 场景节点替换 → 两处脚本改写 → 引用清理。无存档/数据迁移（`drop_slot_dice` 结构不变）。回滚 = revert 提交。

## Open Questions

无（范围、空态、方案均已经用户确认）。
