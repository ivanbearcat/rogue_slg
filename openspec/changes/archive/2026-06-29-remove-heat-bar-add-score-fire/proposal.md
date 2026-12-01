## Why

左上角的分值条（score_bar）功能冗余，与骰型板信息重叠，增加了UI复杂度但未带来足够的决策价值。同时，左上角的分数展示（total_score Label）目前是静态白色文本，无法直观传达玩家当前得分的"热力"——高分时缺乏视觉反馈，错失了增强游戏手感的机会。

## What Changes

- **删除**左上角分值条 UI（score_bar 节点：8格 HBoxContainer + score_bar_label）
- **删除** score_bar 相关逻辑代码（skill_system.gd 中的分值条显示/重置逻辑、game_manager.gd 中的节点声明）
- **新增** score_fire 自定义 shader，为 total_score Label 提供基于绝对分数区间的颜色渐变 + 高分燃烧效果
- **修改** total_score 的赋值逻辑，根据绝对分数区间计算 intensity 并传入 shader

## Capabilities

### New Capabilities
- `score-fire-shader`: 为分数 Label 提供动态颜色渐变和燃烧视觉效果的自定义 canvas_item shader，支持 intensity 参数驱动颜色从白色→金黄→橙色→燃烧橙的渐变，以及高分区间（300+）的脉动、扭曲和 glow 效果

### Modified Capabilities

（无既有 spec 需要修改）

## Impact

- **场景文件**: `scenes/main.tscn` — 删除 Control/score_bar 子树；给 total_score Label 挂载 score_fire 材质
- **脚本**: `scripts/game_manager.gd` — 删除 score_bar/score_bar_label 声明
- **脚本**: `scripts/skill_system.gd` — 删除 _show_dice_panel 和 _reset_dice_panel 中的 score_bar 逻辑
- **脚本**: `scripts/autoload/current.gd` — 修改 total_score setter，加入 intensity 计算和 shader parameter 设置
- **新增文件**: `shaders/score_fire.gdshader`、`shaders/score_fire.tres`
- **资源**: `images/score_bar.png` 可在确认无其他引用后删除
