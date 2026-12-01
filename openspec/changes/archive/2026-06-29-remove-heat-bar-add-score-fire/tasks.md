## 1. 新建 Score Fire Shader

- [x] 1.1 创建 `shaders/score_fire.gdshader`，实现 intensity 驱动的4色分段渐变（白→金黄→橙→燃烧橙）、脉动效果（intensity>=0.50）、UV扭曲（intensity>=0.75，程序化噪声）、glow效果（intensity>=0.75）
- [x] 1.2 创建 `shaders/score_fire.tres`（ShaderMaterial），引用 score_fire.gdshader，设置默认 intensity=0.0

## 2. 删除 Score Bar UI 节点

- [x] 2.1 从 `scenes/main.tscn` 中删除 Control 节点（score_bar 父级）及其所有子节点（score_bar HBoxContainer、8个 TextureRect、MarginContainer、score_bar_label）
- [x] 2.2 清理 main.tscn 中 score_bar.png 的 ext_resource 引用（如果该资源不再被其他节点使用）

## 3. 删除 Score Bar 逻辑代码

- [x] 3.1 从 `scripts/game_manager.gd` 中删除第55行 `@onready var score_bar` 和第56行 `@onready var score_bar_label` 声明
- [x] 3.2 从 `scripts/skill_system.gd` 的 `_show_dice_panel()` 函数中删除 score_bar 相关代码（第536-551行：get_children、阈值判断、set_self_modulate、score_bar_label 显示）
- [x] 3.3 从 `scripts/skill_system.gd` 的 `_reset_dice_panel()` 函数中删除 score_bar 相关代码（第580-584行：get_children、set_self_modulate、score_bar_label 隐藏）

## 4. 为 total_score Label 应用 Score Fire 材质

- [x] 4.1 在 `scenes/main.tscn` 中为 total_score Label 节点添加 score_fire.tres 材质

## 5. 实现 Intensity 计算与驱动

- [x] 5.1 在 `scripts/autoload/current.gd` 的 total_score setter 中添加 intensity 计算逻辑（按绝对分数区间分段线性映射），并调用 `game_manager.total_score.material.set_shader_parameter("intensity", value)` 传入 shader

## 6. 验证

- [ ] 6.1 运行游戏，确认左上角无 score_bar 残留，total_score Label 在不同分数下颜色渐变正确（0分白色、150分金黄、500分橙色、1200分燃烧橙），高分时有脉动/扭曲/glow 效果
- [ ] 6.2 确认 skill_system.gd 中无 score_bar 引用残留，游戏流程（攻击、重置、回合切换）无报错
