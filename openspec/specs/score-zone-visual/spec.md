## Purpose

规约得分预告数字（score_bar_label）的区段视觉：score_bar 旧 UI 的移除、区段字号/字色、弹跳缩放动画、1000+ 燃烧区段特效与面板重置时的视觉状态清除。

## Requirements

### Requirement: Score bar removal
系统 SHALL 删除 score_bar（HBoxContainer）及其 8 个 TextureRect 子节点的场景定义。系统 SHALL 删除 game_manager.gd 中对 score_bar 的 @onready 引用。系统 SHALL 删除 skill_system.gd 中所有操作 score_bar 的代码（包括 _show_dice_panel 和 _reset_dice_panel 中的 score_bar 相关行）。系统 SHALL 删除 main.tscn 中 score_bar.png 的 ext_resource 引用及关联的 8 个 AtlasTexture 子资源。系统 SHALL 保留 res://images/score_bar.png 图片文件。

#### Scenario: score_bar node removed from scene
- **WHEN** main.tscn 加载时
- **THEN** 场景树中不存在名为 "score_bar" 的 HBoxContainer 节点

#### Scenario: score_bar code references removed
- **WHEN** game_manager.gd 编译时
- **THEN** 不存在对 score_bar 变量的引用

#### Scenario: score_bar image file preserved
- **WHEN** 检查 res://images/ 目录
- **THEN** score_bar.png 文件仍然存在

### Requirement: Score zone font size
系统 SHALL 根据攻击分值所属区段，使用 `add_theme_font_size_override("font_size", N)` 设置 score_bar_label 的字体大小：

| 区段 | 字体大小 |
|------|---------|
| 0-99 | 16px |
| 100-299 | 20px |
| 300-999 | 28px |
| 1000+ | 36px |

#### Scenario: Low score zone font size
- **WHEN** 攻击得分为 50（属于 0-99 区段）
- **THEN** score_bar_label 的 font_size override 为 16

#### Scenario: High score zone font size
- **WHEN** 攻击得分为 1200（属于 1000+ 区段）
- **THEN** score_bar_label 的 font_size override 为 36

### Requirement: Score zone font color
系统 SHALL 根据攻击分值所属区段，使用 `add_color_override("font_color", Color)` 设置 score_bar_label 的字体颜色：

| 区段 | 颜色 | 色值 |
|------|------|------|
| 0-99 | 浅灰白 | #C8C8C8 |
| 100-299 | 金黄 | #FFD700 |
| 300-999 | 橙红 | #FF6B35 |
| 1000+ | 火焰红 | #FF2200 |

#### Scenario: Medium score zone color
- **WHEN** 攻击得分为 200（属于 100-299 区段）
- **THEN** score_bar_label 的 font_color override 为 #FFD700（金黄色）

#### Scenario: Maximum score zone color
- **WHEN** 攻击得分为 3000（属于 1000+ 区段）
- **THEN** score_bar_label 的 font_color override 为 #FF2200（火焰红）

### Requirement: Score zone bounce animation
系统 SHALL 在分数出现时播放 Tween 弹跳缩放动画。动画为两段式：先放大到目标倍率，再回弹到 1.0。区段越高弹跳幅度越大：

| 区段 | 放大目标 | 放大时间 | 回弹时间 |
|------|---------|---------|---------|
| 0-99 | 1.1 | 0.08s | 0.12s |
| 100-299 | 1.2 | 0.1s | 0.15s |
| 300-999 | 1.35 | 0.1s | 0.15s |
| 1000+ | 1.5 | 0.12s | 0.18s |

#### Scenario: Score appears with bounce animation
- **WHEN** 攻击得分为 500（属于 300-999 区段）
- **THEN** score_bar_label 先在 0.1s 内缩放到 1.35 倍，再在 0.15s 内回弹到 1.0 倍

#### Scenario: Rapid score switching cancels previous animation
- **WHEN** 前一个分数的弹跳动画正在播放，且新的分数触发 _show_dice_panel
- **THEN** 前一个 Tween 被 kill，新分数的弹跳动画从头开始

### Requirement: Burning shader for 1000+ scores
系统 SHALL 在 1000+ 区段时为 score_bar_label 赋予燃烧 ShaderMaterial，复用项目已有的 `addons/vfx_library/shaders/burning.gdshader`。系统 SHALL 通过 `score_bar_label.material = burning_material` 启用特效，通过 `score_bar_label.material = null` 关闭特效。

#### Scenario: 1000+ score enables burning shader
- **WHEN** 攻击得分为 1500（属于 1000+ 区段）
- **THEN** score_bar_label.material 不为 null，且 shader 产生火焰颜色混合和热浪扭曲效果

#### Scenario: Sub-1000 score disables burning shader
- **WHEN** 攻击得分为 500（属于 300-999 区段）
- **THEN** score_bar_label.material 为 null，无燃烧特效

### Requirement: Score panel reset clears visual state
系统 SHALL 在 _reset_dice_panel 调用时，将 score_bar_label 的视觉状态完全重置：font_size override 清除、font_color override 清除、material 设为 null、scale 设为 Vector2(1,1)、文字清空、节点隐藏。

#### Scenario: Reset clears all visual overrides
- **WHEN** _reset_dice_panel 被调用
- **THEN** score_bar_label 的 font_size 恢复默认、font_color 恢复默认、material 为 null、scale 为 (1,1)、text 为空、visible 为 false
