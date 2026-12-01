## ADDED Requirements

### Requirement: BBCode Tooltip Popup Component
系统 SHALL 提供一个自定义tooltip弹窗场景（`tooltip_popup.tscn`），结构为 PanelContainer + MarginContainer + RichTextLabel，替代Godot原生TooltipLabel渲染，支持BBCode富文本显示。

#### Scenario: BBCode tooltip正确渲染颜色标签
- **WHEN** tooltip弹窗的RichTextLabel接收BBCode `[color=#0fff5b]+1[/color]` 文本
- **THEN** tooltip弹窗中的"+1"文本 SHALL 显示为绿色(#0fff5b)

#### Scenario: BBCode tooltip正确渲染图标标签
- **WHEN** tooltip弹窗的RichTextLabel接收BBCode `[img=24]res://images/buff_icon/slime_plus_one.png[/img]` 文本
- **THEN** tooltip弹窗 SHALL 显示24px大小的buff图标

#### Scenario: BBCode tooltip正确渲染粗体标签
- **WHEN** tooltip弹窗的RichTextLabel接收BBCode `[b]标签名[/b]` 文本
- **THEN** tooltip弹窗中的"标签名"文本 SHALL 显示为粗体

### Requirement: Tooltip触发机制
系统 SHALL 通过TooltipManager Autoload管理tooltip的显示和隐藏。调用方在mouse_enter信号中调用`TooltipManager.show_tooltip()`，在mouse_exit信号中调用`TooltipManager.hide_tooltip()`。

#### Scenario: 鼠标悬停显示tooltip
- **WHEN** 节点的mouse_enter信号触发并调用 `TooltipManager.show_tooltip(node, bbcode_text)`
- **THEN** tooltip弹窗 SHALL 在节点附近位置显示，包含BBCode渲染后的内容

#### Scenario: 鼠标移出隐藏tooltip
- **WHEN** 节点的mouse_exit信号触发并调用 `TooltipManager.hide_tooltip()`
- **THEN** tooltip弹窗 SHALL 立即隐藏

### Requirement: Tooltip位置自适应
系统 SHALL 自动调整tooltip弹窗位置，确保不超出viewport边界。

#### Scenario: Tooltip右侧超出屏幕
- **WHEN** tooltip节点位于屏幕右侧，tooltip弹窗宽度会导致超出viewport右边界
- **THEN** tooltip弹窗 SHALL 向左偏移显示，确保完全在屏幕内

#### Scenario: Tooltip下方超出屏幕
- **WHEN** tooltip节点位于屏幕底部，tooltip弹窗高度会导致超出viewport下边界
- **THEN** tooltip弹窗 SHALL 向上偏移显示，确保完全在屏幕内

### Requirement: Tooltip视觉风格一致
系统 SHALL 保持与现有tooltip.tres主题一致的视觉风格：黑色半透明背景、白色边框、8px圆角。

#### Scenario: 新tooltip弹窗视觉风格
- **WHEN** BBCode tooltip弹窗显示
- **THEN** 弹窗背景 SHALL 为黑色半透明(0.98透明度)，白色3px边框，8px圆角

### Requirement: Tooltip内容自适应大小
系统 SHALL 根据BBCode文本内容自动调整tooltip弹窗大小，文本不截断、不溢出。

#### Scenario: 长文本tooltip自适应
- **WHEN** tooltip的BBCode文本内容较长（超过200字符）
- **THEN** tooltip弹窗 SHALL 自动扩展高度以完整显示所有内容，同时限制最大宽度不超过viewport宽度的60%

### Requirement: TooltipManager单例
系统 SHALL 提供TooltipManager autoload单例，集中管理tooltip弹窗的创建、显示、隐藏，避免每个节点各自创建popup。

#### Scenario: 全局唯一tooltip popup
- **WHEN** 鼠标从节点A移到节点B，两个节点都有BBCode tooltip
- **THEN** 节点A的tooltip SHALL 先隐藏，然后节点B的tooltip SHALL 显示，同一时刻最多只有一个tooltip弹窗

#### Scenario: 调用TooltipManager显示tooltip
- **WHEN** 任意代码调用 `TooltipManager.show_tooltip(node, bbcode_text)`
- **THEN** 系统 SHALL 在节点附近显示包含该BBCode文本的tooltip弹窗

#### Scenario: 调用TooltipManager在指定位置显示tooltip
- **WHEN** 任意代码调用 `TooltipManager.show_tooltip_at(position, bbcode_text)`
- **THEN** 系统 SHALL 在指定全局位置显示包含该BBCode文本的tooltip弹窗

### Requirement: RichTooltip脚本组件
系统 SHALL 提供RichTooltip脚本组件，可挂载到Control节点上，自动监听mouse_enter/mouse_exit信号并调用TooltipManager，简化tooltip绑定。

#### Scenario: RichTooltip自动触发
- **WHEN** 挂载了RichTooltip脚本的节点被鼠标悬停
- **THEN** RichTooltip SHALL 自动调用TooltipManager.show_tooltip显示BBCode tooltip

#### Scenario: RichTooltip自动隐藏
- **WHEN** 鼠标移出挂载了RichTooltip脚本的节点
- **THEN** RichTooltip SHALL 自动调用TooltipManager.hide_tooltip

#### Scenario: RichTooltip设置内容
- **WHEN** 调用 `node.set_rich_tooltip(bbcode_text)` 设置BBCode内容
- **THEN** 该节点后续hover时 SHALL 显示该BBCode内容
