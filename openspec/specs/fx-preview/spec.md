# fx-preview Specification

## Purpose
TBD - created by archiving change add-fx-library. Update Purpose after archive.
## Requirements
### Requirement: FxProfile 提供 Inspector Preview 按钮

`FxProfile` SHALL 通过 `@tool extends Resource` 与 `@export_tool_button("Preview", "Play") var _preview: Callable = _on_preview` 在 Inspector 中显示一个 "Preview" 按钮，点击时调用 `_on_preview()` 方法。

#### Scenario: Inspector 显示 Preview 按钮

- **WHEN** 在 Godot 编辑器中选中一个 `FxProfile` 资源
- **THEN** Inspector 底部显示一个名为 "Preview" 的按钮（带 Play 图标）

### Requirement: _on_preview 仅在编辑器内执行

`_on_preview()` SHALL 首先检查 `Engine.is_editor_hint()`，若为 false 则直接 return（不在游戏运行时执行预览）。

#### Scenario: 运行时不触发预览

- **WHEN** 游戏运行时通过代码触发 Preview 按钮（不应有此情况，但作为防御）
- **THEN** `_on_preview` 直接 return，不执行特效

### Requirement: 预览目标节点查找

`_on_preview()` SHALL 调用 `EditorInterface.get_edited_scene_root()` 获取当前打开的场景根节点。若为 null，SHALL `push_warning("FxProfile: 请先打开一个场景")` 并 return。否则 SHALL 通过 `preview_target_path` 属性（默认 "PreviewNode"）查找子节点，未找到则 `push_warning("FxProfile: 场景里没有 PreviewNode")` 并 return。

#### Scenario: 当前未打开场景

- **WHEN** 编辑器内未打开任何场景，点击 Preview 按钮
- **THEN** 输出 warning "FxProfile: 请先打开一个场景"，不执行预览

#### Scenario: 场景内无 PreviewNode

- **WHEN** 当前打开的场景中不存在名为 "PreviewNode" 的子节点，点击 Preview 按钮
- **THEN** 输出 warning "FxProfile: 场景里没有 PreviewNode"，不执行预览

#### Scenario: 找到 PreviewNode

- **WHEN** 当前打开的场景中存在名为 "PreviewNode" 的子节点，点击 Preview 按钮
- **THEN** 调用 `Fx.play(preview_node, self)` 执行预览

### Requirement: preview_target_path 可配置

`FxProfile` SHALL 暴露 `@export var preview_target_path: NodePath = "PreviewNode"` 属性，允许用户在 Inspector 中修改预览目标节点的名字或路径。

#### Scenario: 自定义预览节点名

- **WHEN** 用户将 `preview_target_path` 改为 "MyPreview"，场景中存在名为 "MyPreview" 的节点
- **THEN** 点 Preview 时预览作用于 "MyPreview" 节点

#### Scenario: 支持相对路径

- **WHEN** 用户将 `preview_target_path` 设为 "SubContainer/TargetNode"
- **THEN** 点 Preview 时按路径查找嵌套节点

### Requirement: demo/showcase.tscn 提供独立演示场景

`addons/fx/demo/showcase.tscn` SHALL 是一个独立的演示场景，包含一个名为 `PreviewNode` 的目标节点（Sprite2D 或 Control）、一组按特效分类的按钮（"Shake" / "Flash" / "Burn" / "Outline" / "Blink" / "FloatText" / "ScreenShake" / ...），点击按钮时调用 `Fx.play(PreviewNode, load("res://addons/fx/resources/<name>.tres"))` 执行对应特效。

#### Scenario: 点击 Shake 按钮触发抖动

- **WHEN** 用户运行 `demo/showcase.tscn`，点击 "Shake" 按钮
- **THEN** PreviewNode 节点开始抖动，参数为 `resources/shake.tres` 中的配置值

#### Scenario: 点击 Burn 按钮触发燃烧

- **WHEN** 用户点击 "Burn" 按钮
- **THEN** PreviewNode 节点挂载 burning shader material，呈现燃烧效果

#### Scenario: 点击 FloatText 按钮触发浮字

- **WHEN** 用户点击 "FloatText" 按钮
- **THEN** PreviewNode 节点位置出现浮字 "+999"

### Requirement: Showcase 场景分类布局

`demo/showcase.tscn` SHALL 按特效类型分类布局按钮：Tween 特效区（Shake/Flash/Pop/Fade/FloatText/ScreenShake/FreezeFrame/Typewriter/NumberRoll）、Shader 特效区（Burn/Outline/Blink/Dissolve/Hurt/Heal/Poison/Frozen/Petrify）、Particle 特效区（BloodSplash/HealParticles/EnergyBurst/...）。

#### Scenario: 按分类查找特效按钮

- **WHEN** 用户打开 showcase 场景
- **THEN** 界面上清晰可见三个区域：Tween / Shader / Particle，每个特效按钮位于对应区域

