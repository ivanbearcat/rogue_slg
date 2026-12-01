## 1. 删除 score_bar

- [x] 1.1 删除 main.tscn 中 score_bar 节点（HBoxContainer）及其 8 个 TextureRect 子节点
- [x] 1.2 删除 main.tscn 中 score_bar.png 的 ext_resource 引用及 8 个 AtlasTexture 子资源
- [x] 1.3 删除 game_manager.gd 中 `@onready var score_bar: HBoxContainer = %score_bar`
- [x] 1.4 删除 skill_system.gd 中 _show_dice_panel() 的 score_bar 相关代码（536-549行：score_bar_child_array、iter_times、thresholds、score_bar_child_array[num].set_self_modulate）
- [x] 1.5 删除 skill_system.gd 中 _reset_dice_panel() 的 score_bar 相关代码（580-582行：score_bar_child_array、child.set_self_modulate）

## 2. 创建燃烧 ShaderMaterial 资源

- [x] 2.1 创建 shaders/score_burn_material.tres，引用 addons/vfx_library/shaders/burning.gdshader，设置 burn_amount=0.7，配置 NoiseTexture2D 作为 distortion_texture，设置 fire_color1=#FFE033、fire_color2=#FF3300

## 3. 重构分值显示逻辑

- [x] 3.1 在 game_manager.gd 中添加 `@onready var score_burn_material: ShaderMaterial = preload("res://shaders/score_burn_material.tres")` 引用
- [x] 3.2 在 skill_system.gd 中添加分值区段判断辅助函数 `_get_score_zone(score)` 返回 0-3 的区段索引
- [x] 3.3 在 skill_system.gd 中添加区段视觉配置函数 `_apply_score_visual(score)`，根据区段设置 font_size（add_theme_font_size_override）、font_color（add_color_override）、material（null 或 score_burn_material）
- [x] 3.4 在 skill_system.gd 中添加弹跳动画函数 `_play_score_bounce(score)`，根据区段设置不同弹跳幅度，调用前先 kill 已有 tween
- [x] 3.5 重写 _show_dice_panel() 中的分值显示部分：调用 _apply_score_visual(score) + _play_score_bounce(score) + label.show()
- [x] 3.6 重写 _reset_dice_panel() 中的分值重置部分：清除 font_size override、清除 font_color override、material=null、scale=(1,1)、text=""、hide()

## 4. 验证

- [x] 4.1 运行游戏，确认 score_bar 节点已消失，score_bar_label 正常显示
- [x] 4.2 测试 4 个区段的视觉表现：0-99 浅灰16px、100-299 金黄20px、300-999 橙红28px、1000+ 火焰红36px+燃烧shader
- [x] 4.3 测试弹跳动画：各区段弹跳幅度递增，快速切换攻击目标时动画正确重置
- [x] 4.4 测试 _reset_dice_panel：所有视觉 override 清除，label 隐藏，无残留 shader
