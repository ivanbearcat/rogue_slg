# fx-profile Specification

## Purpose
TBD - created by archiving change add-fx-library. Update Purpose after archive.
## Requirements
### Requirement: FxProfile 是 Resource 子类

`FxProfile` SHALL 继承 `Resource`，可通过 `ResourceSaver.save()` 保存为 `.tres` 文件，可通过 `load()` 或 `preload()` 加载，可在 Godot Inspector 中编辑属性。

#### Scenario: 保存 FxProfile 为 .tres 文件

- **WHEN** 调用 `ResourceSaver.save(profile, "res://profiles/crit.tres")`
- **THEN** 文件系统中生成 `crit.tres`，再次启动 Godot 时可用 `load("res://profiles/crit.tres")` 加载

#### Scenario: Inspector 编辑 FxProfile

- **WHEN** 在 Inspector 中选中一个 `FxProfile` 资源
- **THEN** 可看到 `effects` 数组属性，可添加/删除/重排 Spec 元素，可展开每个 Spec 调整参数

### Requirement: effects 数组持有一组 FxEffect Spec

`FxProfile` SHALL 暴露 `@export var effects: Array[FxEffect] = []` 属性，按数组顺序应用特效。`FxEffect` 必须是 `Resource` 子类以支持 `@export` 数组序列化。

#### Scenario: 按顺序应用多个特效

- **WHEN** profile.effects = [ShakeSpec, FlashSpec, FloatTextSpec]，调用 `Fx.play(target, profile)`
- **THEN** 三个特效按 Shake → Flash → FloatText 顺序应用

#### Scenario: 空数组

- **WHEN** profile.effects = []，调用 `Fx.play(target, profile)`
- **THEN** 不应用任何特效，不报错

### Requirement: Preview 按钮在 Inspector 中可点击

`FxProfile` SHALL 通过 `@export_tool_button("Preview", "Play") var _preview: Callable` 暴露预览按钮，点击时调用 `_on_preview()` 方法。该方法 SHALL 在 `Engine.is_editor_hint()` 为 true 时执行预览逻辑。

#### Scenario: 编辑器内点 Preview 按钮触发预览

- **WHEN** 用户在 Godot 编辑器内选中一个 `FxProfile` 资源，点击 Inspector 中的 "Preview" 按钮
- **THEN** 系统查找当前打开的场景，定位名为 `PreviewNode` 的子节点，调用 `Fx.play(preview_node, self)` 执行预览

#### Scenario: 运行时点 Preview 按钮无效果

- **WHEN** 游戏运行时（`Engine.is_editor_hint() == false`）触发 Preview 按钮
- **THEN** `_on_preview` 直接 return，不执行预览

#### Scenario: 当前未打开场景时点 Preview

- **WHEN** 编辑器内未打开任何场景，点击 Preview 按钮
- **THEN** 输出 `push_warning("FxProfile: 请先打开一个场景")`，不报错

#### Scenario: 场景内无 PreviewNode 时点 Preview

- **WHEN** 当前打开的场景中不存在名为 `PreviewNode` 的子节点，点击 Preview 按钮
- **THEN** 输出 `push_warning("FxProfile: 场景里没有 PreviewNode")`，不报错

### Requirement: preview_target_path 可配置

`FxProfile` SHALL 暴露 `@export var preview_target_path: NodePath = "PreviewNode"` 属性，允许用户在 Inspector 中指定预览节点的名字或路径。

#### Scenario: 自定义预览节点名

- **WHEN** 用户将 `preview_target_path` 改为 "MyPreview"，场景中存在名为 "MyPreview" 的节点，点击 Preview
- **THEN** 预览作用于 "MyPreview" 节点

### Requirement: FxProfile 资源文件版本控制友好

保存的 `.tres` 文件 SHALL 是文本格式（非二进制），便于 git diff 审查与跨平台分享。

#### Scenario: .tres 文件可被 git diff

- **WHEN** 用户修改 `FxProfile` 的某个 Spec 参数后保存
- **THEN** `git diff` 显示该参数的旧值到新值的变化，无二进制乱码

