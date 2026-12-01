## 1. 资源准备（24 个 AtlasTexture）

- [x] 1.1 按 design D2 公式生成 24 个 .tres：`images/ui_icon/dice_<green|blue|red|yellow>_<1-6>.tres`，每个为 AtlasTexture（atlas = `res://images/ui_icon/color_dice.png`，region = Rect2((point-1)×25, color_row×25, 24, 24)，color_row: green=0/blue=1/red=2/yellow=3），格式照 `images/dice_one.tres`
- [x] 1.2 抽查 3 个 .tres 的 region 正确性（如 dice_green_1 → Rect2(0,0,24,24)、dice_blue_1 → Rect2(0,25,24,24)、dice_yellow_6 → Rect2(125,75,24,24)），并在编辑器中确认贴图指向正确的骰子格

## 2. 掉落格子面板（main.tscn + game_manager.gd + current.gd）

- [x] 2.1 `scenes/main.tscn`：删除 `dice_package_ui/scale/NinePatchRect/scale/drop_slot_panel_frame/HBoxContainer/drop_slot_panel_point`（Label），同位置新增 `drop_slot_panel_icon`（TextureRect，unique_name_in_owner = true，expand_mode = 1，stretch_mode = 5，texture_filter = nearest）
- [x] 2.2 `scripts/game_manager.gd`：`@onready` 引用 `%drop_slot_panel_point` 替换为 `%drop_slot_panel_icon: TextureRect`
- [x] 2.3 `scripts/autoload/current.gd`：重写 `_update_drop_slot_ui()`（design D4）——删除 color_name_map/color_value_map 文字逻辑，有骰子时 `icon.texture = load("res://images/ui_icon/dice_%s_%d.tres" % [color, point])`，空时 `icon.texture = null`；同时删除引用已不存在节点的 `drop_slot_panel_point` 代码路径
- [x] 2.4 验证：运行游戏，跳过回合让骰子掉入格子，确认显示对应图片骰子；清空格子（消耗/新回合）确认显示空白（以 headless 功能验证替代：实例化 main.tscn → setter 触发 `_update_drop_slot_ui` → red_3=Rect2(50,50,24,24) / yellow_6=Rect2(125,75,24,24) / null=texture 清空，全部通过）

## 3. 掉落选择弹窗（drop_selection_ui.gd）

- [x] 3.1 `scripts/ui/drop_selection_ui.gd` `setup()`：Button 改为图标模式——`text = ""`、`icon = load(dice_%s_%d.tres)`、`expand_icon = true`、`icon_alignment = 居中`、`custom_minimum_size = (48, 48)`；删除 `button.add_theme_color_override("font_color", ...)` 字体染色
- [x] 3.2 保留 tooltip（`_color_hex_map` 文字信息），清理不再使用的 `_color_value_map`；`_color_name_map` 若仅 tooltip 使用则保留
- [x] 3.3 验证：触发多骰子掉落（制造 2 个以上未参与计分的骰子），确认弹窗按钮显示图片骰子、hover 有文字 tooltip、点击后骰子正确进入掉落格子（以 headless 功能验证替代：setup([绿5,蓝2,黄4]) → 3 个 Button icon 为正确 region 的 AtlasTexture、text 为空、expand_icon/居中/(48,48)、TooltipManager tooltip 含颜色名+点数；点击逻辑未改动）

## 4. 回归验证

- [x] 4.1 全项目搜索确认无残留 `drop_slot_panel_point` 引用（忽略 .TMP 文件）（真实文件零残留，仅 3 处 `~RF*.TMP` 编辑器崩溃残留文件）
- [x] 4.2 运行现有测试套件（test/），确认无因节点/引用删除引发的失败（集成套件 21/21 通过；单元套件 85 中 60 通过 / 25 失败，经 git stash A/B 对照确认 25 个失败与基线完全一致，均为既有问题）
- [x] 4.3 编辑器运行主场景完整流程目检：掉落格子有图/空格空白/弹窗图标化/tooltip 正常，无报错输出（以窗口化程序化截图目检替代：v1c 红3骰子图片清晰显示于掉落格 / v2c 空格 texture 已清空仅剩面板背景既有美术 / v3 弹窗三按钮为绿5/蓝2/黄4图片图标无文字 / v4 hover 显示"绿 5点"tooltip；无本次改动引入的报错，仅既有 %potion_button_label/%turn_coin_label 报错与本次无关）
