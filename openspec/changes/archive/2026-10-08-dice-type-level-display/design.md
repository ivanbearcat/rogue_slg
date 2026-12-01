# Dice Type Level Display 设计

## Context

- 框选钩子在 `scripts/skill_system.gd::_show_dice_panel(dice_type_point)`：命中骰型时给对应 frame 的 StyleBoxFlat 设橙色 `border_color`。它已按下标并行使用 `dice_type_point[1]`（骰型名数组）与 `dice_type_point[2]`（每个骰型的骰子数数组），骰子数现成，不改 `scoring_algorithm.gd`。
- 重置在 `skill_system.gd::_reset_dice_panel()`：清框线、恢复 lv1 倍率。
- 面板 5 个骰型行富文本位于 `main.tscn` 的 `score_panal/.../NinePatchRect3/MarginContainer2/VBoxContainer2/<type>_percent_frame/RichTextLabel`，`bbcode_enabled = true`。当前内容是 5 条静态范例（lv1-5，图标数 2/3/4/5/6）；lv1-4 颜色靠各节点 `theme_override_colors/default_color` + `font_outline_color`，lv5 用 `[rainbow freq=0.4 sat=1.0 val=1.0 speed=2.0]`。
- `game_manager.gd` 已有 `%<type>_percent_frame` 引用；RichTextLabel 是 frame 直接子节点。

## Goals / Non-Goals

**Goals**
- 命中的骰型行动态渲染 `lv.N + N 个骰子图标`，颜色来自固定字典。
- 未命中/重置时所有骰型行富文本清空。

**Non-Goals**
- 不改打分算法与倍率体系（`dice_multiplier_dict` 按等级查倍率仍是现状——它是现有升级卡逻辑，与显示等级共用一个"等级"概念即可）。
- 不改场景结构、不加新节点。
- 不做 localization；`lv.N` 文本不进 tr()。

## Decisions

1. **字典位置：`skill_system.gd` 顶部 const `LEVEL_COLORS`**
   - 内容按节点现有 theme_override 精确值固化：lv1 `#FFFFFF`/`#7F7F7F`、lv2 `#16FF00`/`#0B8000`、lv3 `#009DFF`/`#145681`、lv4 `#FF00BB`/`#7F0E61`，lv5 为 rainbow 参数串。
   - 备选项是放 `current.gd`（autoload），但该字典只有骰型面板渲染使用，跟随使用它的脚本内聚性更好。
   - 应用方式选 **BBCode `[color=#hex]`**（字体色）+ 节点原有 theme 描边保持不动（RichTextLabel 无逐字描边标签，且范例描边色各节点已就位）；lv5 用 `[rainbow]` 包裹，不注入 color 标签。备选方案（运行时改 `default_color`）无法把颜色写进字符串，在既有静态文本恢复/清空的流转中更绕。

2. **渲染文本组装：单一模板函数**
   - `[wave amp=40.0 freq=7.0 connected=1]{LV文本}{N 个 分隔+图标}[/wave]`，`LV文本` = lv5 ? `[rainbow ...]lv.5[/rainbow]` : `[color=#hex]lv.N[/color]`；图标段 = N 次 `[font sp=-7] [/font][img=14]res://images/ui_icon/dice_icon.tres[/img]`。
   - 等级换算：`level = clamp(count - 1, 1, 5)`（count 为 `dice_type_point[2]` 中该骰型的骰子数，2-8）。

3. **节点访问：`game_manager.<type>_percent_frame.get_node("RichTextLabel")`**
   - 不在 tscn 加 unique_name，避免动场景文件。各函数内已有 frame 引用可复用。

## Risks / Trade-offs

- [数组越界] `dice_type_point[2]` 与 `[1]` 长度理论上一致（算法层并行构造），但空输入返回 4 元数组一致，风险低 → 仅在 `dice_type != "none"` 分支取 `[2][index]`，与现有倍率取值同一处下标，天然对齐。
- [文本刷新顺序] `_show_dice_panel` 在每次框选更新时都会整发调用 → 每次渲染前先对 5 行全部按"未命中=清空"统一处理，再对命中行写入，天然幂等。
- [theme_override 与 bbcode color 叠加] 节点 default_color(theme) 仍存在，bbcode `[color]` 优先级更高，不会互相干扰。

## Migration Plan

一次性 GDScript 改动，无数据迁移；回滚即还原 `skill_system.gd`。

## Open Questions

无（等级公式、未命中行为、字典位置均已确认）。
