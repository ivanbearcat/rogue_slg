## 1. 创建脚本文件

- [x] 1.1 创建 `res://scripts/ui/buff_debug_panel.gd` 脚本，实现以下功能：
  - extends CanvasLayer
  - _ready 中加载 `config/buff.json`、`config/debuff.json`、`config/boss_debuff.json`
  - 动态构建UI：半透明ColorRect背景 → VBoxContainer → "BUFF调试面板" Label → "BUFF" Label + GridContainer → "DEBUFF" Label + GridContainer
  - 为每个buff/debuff JSON条目创建 TextureButton，设置texture_normal为对应icon，设置tooltip_text
  - 按钮pressed信号连接到 `_on_buff_button_pressed(buff_data: Dictionary)` 回调
  - 回调中调用 `game_manager._set_buff(buff_data)` 添加效果
  - 面板居中锚定，GridContainer设置合理列数（8列）和按钮尺寸（32x32）

## 2. 修改主场景

- [x] 2.1 在 `res://scenes/main.tscn` 的根节点 game_manager 下添加 buff_debug_panel 节点（CanvasLayer类型），挂载 `res://scripts/ui/buff_debug_panel.gd` 脚本，默认visible=true

## 3. 验证

- [x] 3.1 运行游戏，确认面板正确显示所有BUFF和DEBUFF按钮，按钮图标正确
- [x] 3.2 点击若干BUFF和DEBUFF按钮，确认效果正确添加到游戏中（buff_container/debuff_container中出现对应icon）
- [x] 3.3 确认面板可手动隐藏（编辑器中设置visible=false后运行，面板不显示）
- [x] 3.4 确认面板不受game_manager 4x4缩放影响，按钮尺寸正常
