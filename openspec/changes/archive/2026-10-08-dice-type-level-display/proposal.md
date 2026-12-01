# Dice Type Level Display 提案

## Why

攻击框选史莱姆时只出现骰型框线（橙色边框），玩家无法直观看出该骰型的"等级"，也无法看出该骰型由几颗骰子组成。需要在框线基础上增加等级显示与骰子图标可视化，让一次攻击触发的骰型强度一目了然。

## What Changes

- 将主面板 5 个骰型行的 RichTextLabel 静态颜色范例（lv1-5）固化为代码字典 `LEVEL_COLORS`（位于 `skill_system.gd`），供运行时调用。
- 框选命中骰型时，对应该骰型行的 RichTextLabel 动态显示：
  - `lv.N` 文本，N 由**该骰型本身用到的骰子数量**决定（非一次攻击的骰子总数）：2 骰=lv1、3 骰=lv2、4 骰=lv3、5 骰=lv4、6/7/8 骰=lv5。
  - `lv.N` 使用对应等级颜色：lv1-4 按范例的字体色+描边色，lv5 使用彩虹 BBCode（`[rainbow]`），不改默认颜色。
  - 按该骰型的骰子数量显示相应数量的骰子图标（`[img=14]dice_icon.tres[/img]`），骰子数量范围 2-8。
- 未命中的骰型行 RichTextLabel 清空（显示空白）。
- `_reset_dice_panel()` 同步清空所有骰型行的 RichTextLabel。

## Capabilities

### New Capabilities

- `dice-type-level-display`: 框选攻击时骰型行的等级颜色显示与骰子图标动态渲染行为。

### Modified Capabilities

- （无需修改既有 spec）

## Impact

- `scripts/skill_system.gd`：新增 `LEVEL_COLORS` 字典；修改 `_show_dice_panel()` / `_reset_dice_panel()`。
- `scripts/class/scoring_algorithm.gd`：不改。`count_total_score` 已返回每个骰型的骰子数数组（返回值第 3 元素），等级数据现成。
- `scenes/main.tscn`：不改场景结构；5 个 RichTextLabel 已开启 bbcode，运行动态覆盖其内容即可。
- 无配置/数据表变更。
