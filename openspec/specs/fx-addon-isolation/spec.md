# fx-addon-isolation Specification

## Purpose
TBD - created by archiving change add-fx-library. Update Purpose after archive.
## Requirements
### Requirement: addons/fx/ 内部依赖约束

`addons/fx/` 内所有 `.gd` / `.tscn` / `.tres` / `.gdshader` 文件 SHALL 仅引用以下范围内的资源：
- `res://addons/fx/` 内的自身文件（通过 `preload` / `load` / 相对路径）
- Godot 引擎内置类（`Node` / `Node2D` / `Control` / `Camera2D` / `CanvasItem` / `Tween` / `Shader` / `ShaderMaterial` / `Resource` / `PackedScene` 等）
- 引擎提供的全局工具（`Engine` / `get_tree()` / `get_viewport()` / `ResourceSaver` / `ResourceLoader` / `EditorInterface` 仅在 `@tool` 上下文中）

#### Scenario: 引用自身 shader

- **WHEN** `FxBurnEffect.gd` 引用 burning shader
- **THEN** 路径为 `res://addons/fx/shaders/burning.gdshader`，不引用 `res://addons/vfx_library/shaders/burning.gdshader`

#### Scenario: 引用自身粒子场景

- **WHEN** `FxBloodSplashEffect.gd` 引用 blood_splash 场景
- **THEN** 路径为 `res://addons/fx/effects/blood_splash.tscn`，不引用 `res://addons/vfx_library/effects/blood_splash.tscn`

### Requirement: addons/fx/ 禁止依赖项目特定代码

`addons/fx/` 内所有文件 SHALL NOT 引用以下任何路径或符号：
- `res://scripts/` 下任何文件
- `res://scenes/` 下任何文件
- 任何项目特定 autoload（`Current` / `SceneManager` / `Tools` / `EventBus` / `CursorManager` / `BuffSystem` / `EffectManager` / `VFX` / `EnvVFX` / `TooltipManager` / `_mcp_game_helper`）
- `res://addons/vfx_library/` 下任何文件
- `res://addons/godot_ai/` 下任何文件（除非作为编辑器集成可选依赖，且 `Fx` 核心 SHALL NOT 在运行时依赖）

#### Scenario: 不引用 EffectManager

- **WHEN** 检查 `addons/fx/` 内任意 `.gd` 文件
- **THEN** 文件中 SHALL NOT 出现 `EffectManager` 标识符

#### Scenario: 不引用 SceneManager

- **WHEN** 检查 `addons/fx/` 内任意 `.gd` 文件
- **THEN** 文件中 SHALL NOT 出现 `SceneManager` 标识符

#### Scenario: 不引用 Current

- **WHEN** 检查 `addons/fx/` 内任意 `.gd` 文件
- **THEN** 文件中 SHALL NOT 出现 `Current` 标识符（除非是局部变量名）

#### Scenario: 不引用 game_manager

- **WHEN** 检查 `addons/fx/` 内任意 `.gd` 文件
- **THEN** 文件中 SHALL NOT 出现 `/root/game_manager` 字符串或 `game_manager` 标识符

### Requirement: addons/fx/ 禁止修改场景根

`addons/fx/` 内的脚本 SHALL NOT 修改 `res://scenes/main.tscn` 或任何项目场景文件。新库的演示场景 SHALL 全部位于 `res://addons/fx/demo/` 下，与项目场景完全分离。

#### Scenario: 项目场景不被新库修改

- **WHEN** 启用 `addons/fx` 插件
- **THEN** `scenes/main.tscn` 文件内容 SHALL 保持启用前的状态（git diff 为空）

#### Scenario: demo 场景独立

- **WHEN** 用户打开 `res://addons/fx/demo/showcase.tscn`
- **THEN** 该场景是独立可运行的，不引用 `res://scenes/` 下任何资源

### Requirement: plugin.cfg 标准格式

`addons/fx/plugin.cfg` SHALL 遵循 Godot 标准 plugin.cfg 格式，包含 `name` / `description` / `author` / `version` / `script` / `min_version` 字段。`min_version` SHALL 为 "4.7"（仅支持 Godot 4.7）。

#### Scenario: plugin.cfg 字段完整

- **WHEN** 读取 `addons/fx/plugin.cfg`
- **THEN** 包含以下字段：
  - `name="Fx Library"`
  - `description="声明式可序列化通用 FX 库"`
  - `author="<author>"`
  - `version="0.1.0"`
  - `script="plugin.gd"`
  - `min_version="4.7"`

### Requirement: plugin.gd 注册与移除 Fx autoload

`addons/fx/plugin.gd` SHALL 在 `_enter_tree()` 中调用 `add_autoload_singleton("Fx", "res://addons/fx/fx.gd")`，在 `_exit_tree()` 中调用 `remove_autoload_singleton("Fx")`。SHALL NOT 注册其他 autoload（`VFX` / `EnvVFX` / `FxProfile` 等均不作为 autoload）。

#### Scenario: 启用插件注册 Fx

- **WHEN** 用户在项目设置中启用 `Fx Library` 插件
- **THEN** `Fx` autoload 自动注册到项目，可全局调用

#### Scenario: 禁用插件移除 Fx

- **WHEN** 用户禁用 `Fx Library` 插件
- **THEN** `Fx` autoload 从项目中移除

### Requirement: 可独立 git 仓库化

`addons/fx/` 目录 SHALL 设计为可独立 git 仓库化的根目录。用户可通过 `git submodule add <repo> addons/fx` 将该库作为子模块集成到任意 Godot 4.7 项目中。这意味着 `addons/fx/` 内不依赖项目根目录的任何配置文件或资源。

#### Scenario: 拷贝到其他项目可用

- **WHEN** 将 `addons/fx/` 整个目录拷贝到另一个 Godot 4.7 项目的 `addons/fx/` 下，并在项目设置中启用插件
- **THEN** 插件启用，`Fx` autoload 可用，所有核心功能正常工作

#### Scenario: submodule 集成

- **WHEN** 在另一个 Godot 4.7 项目中执行 `git submodule add <fx-library-repo> addons/fx`，启用插件
- **THEN** `Fx` autoload 可用，可通过 `git submodule update --remote` 更新到最新版本

### Requirement: Godot 4.7 版本锁定

`addons/fx/` SHALL 仅支持 Godot 4.7。代码中 SHALL NOT 使用 Godot 4.5 / 4.6 已废弃的 API，SHALL NOT 使用 Godot 5.x 才有的 API。`plugin.cfg` 的 `min_version` SHALL 为 "4.7"。

#### Scenario: 在 Godot 4.6 中无法启用

- **WHEN** 用户尝试在 Godot 4.6 项目中启用 `Fx Library` 插件
- **THEN** Godot 报错提示版本不兼容

#### Scenario: 在 Godot 4.7 中正常工作

- **WHEN** 用户在 Godot 4.7 项目中启用 `Fx Library` 插件
- **THEN** 插件正常加载，所有功能可用

