# fx-layer Specification

## Purpose
TBD - created by archiving change add-fx-library. Update Purpose after archive.
## Requirements
### Requirement: FxLayer 装饰节点基类

`FxLayer` SHALL 继承 `Node`，作为所有特效装饰节点的基类。`FxLayer` SHALL 持有对 `FxEffect` Spec 的引用，并在挂载到目标节点时执行 `_on_attach()`，在 `queue_free` 前执行 `_on_detach()`。

#### Scenario: FxLayer 持有 Spec 引用

- **WHEN** `Fx.play` 创建 `FxTweenLayer` 实例并挂载到 target
- **THEN** 该实例的 `spec` 属性指向对应的 `FxShakeEffect` Spec

#### Scenario: _on_attach 与 _on_detach 生命周期

- **WHEN** `FxLayer` 节点被 `add_child` 到 target
- **THEN** 调用 `_on_attach()`，子类在此快照原状态并开始特效

- **WHEN** `FxLayer` 节点被 `queue_free()`
- **THEN** 调用 `_on_detach()`，子类在此恢复原状态

### Requirement: FxTweenLayer 快照与恢复

`FxTweenLayer` SHALL 在 `_on_attach()` 时快照目标节点的 `position` / `rotation` / `scale` / `modulate` 属性（仅快照目标类型支持的字段），在 `_on_detach()` 时恢复这些属性到快照值。

#### Scenario: 抖动后恢复原 position

- **WHEN** `FxShakeEffect` 应用到 `Node2D` target，原 position=(100, 200)，抖动修改 position 到 (110, 195)，特效结束后 `_on_detach()`
- **THEN** target.position 恢复为 (100, 200)

#### Scenario: Control 目标快照与恢复

- **WHEN** `FxShakeEffect` 应用到 `Control` target
- **THEN** 快照 Control.position，特效结束恢复，不触发 HFlowContainer 等容器的布局 BUG（不修改 pivot_offset）

#### Scenario: Camera2D 目标快照与恢复

- **WHEN** `FxScreenShakeEffect` 应用到 `Camera2D` target
- **THEN** 快照 Camera2D.offset，特效结束恢复 offset（不操作 position）

### Requirement: FxShaderLayer 快照与恢复

`FxShaderLayer` SHALL 在 `_on_attach()` 时快照目标节点的 `material` 与 `modulate` 属性，创建新的 `ShaderMaterial` 挂载到 `target.material`，在 `_on_detach()` 时恢复原 material 与 modulate。

#### Scenario: 燃烧特效后恢复原 material

- **WHEN** `FxBurnEffect` 应用到 Sprite2D target，原 material 为 null，燃烧特效挂载 burning ShaderMaterial，特效结束
- **THEN** target.material 恢复为 null

#### Scenario: 已有 material 时快照与恢复

- **WHEN** `FxBurnEffect` 应用到 Sprite2D target，原 material 为某个 ShaderMaterial，燃烧特效替换为新 material，特效结束
- **THEN** target.material 恢复为原 ShaderMaterial

### Requirement: FxParticleLayer 实例化粒子场景

`FxParticleLayer` SHALL 在 `_on_attach()` 时实例化 Spec 指定的 `PackedScene`，挂载到 target 的父节点（或场景根），设置 `emitting=true`，在 `_on_detach()` 时 `queue_free` 粒子节点。`FxParticleLayer` 本身可作为 target 的子节点存在（仅作为生命周期载体），不修改 target 的属性。

#### Scenario: 一次性粒子特效自动 free

- **WHEN** `FxBloodSplashEffect` 应用到 target，Spec.lifetime=1.0
- **THEN** 粒子节点挂载到 target 父节点，emitting=true，1.0 秒后自动 queue_free

#### Scenario: 持续型粒子特效不自动 free

- **WHEN** `Fx.create_fireflies(parent)` 创建持续型粒子节点
- **THEN** 粒子节点挂载到 parent，emitting=true，不自动 free，由调用方控制生命周期

### Requirement: shader 特效互斥规则

同一目标节点 SHALL 同时最多挂载一个 `FxShaderLayer`（即一个 shader 特效）。当新 shader 特效应用时，若目标已有 `FxShaderLayer`，SHALL 先 `queue_free` 旧的（触发 `_on_detach` 恢复 material），再挂载新的。

#### Scenario: 新 shader 特效覆盖旧的

- **WHEN** target 节点上已有 `FxBurnEffect` 的 `FxShaderLayer`，调用 `Fx.play(target, profile)` 应用 `FxPoisonEffect`
- **THEN** 旧的 `FxBurnEffect` 的 `FxShaderLayer` 先恢复原 material 并 queue_free，再挂载 `FxPoisonEffect` 的 `FxShaderLayer`

#### Scenario: Tween 与 Shader 可共存

- **WHEN** target 节点上已有 `FxBurnEffect` 的 `FxShaderLayer`，调用 `Fx.play(target, profile)` 应用 `FxShakeEffect`
- **THEN** `FxShakeEffect` 的 `FxTweenLayer` 正常挂载，与 `FxShaderLayer` 共存

#### Scenario: 多个 Tween 可共存

- **WHEN** target 节点上已有 `FxShakeEffect` 的 `FxTweenLayer`，调用 `Fx.play(target, profile)` 应用 `FxFlashEffect`
- **THEN** `FxFlashEffect` 的 `FxTweenLayer` 正常挂载，与 `FxShakeEffect` 的 `FxTweenLayer` 共存

### Requirement: Fx.stop 取消机制

`Fx.stop(target)` SHALL 遍历 target 的所有子节点，对 `FxLayer` 子类实例调用 `queue_free()`（触发 `_on_detach` 恢复原状态）。`Fx.stop(target, "shake")` SHALL 仅取消名称匹配的 Spec（如 `FxShakeEffect`）对应的 `FxLayer`。

#### Scenario: Fx.stop 取消所有特效

- **WHEN** target 节点下有 FxTweenLayer（shake）和 FxShaderLayer（burn）两个子节点，调用 `Fx.stop(target)`
- **THEN** 两个装饰节点都恢复原状态并 queue_free

#### Scenario: Fx.stop 取消指定特效

- **WHEN** target 节点下有 FxTweenLayer（shake）和 FxShaderLayer（burn），调用 `Fx.stop(target, "shake")`
- **THEN** 仅 FxTweenLayer（shake）恢复并 queue_free，FxShaderLayer（burn）继续执行

