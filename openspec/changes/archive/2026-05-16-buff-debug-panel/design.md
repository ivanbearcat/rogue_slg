## Context

当前项目是一个Godot 4的rogue-like SLG游戏，主场景为`res://scenes/main.tscn`，根节点为`game_manager`（Node2D，scale=4x4）。游戏有36个BUFF和24+1个DEBUFF，定义在JSON配置文件中。

现有BUFF/DEBUFF应用流程：
1. `game_manager._set_buff(buff_row)` 接收一个字典（来自JSON配置）
2. 通过`load(buff_row["buff_res"]).new(buff_row, self)`创建Buff实例
3. 调用`BuffSystem.callv("set_" + buff_row["buff_type"], [buff, BuffSystem.buff_type.ALWAYS])`注册到BuffSystem

现有UI结构：主场景已有CanvasLayer节点（如`buff_ui`、`debuff_ui`、`shop_ui`等），使用TextureButton作为按钮，通过`pressed`信号连接处理函数。

## Goals / Non-Goals

**Goals:**
- 在main场景下新增一个调试面板，可一键添加任意BUFF/DEBUFF
- 面板居中显示，半透明背景，按钮使用对应icon贴图
- BUFF和DEBUFF分区显示
- 默认可见，可手动隐藏
- 复用现有`_set_buff`逻辑，免费添加（不扣金币）

**Non-Goals:**
- 不修改现有BUFF/DEBUFF系统逻辑
- 不添加移除BUFF的功能（可通过游戏内机制移除）
- 不做运行时动态刷新配置（面板在_ready时一次性加载）
- 不支持boss_debuff（仅1个，且逻辑特殊）

## Decisions

### 1. 面板节点类型：CanvasLayer + Control
**选择**: 使用CanvasLayer作为面板根节点，内含Control容器
**理由**: 主场景已有CanvasLayer模式（buff_ui、debuff_ui、shop_ui等均为CanvasLayer），且CanvasLayer不受父节点scale影响（game_manager scale=4x4），确保UI尺寸正确
**备选**: 直接用Control节点 → 会被4x4 scale放大，需要额外缩放补偿

### 2. 按钮创建方式：代码动态生成
**选择**: 在_ready中读取buff.json和debuff.json，动态创建TextureButton
**理由**: BUFF/DEBUFF数量多（36+24=60个），手动在编辑器中创建不现实；JSON配置可能增减，动态生成可自动适应
**备选**: 在.tscn中手动放置所有按钮 → 维护成本高，新增BUFF时需手动更新

### 3. 布局：GridContainer + ScrollContainer
**选择**: 使用ScrollContainer包裹GridContainer，GridContainer分两行区域（BUFF区/DEBUFF区）
**理由**: 60+个按钮需要滚动支持；GridContainer自动排列，列数固定后自动换行
**备选**: HBoxContainer/VBoxContainer → 无法自动网格排列

### 4. BUFF应用方式：复用game_manager._set_buff
**选择**: 直接调用`game_manager._set_buff(buff_data)`，传入从JSON加载的字典
**理由**: 与商店购买走完全相同的逻辑路径，确保效果一致；无需修改现有代码
**备选**: 自己实现buff创建和注册 → 可能遗漏步骤，行为不一致

### 5. 面板可见性控制：visible属性
**选择**: 默认visible=true，用户在编辑器或运行时设置visible=false隐藏
**理由**: 最简单直接的方式，与现有UI隐藏模式一致（如direction_ui的visible=false）

## Risks / Trade-offs

- **[面板遮挡游戏画面]** → 面板使用半透明背景，且用户可随时隐藏；考虑将面板放在画面底部区域而非正中
- **[动态创建按钮的性能]** → 60+个TextureButton在_ready时一次性创建，性能影响可忽略
- **[JSON配置变更需重启]** → 面板在_ready时加载，新增BUFF需重启游戏才能出现在面板中，对于调试场景可接受
- **[误操作添加DEBUFF]** → 这是调试面板的预期行为，用户需自行注意；可在按钮tooltip中标注"DEBUFF"
