# fx-engine Specification

## Purpose
TBD - created by archiving change add-fx-library. Update Purpose after archive.
## Requirements
### Requirement: Fx autoload 统一入口

系统 SHALL 提供 `Fx` autoload（由 `addons/fx/plugin.gd` 在 `_enter_tree()` 时通过 `add_autoload_singleton` 注册），作为所有特效调用的统一入口，提供命令式、声明式、持续型、取消四类 API。

#### Scenario: 启用插件后 Fx autoload 可用

- **WHEN** 用户在项目设置中启用 `addons/fx` 插件
- **THEN** `Fx` autoload 自动注册，可在任意脚本中通过 `Fx.xxx(...)` 调用

#### Scenario: 禁用插件后 Fx autoload 移除

- **WHEN** 用户在项目设置中禁用 `addons/fx` 插件
- **THEN** `Fx` autoload 自动移除，调用 `Fx.xxx` 的代码会报错（用户应先清理调用方）

### Requirement: 命令式 API

`Fx` SHALL 提供与具体特效一一对应的命令式方法，每个方法的默认参数与对应 `Fx*Effect` Spec 类的 `@export` 默认值一致。命令式方法内部 SHALL 构造对应 Spec 实例并调用 `Fx.play(target, profile)`，不绕过声明式执行路径。

#### Scenario: 调用 Fx.shake 触发抖动

- **WHEN** 调用 `Fx.shake(node, intensity=10.0, duration=0.2)`
- **THEN** 内部构造 `FxShakeEffect`（intensity=10.0, duration=0.2）放入临时 `FxProfile`，调用 `Fx.play(node, profile)` 执行抖动

#### Scenario: 命令式 API 默认参数与 Spec 默认值一致

- **WHEN** 调用 `Fx.shake(node)` 不传任何可选参数
- **THEN** 抖动强度与持续时间等于 `FxShakeEffect` 类的 `@export` 默认值

### Requirement: 声明式 API

`Fx` SHALL 提供 `play(target: Node, profile: FxProfile, params: Dictionary = {}) -> void` 方法，按 profile 内的 Spec 顺序依次应用所有特效，并在应用前对 Spec 的字符串属性做 `{key}` 占位符替换、对强类型属性从 `params` 字典查找 `{key}` 键值替换。

#### Scenario: 应用 FxProfile 中的所有 Spec

- **WHEN** 调用 `Fx.play(target, profile)`，profile.effects 含 3 个 Spec（Shake + Flash + FloatText）
- **THEN** 三个特效按顺序应用到 target

#### Scenario: 占位符替换

- **WHEN** profile 内 `FxFloatTextEffect.text = "{damage}"`，调用 `Fx.play(target, profile, {"damage": 999})`
- **THEN** 浮字显示 "999"

#### Scenario: 强类型属性占位符替换

- **WHEN** profile 内 `FxParticleSpec.color = {crit_color}`（占位符形式），调用 `Fx.play(target, profile, {"crit_color": Color.RED})`
- **THEN** 粒子颜色被设置为 Color.RED

### Requirement: 持续型 API

`Fx` SHALL 提供 `create_<name>(parent, ...)` 形式的持续型方法（如 `create_fireflies` / `create_rain` / `create_torch`），返回挂载到 parent 的节点实例，由调用方控制生命周期。系统 SHALL NOT 自动 `queue_free` 持续型特效返回的节点。

#### Scenario: 调用 create_fireflies 返回节点

- **WHEN** 调用 `Fx.create_fireflies(parent, area=Vector2(200, 100))`
- **THEN** 返回一个挂载到 parent 的 CPUParticles2D 节点，emitting=true，不自动 free

#### Scenario: 调用方手动停止持续型特效

- **WHEN** 调用方对 `Fx.create_fireflies` 返回的节点调用 `queue_free()`
- **THEN** 节点从场景树移除，特效停止

### Requirement: 取消 API

`Fx` SHALL 提供 `stop(target: Node, effect_name: String = "") -> void` 方法，停止目标节点上的特效。不传 `effect_name` 时停止所有特效；传入 `effect_name`（如 `"shake"`）时仅停止匹配名称的特效。

#### Scenario: 停止目标上所有特效

- **WHEN** target 节点上有 FxShakeLayer 和 FxFlashLayer 两个装饰节点，调用 `Fx.stop(target)`
- **THEN** 两个装饰节点都恢复原状态并 queue_free

#### Scenario: 停止指定特效

- **WHEN** target 节点上有 FxShakeLayer 和 FxFlashLayer，调用 `Fx.stop(target, "shake")`
- **THEN** 仅 FxShakeLayer 恢复原状态并 queue_free，FxFlashLayer 继续执行

### Requirement: 特效执行调度

`Fx` SHALL 在调用 `play` 时为每个 Spec 创建对应的 `FxLayer` 子类实例，挂载到 target 节点（粒子型除外，挂载到 target 的父节点或场景根）。`FxLayer` 实例 SHALL 持有对 Spec 的引用，按 Spec 参数执行特效逻辑。

#### Scenario: Tween 特效挂载 FxTweenLayer

- **WHEN** `Fx.play` 应用一个 `FxShakeEffect` 到 target
- **THEN** target 节点下新增一个 `FxTweenLayer` 子节点，持有该 Spec 引用

#### Scenario: Shader 特效挂载 FxShaderLayer

- **WHEN** `Fx.play` 应用一个 `FxBurnEffect` 到 target
- **THEN** target 节点下新增一个 `FxShaderLayer` 子节点，持有该 Spec 引用

