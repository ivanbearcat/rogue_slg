# fx-effect-spec Specification

## Purpose
TBD - created by archiving change add-fx-library. Update Purpose after archive.
## Requirements
### Requirement: FxEffect 抽象基类

`FxEffect` SHALL 是 `Resource` 的抽象子类（用 `class_name FxEffect extends Resource`），所有具体特效 Spec 类 SHALL 继承 `FxEffect` 或其子类（`FxTweenEffect` / `FxShaderEffect` / `FxParticleEffect`）。`FxEffect` SHALL 定义 `_apply(target: Node, engine: FxEngine, params: Dictionary) -> void` 抽象方法，子类必须实现该方法以执行特效逻辑。

#### Scenario: Spec 类继承 FxEffect

- **WHEN** 定义 `FxShakeEffect`，使用 `extends FxTweenEffect`（`FxTweenEffect extends FxEffect`）
- **THEN** `FxShakeEffect` 的实例可作为 `FxProfile.effects` 数组元素被 `@export` 序列化

#### Scenario: 子类必须实现 _apply

- **WHEN** 定义继承 `FxEffect` 的子类未实现 `_apply` 方法
- **THEN** Godot 报错提示该方法必须被覆盖

### Requirement: FxTweenEffect 子基类

`FxTweenEffect` SHALL 继承 `FxEffect`，作为所有基于 Tween 属性动画的特效基类（如 `FxShakeEffect` / `FxFlashEffect` / `FxPopEffect` / `FxFadeEffect` / `FxFloatTextEffect` / `FxScreenShakeEffect` / `FxFreezeFrameEffect` / `FxTypewriterEffect` / `FxNumberRollEffect`）。该类 SHALL 提供创建 Tween 的辅助方法与目标类型适配逻辑（区分 `Node2D` / `Control` / `Camera2D` 的属性差异）。

#### Scenario: FxShakeEffect 继承 FxTweenEffect

- **WHEN** 定义 `FxShakeEffect extends FxTweenEffect`
- **THEN** 该 Spec 可通过 Tween 操作目标 position/rotation 属性

#### Scenario: 目标类型适配

- **WHEN** `FxShakeEffect` 应用于 `Node2D` 目标
- **THEN** 操作 `target.position` 属性

- **WHEN** `FxShakeEffect` 应用于 `Control` 目标
- **THEN** 操作 `target.position` 属性（注意 pivot_offset，避免 HFlowContainer 等容器布局 BUG）

- **WHEN** `FxShakeEffect` 应用于 `Camera2D` 目标
- **THEN** 操作 `target.offset` 属性

### Requirement: FxShaderEffect 子基类

`FxShaderEffect` SHALL 继承 `FxEffect`，作为所有基于 ShaderMaterial 的特效基类（如 `FxBurnEffect` / `FxOutlineEffect` / `FxBlinkEffect` / `FxDissolveEffect` / `FxHurtEffect` / `FxHealEffect` / `FxPoisonEffect` / `FxFrozenEffect` / `FxPetrifyEffect`）。该类 SHALL 提供 shader 资源路径的 `@export` 与 shader 参数注入逻辑。

#### Scenario: FxBurnEffect 继承 FxShaderEffect

- **WHEN** 定义 `FxBurnEffect extends FxShaderEffect`，`@export var shader: Shader = preload("res://addons/fx/shaders/burning.gdshader")`
- **THEN** 应用时创建 ShaderMaterial，挂载到 target.material，注入 shader 参数

### Requirement: FxParticleEffect 子基类

`FxParticleEffect` SHALL 继承 `FxEffect`，作为所有基于粒子场景的特效基类（如 `FxBloodSplashEffect` / `FxHealParticlesEffect` / `FxEnergyBurstEffect` 等）。该类 SHALL 提供粒子场景 preload 路径的 `@export` 与参数注入逻辑（粒子数、初速、颜色等）。

#### Scenario: FxBloodSplashEffect 继承 FxParticleEffect

- **WHEN** 定义 `FxBloodSplashEffect extends FxParticleEffect`，`@export var scene: PackedScene = preload("res://addons/fx/effects/blood_splash.tscn")`
- **THEN** 应用时实例化该场景，挂载到 target 的父节点或场景根，注入粒子参数

### Requirement: @export 参数暴露

所有具体 `Fx*Effect` Spec 类 SHALL 通过 `@export` 暴露所有可配置参数（如 `intensity` / `duration` / `color` / `count` / `scene` / `shader` 等），参数默认值 SHALL 与原 `addons/vfx_library/` 对应函数的默认参数一致。

#### Scenario: FxShakeEffect 参数暴露

- **WHEN** 在 Inspector 中展开 `FxShakeEffect` 资源
- **THEN** 可看到 `intensity: float` / `duration: float` / `axes: Vector2` 等参数，每个参数有滑块或输入框

#### Scenario: 默认值与原库一致

- **WHEN** 不修改 `FxShakeEffect` 的任何参数，调用 `Fx.play(target, FxShakeEffect.new())`
- **THEN** 抖动强度=10.0，持续时间=0.2 秒（与 `VFX.screen_shake(intensity=10.0, duration=0.2)` 一致）

### Requirement: _apply 方法协议

每个具体 Spec 类 SHALL 实现 `_apply(target: Node, engine: FxEngine, params: Dictionary) -> void` 方法，在该方法内执行特效逻辑（创建 Tween / 挂载 ShaderMaterial / 实例化粒子场景）。`engine` 参数用于访问引擎辅助方法（如 `add_to_scene` / `auto_free` / `get_target_type`）。

#### Scenario: _apply 接收 engine 参数

- **WHEN** `Fx.play` 调用 Spec 的 `_apply(target, engine, params)`
- **THEN** Spec 可通过 `engine.add_to_scene(node, target)` 将粒子节点挂载到合适位置

### Requirement: 占位符替换支持

Spec 类的 `@export` 属性 SHALL 支持占位符形式（字符串属性用 `{key}` 模板，强类型属性如 Color/Vector2 用字典查找 `{key}` 键值）。引擎在调用 `_apply` 前对 Spec 实例做占位符替换。

#### Scenario: 字符串属性占位符

- **WHEN** `FxFloatTextEffect.text = "{damage}"`，`Fx.play(target, profile, {"damage": 999})`
- **THEN** 进入 `_apply` 时 `self.text` 已被替换为 "999"

#### Scenario: 强类型属性占位符

- **WHEN** `FxParticleSpec.color = Color.BLACK`（无占位符），`Fx.play(target, profile, {"crit_color": Color.RED})`
- **THEN** `self.color` 保持 Color.BLACK（无占位符不替换）

- **WHEN** `FxParticleSpec.color` 标记为占位符（如通过特殊封装），`Fx.play(target, profile, {"crit_color": Color.RED})`
- **THEN** `self.color` 被替换为 Color.RED

