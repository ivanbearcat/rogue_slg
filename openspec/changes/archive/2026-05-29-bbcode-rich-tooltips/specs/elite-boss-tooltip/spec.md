## ADDED Requirements

### Requirement: 精英/Boss史莱姆tooltip格式化
系统 SHALL 将精英/Boss史莱姆的描述文本格式化为BBCode字符串，包含类型标识、门槛信息着色、骰子信息。

#### Scenario: 格式化精英史莱姆tooltip
- **WHEN** 调用 `TooltipFormatter.format_elite_slime(true, gate_type, gate_count, dice_point, dice_color)`
- **THEN** 输出BBCode字符串 SHALL 包含：红色(#cc0808)"★ 精英史莱姆"标题、金色(#FFD700)门槛类型描述（如"需要: 3个对子"）、粗体骰子点数

#### Scenario: 格式化Boss史莱姆tooltip
- **WHEN** 调用 `TooltipFormatter.format_elite_slime(false, gate_type, gate_count, dice_point, dice_color)`（is_elite=false表示boss）
- **THEN** 输出BBCode字符串 SHALL 包含：紫色(#AB47BC)"★ BOSS史莱姆"标题、金色门槛类型描述、粗体骰子点数

### Requirement: 精英/Boss tooltip固定位置
系统 SHALL 将精英/Boss史莱姆tooltip显示在史莱姆上方固定位置，而非跟随鼠标移动，与当前行为一致。

#### Scenario: 精英史莱姆tooltip固定位置显示
- **WHEN** 鼠标悬停在精英史莱姆上
- **THEN** tooltip SHALL 显示在史莱姆上方偏移位置（约Vector2(-80, -40)），使用`TooltipManager.show_tooltip_at()`而非`show_tooltip()`

#### Scenario: 鼠标在精英史莱姆上移动时tooltip不跟随
- **WHEN** tooltip已显示在精英史莱姆上方，鼠标在史莱姆范围内移动
- **THEN** tooltip位置 SHALL 保持不变，不跟随鼠标

## MODIFIED Requirements

### Requirement: Elite slime tooltip
系统 SHALL 显示tooltip当玩家悬停在精英史莱姆上。tooltip SHALL 使用TooltipManager和BBCode RichTextLabel渲染，显示：(1) 精英标识，(2) 所需骰型门槛（如"需要: 3个对子"），(3) 骰子点数和颜色。tooltip SHALL 显示在史莱姆上方固定位置。

#### Scenario: Hovering over elite slime
- **WHEN** 玩家鼠标悬停在精英史莱姆上
- **THEN** tooltip SHALL 通过TooltipManager.show_tooltip_at()在史莱姆上方显示BBCode格式化内容，包含精英标识、门槛类型、骰子信息

#### Scenario: Moving mouse away from elite slime
- **WHEN** 鼠标移出精英史莱姆
- **THEN** tooltip SHALL 通过TooltipManager.hide_tooltip()隐藏

### Requirement: Boss slime tooltip
系统 SHALL 显示tooltip当玩家悬停在BOSS史莱姆上。tooltip SHALL 使用TooltipManager和BBCode RichTextLabel渲染，显示：(1) BOSS标识，(2) 所需骰型门槛，(3) 骰子点数和颜色。tooltip SHALL 显示在史莱姆上方固定位置。

#### Scenario: Hovering over boss slime
- **WHEN** 玩家鼠标悬停在BOSS史莱姆上
- **THEN** tooltip SHALL 通过TooltipManager.show_tooltip_at()在史莱姆上方显示BBCode格式化内容，包含BOSS标识、门槛类型、骰子信息

#### Scenario: Moving mouse away from boss slime
- **WHEN** 鼠标移出BOSS史莱姆
- **THEN** tooltip SHALL 通过TooltipManager.hide_tooltip()隐藏

### Requirement: 移除手动Label tooltip实现
slime_small.gd中的`_elite_tooltip_label`手动Label实现 SHALL 被移除，替换为TooltipManager调用。

#### Scenario: 不再创建手动Label节点
- **WHEN** 精英/BOSS史莱姆初始化
- **THEN** 系统 SHALL 不再创建Label节点作为tooltip，不再调用`_create_elite_tooltip()`

#### Scenario: 使用TooltipManager替代
- **WHEN** 鼠标悬停/移出精英史莱姆
- **THEN** 系统 SHALL 调用TooltipManager.show_tooltip_at()/hide_tooltip()而非toggle _elite_tooltip_label.visible
