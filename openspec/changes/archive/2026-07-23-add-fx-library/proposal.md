## Why

项目内现有三套并存的特效系统（`addons/vfx_library/` 的 VFX + EnvVFX autoload、`scripts/autoload/effect_manager.gd`、`scripts/ui/float_number.gd`），存在职责重叠、强耦合项目代码（依赖 `Current` / `SceneManager` / `game_manager` / `Tools`）、shader 挂载不可逆、多特效无法堆叠、参数硬编码无法序列化等问题。

同时，作者计划构建一个**通用 Godot FX 库**用于多个项目复用并考虑商业化（开源核心 + 付费扩展包），需要一个声明式、可序列化、可分享、可在 Inspector 预览的特效系统作为基础。

现有库不满足上述目标：`EffectManager` 完全耦合项目代码无法分享；`vfx_library` 虽是 addon 结构但 API 命令式、参数硬编码、无 Profile 机制、shader 不可逆。

## What Changes

- **新建独立 addon `addons/fx/`**：与现有 `addons/vfx_library/` 完全隔离，不引用任何项目特定代码（`Current` / `SceneManager` / `game_manager` / `Tools` / `EffectManager` / `VFX` / `EnvVFX` 等均不允许出现在新库内）
- **声明式可序列化特效配方 `FxProfile`**：作为 `Resource` 子类，可在 Inspector 编辑、保存为 `.tres` 文件、纳入版本控制、跨项目分享
- **`FxEffect` Spec 体系**：抽象基类 + 三个子基类（`FxTweenEffect` / `FxShaderEffect` / `FxParticleEffect`），每个具体特效（`FxShakeEffect` / `FxBurnEffect` / `FxBloodSplashEffect` 等）继承对应子基类，所有参数 `@export` 暴露
- **`FxLayer` 装饰节点机制**：动态挂载到目标节点作为子节点，承担"保存原状态 → 应用特效 → 结束恢复"的生命周期管理，解决 shader 不可逆、tween 改属性回不来、多特效无法堆叠的问题
- **统一入口 `Fx` autoload**：提供命令式 API（`Fx.shake(node)`）+ 声明式 API（`Fx.play(node, profile)`）+ 持续型 API（`Fx.create_fireflies(parent)` 返回节点）+ 取消 API（`Fx.stop(node)`）
- **Inspector 预览**：`FxProfile` 通过 `@tool` + `@export_tool_button("Preview")` 提供编辑器内一键预览，配套 `demo/showcase.tscn` 作为可视化测试与示例
- **方案 C 搬移**：原 `addons/vfx_library/effects/*.tscn` 精简为纯模板（无脚本），原 `addons/vfx_library/shaders/*.gdshader` 原样拷贝；为每个特效新建对应的 `Fx*Effect` Spec 类与默认 `.tres` 配方
- **原库完全保留不动**：`addons/vfx_library/`、`scripts/autoload/effect_manager.gd`、`scripts/ui/float_number.gd` 不做任何修改，项目现有调用 `VFX.xxx` / `EffectManager.xxx` / `EnvVFX.xxx` 继续正常工作

## Capabilities

### New Capabilities

- `fx-engine`: `Fx` autoload 引擎核心，负责调度特效执行、管理 FxLayer 装饰节点生命周期、提供命令式/声明式/持续型/取消四类 API 入口
- `fx-profile`: `FxProfile` Resource 容器，持有一组 `FxEffect` Spec，支持 `Fx.play(target, profile, params)` 调用与占位符替换（如 `{damage}` `{crit_color}`）
- `fx-effect-spec`: `FxEffect` 抽象基类与 `FxTweenEffect` / `FxShaderEffect` / `FxParticleEffect` 三个子基类，定义 `_apply(target, engine, params)` 协议与 `@export` 参数规范
- `fx-layer`: `FxLayer` 装饰节点基类与三个子类（`FxTweenLayer` / `FxShaderLayer` / `FxParticleLayer`），负责目标节点原状态快照、特效应用、结束恢复、多特效堆叠优先级
- `fx-preview`: `FxProfile` 的 `@tool` Inspector 预览按钮 + `demo/showcase.tscn` 可视化测试场景
- `fx-addon-isolation`: addon 完全隔离约束规范，明确 `addons/fx/` 内部允许与禁止的依赖范围，确保可独立 git 仓库化与跨项目分享
- `fx-effect-catalog`: 18 个免费核心特效的实现清单与默认 `.tres` 配方（6 核心 + 12 补充），覆盖抖动/浮字/屏幕晃动/燃烧/框线/闪烁/闪白/冻结帧/溶解/弹跳/淡入淡出/打字机/数字滚动/受击/治疗/中毒/冰冻/石化

### Modified Capabilities

无。本 change 不修改任何现有 capability，原 `vfx_library` / `EffectManager` / `float_number` 的行为完全保留。

## Impact

- **新增目录 `addons/fx/`**：完整 addon 结构，包括 `plugin.cfg` / `plugin.gd` / `fx.gd` / `fx_engine.gd` / `fx_profile.gd` / `fx_effect.gd` / `layers/` / `specs/` / `effects/` / `shaders/` / `assets/` / `resources/` / `preview/` / `demo/` / `tests/` / `docs/` / `examples/`
- **新增 `project.godot` 的 `[editor_plugins]` 启用项**：`res://addons/fx/plugin.cfg`（与现有 `res://addons/vfx_library/plugin.cfg` 并存）
- **新增 `Fx` autoload**：由 `addons/fx/plugin.gd` 在 `_enter_tree()` 时 `add_autoload_singleton("Fx", ...)`，禁用插件时 `remove_autoload_singleton("Fx")`
- **不修改 `addons/vfx_library/` 任何文件**：VFX / EnvVFX autoload 保留
- **不修改 `scripts/autoload/effect_manager.gd`**：EffectManager 保留
- **不修改 `scripts/ui/float_number.gd`**：浮字脚本保留
- **不修改 `scenes/main.tscn`** 等任何项目场景：新库与项目场景完全解耦，仅通过 `demo/showcase.tscn` 提供独立演示
- **不修改任何项目代码调用方**：现有调用 `VFX.screen_shake(...)` / `EffectManager.buff_pop_effect(...)` 等的代码保持原样
- **资源拷贝**：从 `addons/vfx_library/shaders/` 拷贝 25+ `.gdshader` 到 `addons/fx/shaders/`；从 `addons/vfx_library/effects/` 提取精简后的 `.tscn` 模板到 `addons/fx/effects/`；从 `addons/vfx_library/assets/effect/` 拷贝 texture 到 `addons/fx/assets/effect/`
