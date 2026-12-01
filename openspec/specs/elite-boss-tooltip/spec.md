## Requirements

### Requirement: 精英/Boss史莱姆tooltip格式化
系统 SHALL 将精英/Boss史莱姆的描述文本格式化为BBCode字符串，包含类型标识、击杀条件统一句式（关键词徽章 + 骰型定义澄清）、自身骰面图标。击杀条件 SHALL 采用统一句式"击杀条件：由 N 个或以上的史莱姆组成 X 骰型（骰型定义，需包含自身）"，其中数量 N 与骰型词 SHALL 以徽章样式强调（暗金底 #4a3800 + 金色 #FFD700，与正文同字号、不加粗），形成"金色标签 < 关键词徽章"的视觉层级；括号澄清行 SHALL 以琥珀色（#FFB74D）呈现。五门槛的骰型定义映射 SHALL 为：对子→"点数相同"、顺子→"点数连续"、同色→"颜色相同"、同对→"颜色点数都相同"、同顺→"同色且点数连续"。数量 N SHALL 取该史莱姆实际门槛数（精英 2/3 按类型、BOSS 默认 3 且可被关卡配置覆盖）。tooltip SHALL 另含"自身骰子"行，内嵌与该史莱姆颜色/点数对应的 24×24 骰面图标（dice_{green|red|yellow|blue}_{1-6} 资源），补齐目标颜色锚点信息。

#### Scenario: 格式化精英史莱姆tooltip
- **WHEN** 调用 `TooltipFormatter.format_elite_slime(true, gate_type, gate_count, dice_point, dice_color)`
- **THEN** 输出BBCode字符串 SHALL 包含：红色(#cc0808)"★ 精英史莱姆"标题、击杀条件统一句式（金色"击杀条件："标签 + N 与骰型词的暗金底金徽章）、琥珀色括号定义行、自身骰面图标行

#### Scenario: 格式化Boss史莱姆tooltip
- **WHEN** 调用 `TooltipFormatter.format_elite_slime(false, gate_type, gate_count, dice_point, dice_color)`（is_elite=false表示boss）
- **THEN** 输出BBCode字符串 SHALL 包含：紫色(#AB47BC)"★ BOSS史莱姆"标题、与精英同构的击杀条件句式（N 取 BOSS 门槛数）、琥珀色括号定义行、自身骰面图标行

#### Scenario: 击杀条件句式消除"N连"歧义
- **WHEN** 精英史莱姆门槛为同顺且门槛数为 2（自身骰子红 5 点）
- **THEN** 击杀条件 SHALL 表述为"由 2 个或以上的史莱姆组成同顺骰型（同色且点数连续，需包含自身）"，SHALL NOT 出现"2 连"等可被读作"另外 2 个史莱姆"的表述

#### Scenario: 五门槛骰型定义映射
- **WHEN** 门槛类型分别为对子/顺子/同色/同对/同顺
- **THEN** 括号定义行 SHALL 分别为"点数相同，需包含自身"/"点数连续，需包含自身"/"颜色相同，需包含自身"/"颜色点数都相同，需包含自身"/"同色且点数连续，需包含自身"

#### Scenario: 自身骰面行展示颜色与点数
- **WHEN** 任意精英/BOSS史莱姆 tooltip 渲染（自身骰子为红 5 点）
- **THEN** tooltip SHALL 含"自身骰子"行并内嵌 dice_red_5 骰面图标；颜色或点数不同时图标 SHALL 随之对应

#### Scenario: 徽章视觉层级
- **WHEN** 击杀条件行渲染
- **THEN** 数量 N 与骰型词 SHALL 以暗金底(#4a3800)+金(#FFD700)的徽章样式呈现（与正文同字号、不加粗），与"击杀条件："金色文字标签形成层级区分；其余文字保持普通样式

### Requirement: 精英/Boss tooltip固定位置
系统 SHALL 将精英/Boss史莱姆tooltip显示在史莱姆上方固定位置，而非跟随鼠标移动，与当前行为一致。

#### Scenario: 精英史莱姆tooltip固定位置显示
- **WHEN** 鼠标悬停在精英史莱姆上
- **THEN** tooltip SHALL 显示在史莱姆上方偏移位置（约Vector2(-80, -40)），使用`TooltipManager.show_tooltip_at()`而非`show_tooltip()`

#### Scenario: 鼠标在精英史莱姆上移动时tooltip不跟随
- **WHEN** tooltip已显示在精英史莱姆上方，鼠标在史莱姆范围内移动
- **THEN** tooltip位置 SHALL 保持不变，不跟随鼠标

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

### Requirement: 移除手动Label tooltip实现
slime_small.gd中的`_elite_tooltip_label`手动Label实现 SHALL 被移除，替换为TooltipManager调用。

#### Scenario: 不再创建手动Label节点
- **WHEN** 精英/BOSS史莱姆初始化
- **THEN** 系统 SHALL 不再创建Label节点作为tooltip，不再调用`_create_elite_tooltip()`

#### Scenario: 使用TooltipManager替代
- **WHEN** 鼠标悬停/移出精英史莱姆
- **THEN** 系统 SHALL 调用TooltipManager.show_tooltip_at()/hide_tooltip()而非toggle _elite_tooltip_label.visible
