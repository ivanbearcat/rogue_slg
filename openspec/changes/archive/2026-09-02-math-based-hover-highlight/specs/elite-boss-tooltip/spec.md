## MODIFIED Requirements

### Requirement: Elite slime tooltip
系统 SHALL 在玩家悬停到精英史莱姆所在的格子时显示 tooltip。悬停判定 SHALL 由悬停追踪器按"鼠标所在格上存在该史莱姆"解析（渲染帧数学换算），SHALL NOT 依赖史莱姆 Area2D 的 `mouse_entered` 信号。tooltip SHALL 使用TooltipManager和BBCode RichTextLabel渲染，显示：(1) 精英标识，(2) 所需骰型门槛（如"需要: 3个对子"），(3) 骰子点数和颜色。tooltip SHALL 显示在史莱姆上方固定位置。

#### Scenario: Hovering over elite slime
- **WHEN** 玩家鼠标悬停在精英史莱姆所在的格子（含该格任意像素）
- **THEN** tooltip SHALL 通过TooltipManager.show_tooltip_at()在史莱姆上方显示BBCode格式化内容，包含精英标识、门槛类型、骰子信息

#### Scenario: Moving mouse away from elite slime
- **WHEN** 鼠标移出精英史莱姆所在格子
- **THEN** tooltip SHALL 通过TooltipManager.hide_tooltip()隐藏

### Requirement: Boss slime tooltip
系统 SHALL 在玩家悬停到BOSS史莱姆所在的格子时显示 tooltip。悬停判定 SHALL 由悬停追踪器按"鼠标所在格上存在该史莱姆"解析（渲染帧数学换算），SHALL NOT 依赖史莱姆 Area2D 的 `mouse_entered` 信号。tooltip SHALL 使用TooltipManager和BBCode RichTextLabel渲染，显示：(1) BOSS标识，(2) 所需骰型门槛，(3) 骰子点数和颜色。tooltip SHALL 显示在史莱姆上方固定位置。

#### Scenario: Hovering over boss slime
- **WHEN** 玩家鼠标悬停在BOSS史莱姆所在的格子（含该格任意像素）
- **THEN** tooltip SHALL 通过TooltipManager.show_tooltip_at()在史莱姆上方显示BBCode格式化内容，包含BOSS标识、门槛类型、骰子信息

#### Scenario: Moving mouse away from boss slime
- **WHEN** 鼠标移出BOSS史莱姆所在格子
- **THEN** tooltip SHALL 通过TooltipManager.hide_tooltip()隐藏
