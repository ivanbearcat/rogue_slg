## Purpose

定义金币技能的使用契约：技能使用不消耗金币、每个技能每关限用一次、按钮状态反映可用性,以及技能配置(dice_adjust/swap)与系统事件的适配规则。

## Requirements

### Requirement: Coin skill usage is free
The system SHALL NOT deduct gold when a coin skill is used. All coin skills in the skill bar are activated without any gold cost.

#### Scenario: Using a skill does not cost gold
- **WHEN** the player activates any coin skill from the skill bar
- **THEN** the player's gold total remains unchanged

### Requirement: Coin skill can be used once per stage
The system SHALL allow each coin skill to be used at most once per stage (across all 10 rounds). After a skill is used, it SHALL be disabled until the next stage's shop phase resets it.

#### Scenario: Skill available at stage start
- **WHEN** a new stage begins and the shop phase ends
- **THEN** all coin skills in the skill bar are enabled and available for use

#### Scenario: Skill disabled after use
- **WHEN** the player uses a coin skill
- **THEN** that specific skill button becomes disabled and cannot be used again in the current stage

#### Scenario: Other skills remain available
- **WHEN** the player uses one coin skill
- **THEN** other coin skills in the skill bar that have not been used this stage remain enabled

#### Scenario: Skills reset at next stage
- **WHEN** a new stage begins (after the shop phase)
- **THEN** all coin skills in the skill bar are re-enabled regardless of whether they were used in the previous stage

### Requirement: Skill bar button state reflects usage
The system SHALL visually indicate whether a coin skill has been used this stage. Used skills SHALL appear disabled/dimmed; unused skills SHALL appear enabled/bright.

#### Scenario: Visual feedback for used skill
- **WHEN** a coin skill has been used this stage
- **THEN** the skill button appears visually disabled (dimmed/grayed out)

#### Scenario: Visual feedback for available skill
- **WHEN** a coin skill has not been used this stage
- **THEN** the skill button appears visually enabled (bright/normal)

### Requirement: dice_adjust 替换原有技能
系统SHALL将 dice_add_1 和 dice_sub_1 从 coin_skill.json 中移除，替换为单一 dice_adjust 条目。dice_adjust 的 coin_skill_id 为 "dice_adjust"，价格2，商店价格4。

#### Scenario: coin_skill.json 配置
- **WHEN** 游戏加载 coin_skill.json
- **THEN** 不包含 dice_add_1 和 dice_sub_1 条目，包含 dice_adjust 条目

### Requirement: 金币技能系统适配
coin_skill_system.gd SHALL 移除 dice_add_1/dice_sub_1 的事件订阅和函数，替换为 dice_adjust 的事件订阅和函数。grid.gd SHALL 合并对应的 match case 分支。

#### Scenario: EventBus 事件订阅
- **WHEN** coin_skill_system._ready() 执行
- **THEN** 订阅 "dice_adjust" 和 "dice_adjust_clicked" 事件，不再订阅 "dice_add_1"/"dice_sub_1" 相关事件

#### Scenario: grid.gd match case
- **WHEN** grid.gd 处理技能类型
- **THEN** dice_add_1 和 dice_sub_1 的 match case 合并为 dice_adjust

### Requirement: 金币技能系统适配（swap）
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

### Requirement: 英雄行走中金币技能不响应
系统 SHALL 在英雄行走中(移动路径未走完)时忽略金币技能的触发,无论触发来自按钮点击还是快捷键。被忽略的触发 SHALL NOT 打断行走、SHALL NOT 进入技能瞄准模式(不更换鼠标光标、不显示技能目标框),并 SHALL 将金币技能按钮的按下态复位为未装填视觉。英雄 SHALL 继续沿路径行走直至走完。

#### Scenario: 行走中点击金币技能按钮
- **WHEN** 英雄正沿移动路径行走(路径未清空)时,玩家点击某个金币技能按钮
- **THEN** 英雄保持原状态继续行走至目的地,位置不中断
- **AND** 不发出该金币技能的事件,鼠标光标与瞄准模式不变
- **AND** 该金币技能按钮的按下态被复位,呈现未装填视觉

#### Scenario: 行走中按快捷键
- **WHEN** 英雄正沿移动路径行走时,玩家按下金币技能按钮绑定的快捷键
- **THEN** 行为与行走中点击一致:不打断行走,技能不触发,按钮按下态被复位

#### Scenario: 行走结束后恢复正常
- **WHEN** 英雄走完移动路径后,玩家点击或按快捷键触发金币技能
- **THEN** 金币技能按既有流程正常进入瞄准/生效状态

#### Scenario: 被拦截的触发不消耗技能
- **WHEN** 行走中的金币技能触发被忽略
- **THEN** 该金币技能的本关一次性使用标记不变,按钮不禁用,本关仍可正常使用
