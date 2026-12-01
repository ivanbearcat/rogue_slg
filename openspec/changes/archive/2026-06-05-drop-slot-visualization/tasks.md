## 1. 场景节点变更

- [x] 1.1 在 `scenes/main.tscn` 中删除 `none_percent_frame` 及其所有子节点（HBoxContainer, TextureRect2, Label, none_percent）
- [x] 1.2 在 `scenes/main.tscn` 的 `VBoxContainer2` 末尾新增 `drop_slot_panel_frame` 节点（PanelContainer, unique_name_in_owner=true, size_flags_vertical=3）
- [x] 1.3 在 `drop_slot_panel_frame` 下新增子节点结构：HBoxContainer → [TextureRect2(骰型图标, stretch_ratio=2), Label(文字"掉落", stretch_ratio=2), drop_slot_panel_point(Label, custom_minimum_size.x=20, stretch_ratio=3)]
- [x] 1.4 为 `drop_slot_panel_frame` 的 PanelContainer 创建 StyleBoxFlat（与现有骰型行一致的边框样式）

## 2. 数据层更新

- [x] 2.1 在 `scripts/autoload/current.gd` 的 `_update_drop_slot_ui()` 中新增骰型板末行更新逻辑：有骰子时显示颜色名+点数，空时显示灰色占位
- [x] 2.2 在 `scripts/autoload/current.gd` 中新增 `drop_slot_panel_frame`、`drop_slot_panel_point` 等节点的 @onready 引用（通过 game_manager）

## 3. 骰型板逻辑更新

- [x] 3.1 在 `scripts/skill_system.gd` 的 `_show_dice_panel()` 中移除 `if dice_type == "none": continue` 逻辑（none_percent_frame 已删除，frame_dict 中不再有 none 键）
- [x] 3.2 在 `scripts/skill_system.gd` 的 `_reset_dice_panel()` 中移除 none_percent_frame 相关的 frame_dict 条目，新增掉落行重置逻辑（显示当前 drop_slot_dice 状态）
- [x] 3.3 在 `scripts/skill_system.gd` 的 `_reset_dice_panel()` 中确保掉落行不参与 `for i in frame_dict.values(): i.border_color = ...` 的边框清空循环（掉落行不使用骰型框线逻辑）

## 4. 清理与验证

- [x] 4.1 全局搜索确认无代码引用 `none_percent_frame` 和 `none_percent`（排除 .bak 文件和 openspec 归档）
- [ ] 4.2 运行游戏验证：骰型板右列显示5行骰型倍率+1行掉落格子状态，左右列视觉对称
- [ ] 4.3 运行游戏验证：掉落格子有骰子时骰型板末行显示颜色+点数，空时显示灰色占位
- [ ] 4.4 运行游戏验证：攻击结算时骰型倍率行框线变红，掉落行框线不变
