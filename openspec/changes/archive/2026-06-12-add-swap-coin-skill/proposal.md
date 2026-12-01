## Why

当前金币技能（重掷、吹风、骰子调整等）都是对单个史莱姆的属性修改或全场位移，缺少一种精准的、玩家可控的位置交换手段。玩家常遇到"差一个同色就能组成骰型"但无法调整已有史莱姆布局的困境。新增位置交换技能可以让玩家通过互换两个史莱姆的物理位置来主动构建骰型组合，增加策略深度和操控感。

## What Changes

- 新增金币技能 `swap`（位置交换）：选择2个史莱姆互换物理位置，颜色和点数随史莱姆移动
- 新增两阶段目标选择交互：先选第1个目标（出现选中标记），再选第2个目标完成交换
- 新增选中标记视觉效果：被选中的史莱姆上方显示标记图标（Sprite2D 子节点方式）
- 新增交换动画：两个史莱姆同时移动到对方位置，持续1秒，可穿越障碍，期间禁止操作
- 支持全流程 ESC/右键取消
- 目标包含精英/BOSS史莱姆

## Capabilities

### New Capabilities
- `swap-coin-skill`: 金币技能-位置交换的完整交互流程、两阶段选择状态机、交换执行逻辑与动画

### Modified Capabilities
- `coin-skill-usage`: 新增 swap 技能的使用流程，CursorManager/coin_skill_system/grid 需支持新的两阶段鼠标状态

## Impact

- `config/coin_skill.json`: 新增 swap 技能配置
- `scripts/coin_skill_system.gd`: 新增 swap/swap_clicked 事件处理，两阶段选择逻辑
- `scripts/autoload/cursor_manager.gd`: 添加 swap 鼠标光标映射
- `scripts/grid.gd`: mouse_entered/exited 新增 swap 分支
- `scripts/slime_small.gd`: 新增选中标记节点引用
- `scenes/slime_small*.tscn` (4个): Area2D 下新增选中标记 Sprite2D 子节点
