## MODIFIED Requirements

### Requirement: 金币技能系统适配
coin_skill_system.gd SHALL 新增 swap 和 swap_clicked 的事件订阅和函数，实现两阶段选择逻辑。grid.gd SHALL 在 mouse_entered/exited 的 match 中新增 "swap" 分支，逻辑与 "reroll_dice" 相同。CursorManager.change_cursor() SHALL 添加 "swap" 映射到 mouse_target.png。

#### Scenario: EventBus 事件订阅
- **WHEN** coin_skill_system._ready() 执行
- **THEN** 订阅 "swap" 和 "swap_clicked" 事件

#### Scenario: grid.gd match case
- **WHEN** grid.gd 处理 "swap" 鼠标状态的 mouse_entered
- **THEN** 如果当前格子有史莱姆，显示红色底框(attack)

#### Scenario: grid.gd mouse_exited
- **WHEN** grid.gd 处理 "swap" 鼠标状态的 mouse_exited
- **THEN** 触发 hide_skill_attack 事件隐藏红框

#### Scenario: CursorManager swap 光标
- **WHEN** CursorManager.change_cursor("swap") 被调用
- **THEN** 鼠标光标变为 mouse_target.png，Current.mouse_status 设为 "swap"
