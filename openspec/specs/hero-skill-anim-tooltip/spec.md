# Hero Skill Anim Tooltip

## Purpose

让悬浮英雄技能按钮时弹出的 tooltip 与 BUFF tooltip 同款风格，内含循环播放的技能演示帧动画，使玩家无需记忆即可理解技能效果；动画参数由行数据驱动，无动画素材的技能自动退化为纯文本占位。

## Requirements

### Requirement: 技能 hover 弹出动画 tooltip
鼠标悬浮已接入的英雄技能按钮图标区（skill_1/2/3 图标框整体，见设计 D6） SHALL 在鼠标位置附近弹出技能 tooltip，内容包含技能名称、描述文本与动画播放区，并按既有 tooltip 纪律做视口边界自适应定位；鼠标移出 SHALL 关闭该 tooltip。

#### Scenario: 悬浮已配置动画的技能
- **WHEN** 鼠标进入配置了动画行数据的技能图标区（如士兵技能1）
- **THEN** 在鼠标附近弹出技能 tooltip，显示名称、描述与动画播放区，位置不超出视口边界
- **WHEN** 鼠标移出该图标区
- **THEN** 技能 tooltip 关闭

#### Scenario: 显示期间位置固定
- **WHEN** tooltip 已显示且鼠标继续移动（不离开按钮）
- **THEN** tooltip 保持初始出现位置不变，动画在原位持续播放

#### Scenario: 无能量禁用态的技能
- **WHEN** 技能处于无能量禁用态（如士兵技能3被"需要能量"遮罩覆盖、点击被拦截）
- **THEN** 悬浮其图标区仍 SHALL 弹出技能 tooltip（tooltip 不受禁用态影响）

### Requirement: 动画循环播放
技能 tooltip 的动画区 SHALL 按行数据提供的帧动画参数，在弹出后从起始帧开始、按配置帧率连续播放至结束帧并循环；第4行尾部的空帧（配置范围外）SHALL 不参与播放。

#### Scenario: 完整循环播放
- **WHEN** 技能 tooltip 处于显示状态
- **THEN** 动画从配置的起始帧连续播放至结束帧后回到起始帧循环，播放速率与配置帧率一致
- **WHEN** 素材包含配置帧范围之外的空白帧
- **THEN** 这些帧不出现在播放序列中

### Requirement: 动画参数数据驱动与占位退化
技能的名称、描述与动画参数 SHALL 来自技能行数据；行数据缺少动画字段时 SHALL 自动退化为仅含名称与描述的纯文本占位 tooltip，且不产生运行时错误。

#### Scenario: 配置了动画素材的技能
- **WHEN** 行数据包含完整的动画字段（sheet 路径、网格、帧范围、帧率等）
- **THEN** 悬浮对应按钮时动画区按该 sheet 播放

#### Scenario: 暂无动画素材的技能
- **WHEN** 行数据不含动画字段（如士兵技能2、技能3）
- **THEN** 悬浮对应按钮时显示仅文字的技能 tooltip，无动画区

### Requirement: 同一时刻仅一个 tooltip 可见
技能 tooltip 与既有文本 tooltip（BUFF/coin 技能/商店）SHALL 互斥：任意时刻至多一个 tooltip popup 可见。

#### Scenario: 从 BUFF 图标移动到技能按钮
- **WHEN** BUFF 文本 tooltip 正在显示，随后鼠标移至技能按钮上
- **THEN** 文本 tooltip 关闭，技能 tooltip 显示，同屏不叠加

### Requirement: 隐藏时暂停动画
技能 tooltip 关闭时动画 SHALL 停止播放；再次显示时 SHALL 从起始帧重新播放。

#### Scenario: 移出后暂停、重入后重播
- **WHEN** 鼠标移出技能按钮使 tooltip 关闭
- **THEN** 动画停止（不再消耗更新）
- **WHEN** 鼠标再次悬浮同一按钮
- **THEN** 动画从起始帧开始播放

### Requirement: 不出现原生提示双显
接入技能 tooltip 的按钮 SHALL 不再展示 Godot 原生 tooltip 窗口，悬浮时仅显示技能 tooltip。

#### Scenario: 悬浮接入按钮无双提示
- **WHEN** 鼠标悬浮已接入技能 tooltip 的按钮（原 `tooltip_text` 已配置过的按钮）
- **THEN** 屏幕上仅出现技能 tooltip，无原生窗口提示
