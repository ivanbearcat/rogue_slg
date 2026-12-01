## Why

当前左上角的 score_bar（8段条形图）视觉效果单一，且与 score_bar_label 的文字分值显示功能重叠。score_bar_label 目前只显示纯白色数字，缺乏对高分的视觉冲击力反馈。玩家在攻击预览时，无法从视觉上直观感受到低分与高分的差异，削弱了骰子组合带来的成就感。

## What Changes

- **BREAKING** 删除 score_bar（HBoxContainer 及其 8 个 TextureRect 子节点）及相关显示逻辑代码
- 删除 game_manager.gd 中 score_bar 的 @onready 引用
- 删除 main.tscn 中 score_bar 的 ext_resource 引用（图片文件保留）
- 重构 score_bar_label 显示逻辑：根据分值区段（0-99、100-299、300-999、1000+）动态设置字体颜色、大小
- 新增分值区段过渡动画（Tween 弹跳缩放），区段越高弹跳幅度越大
- 新增 1000+ 区段的燃烧 shader 特效，复用项目已有的 burning.gdshader
- 新增 ShaderMaterial 开关机制：非燃烧区段 material=null，燃烧区段启用

## Capabilities

### New Capabilities
- `score-zone-visual`: 分值区段视觉分级系统——根据攻击得分动态切换 score_bar_label 的字体颜色、字体大小、弹跳动画幅度，以及 1000+ 区段的燃烧 shader 特效

### Modified Capabilities

## Impact

- **场景文件** `scenes/main.tscn`：删除 score_bar 节点树及关联子资源/外部资源引用
- **脚本** `scripts/game_manager.gd`：删除 score_bar 引用，新增燃烧 ShaderMaterial 引用
- **脚本** `scripts/skill_system.gd`：重写 `_show_dice_panel()` 和 `_reset_dice_panel()` 中的分值显示逻辑
- **着色器** 复用 `addons/vfx_library/shaders/burning.gdshader`，可能需要新建 ShaderMaterial .tres 资源
