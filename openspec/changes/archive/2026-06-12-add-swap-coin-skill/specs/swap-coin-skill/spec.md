## ADDED Requirements

### Requirement: Swap skill activation
系统SHALL在 `config/coin_skill.json` 中提供 `swap` 金币技能条目，coin_skill_id 为 "swap"，使用费用2，商店费用4。技能图标临时使用 `icon.svg`，光标复用 `mouse_target.png`。

#### Scenario: coin_skill.json 配置
- **WHEN** 游戏加载 coin_skill.json
- **THEN** 包含 coin_skill_id 为 "swap" 的条目，coin_skill_cost=2，coin_skill_shop_cost=4

#### Scenario: 技能图标和光标
- **WHEN** 玩家查看 swap 技能按钮
- **THEN** 技能图标显示 icon.svg 内容
- **WHEN** 玩家激活 swap 技能
- **THEN** 鼠标光标变为 mouse_target.png

### Requirement: Swap skill two-phase selection
系统SHALL实现两阶段目标选择流程。激活技能后进入 SELECT_1 阶段：所有有史莱姆的格子显示蓝色底框(target)，鼠标悬停的格子显示红色底框(attack)。左键选中第1个史莱姆后进入 SELECT_2 阶段：所有有史莱姆的格子显示蓝色底框，鼠标悬停显示红色底框，第1个被选中的史莱姆底框消失并显示选中标记图标。选中第2个史莱姆后全体底框消失，执行交换。

#### Scenario: SELECT_1 阶段显示
- **WHEN** 玩家点击 swap 技能按钮
- **THEN** 鼠标变为目标选取光标，所有有史莱姆的格子显示蓝色底框

#### Scenario: SELECT_1 阶段悬停
- **WHEN** 玩家在 SELECT_1 阶段将鼠标移到有史莱姆的格子上
- **THEN** 该格子显示红色底框

#### Scenario: SELECT_1 阶段选中第1个目标
- **WHEN** 玩家在 SELECT_1 阶段左键点击一个有史莱姆的格子
- **THEN** 该史莱姆的蓝框和红框消失，该史莱姆上方显示选中标记图标，进入 SELECT_2 阶段

#### Scenario: SELECT_2 阶段显示
- **WHEN** 系统进入 SELECT_2 阶段
- **THEN** 所有有史莱姆的格子显示蓝色底框（包括已选中的第1个），第1个被选中的史莱姆上方显示选中标记图标

#### Scenario: SELECT_2 阶段悬停
- **WHEN** 玩家在 SELECT_2 阶段将鼠标移到有史莱姆的格子上
- **THEN** 该格子显示红色底框

#### Scenario: SELECT_2 阶段选中第2个目标
- **WHEN** 玩家在 SELECT_2 阶段左键点击另一个有史莱姆的格子
- **THEN** 全体底框消失，选中标记图标消失，执行交换

#### Scenario: 点击空格子无效果
- **WHEN** 玩家在 SELECT_1 或 SELECT_2 阶段左键点击没有史莱姆的格子
- **THEN** 不发生任何状态变化

### Requirement: Swap skill cancellation
系统SHALL在 SELECT_1 和 SELECT_2 阶段的任意时刻，支持按 ESC 或鼠标右键取消整个技能流程。取消时SHALL清除所有视觉标记（蓝框、红框、选中标记），重置鼠标光标，重置技能按钮状态。

#### Scenario: SELECT_1 阶段 ESC 取消
- **WHEN** 玩家在 SELECT_1 阶段按 ESC 或右键
- **THEN** 所有蓝框和红框消失，鼠标恢复默认，技能按钮弹起

#### Scenario: SELECT_2 阶段 ESC 取消
- **WHEN** 玩家在 SELECT_2 阶段按 ESC 或右键
- **THEN** 所有蓝框和红框消失，第1个选中史莱姆的选中标记图标消失，鼠标恢复默认，技能按钮弹起

### Requirement: Swap execution with animation
系统SHALL在选中第2个目标后执行交换：两个史莱姆同时移动到对方位置，使用 Tween 动画持续1秒。动画期间两个史莱姆可穿越任何障碍。动画期间SHALL禁止玩家操作（action_lock=true）。动画结束后SHALL更新A*碰撞网格。

#### Scenario: 交换动画执行
- **WHEN** 玩家选中第2个史莱姆
- **THEN** 两个史莱姆同时开始向对方位置移动，1秒后到达

#### Scenario: 交换动画穿越障碍
- **WHEN** 两个史莱姆之间有其他史莱姆或障碍
- **THEN** 两个史莱姆依然能穿过障碍完成交换

#### Scenario: 交换期间禁止操作
- **WHEN** 交换动画正在播放
- **THEN** 玩家无法执行任何操作（action_lock=true）

#### Scenario: 交换完成后解锁
- **WHEN** 交换动画播放完毕
- **THEN** action_lock 恢复为 false，A*碰撞网格更新

### Requirement: Swap skill consumption
系统SHALL在交换完成后消耗该技能，标记本关已使用，禁用对应技能按钮和图标。交换后鼠标SHALL恢复默认状态。

#### Scenario: 交换完成后技能消耗
- **WHEN** 交换动画完成
- **THEN** swap 技能标记为已使用，按钮禁用，图标变暗，鼠标恢复默认

### Requirement: Selected marker on slime
每个史莱姆场景SHALL在 Area2D 下包含一个 `selected_marker` Sprite2D 子节点，默认隐藏。选中标记图标使用 `icon.svg`，显示在史莱姆上方偏移位置。选中标记仅由 swap 技能控制显示/隐藏。

#### Scenario: 选中标记默认隐藏
- **WHEN** 史莱姆正常生成
- **THEN** selected_marker 不可见

#### Scenario: 选中标记显示
- **WHEN** swap 技能 SELECT_1 阶段选中该史莱姆
- **THEN** selected_marker 变为可见，显示在史莱姆上方

#### Scenario: 选中标记隐藏
- **WHEN** swap 技能被取消或交换执行完成
- **THEN** selected_marker 变为不可见

### Requirement: Swap target includes elite and boss
系统SHALL允许精英和BOSS史莱姆作为交换目标。

#### Scenario: 选择精英史莱姆
- **WHEN** 玩家在 swap 技能选择阶段点击精英史莱姆
- **THEN** 精英史莱姆可被选中作为交换目标

#### Scenario: 选择BOSS史莱姆
- **WHEN** 玩家在 swap 技能选择阶段点击BOSS史莱姆
- **THEN** BOSS史莱姆可被选中作为交换目标
