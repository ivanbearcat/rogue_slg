## Context

### 现有架构盘点

项目内有三套特效系统并存：

1. **`addons/vfx_library/`** (addon，可分享雏形)
   - `vfx.gd` (200 行) — autoload `VFX`，战斗特效（`screen_shake` / `freeze_frame` / `spawn_particles` / `flash_white` / `spawn_damage_number` / `spawn_blood_splash` / `spawn_energy_burst` 等）
   - `env_vfx.gd` (272 行) — autoload `EnvVFX`，环境特效（`create_torch` / `create_fireflies` / `create_rain` / `create_portal` 等 25+ 个）
   - `plugin.gd` — 启用时注册两个 autoload
   - `effects/` — 30+ 个 `.tscn` 粒子场景（blood_splash / heal_particles / torch_fire 等）
   - `shaders/` — 25+ 个 `.gdshader`（burning / blink / dissolve / outline_glow / poison / frozen / petrify 等）
   - `demo/` — `vfx_demo.gd` (22KB) 与 `vfx_demo.tscn`

2. **`scripts/autoload/effect_manager.gd`** (项目内，不可分享)
   - `EffectManager` autoload，UI 特效（`big_flow_effect` / `buff_pop_effect` / `float_number_effect` / `label_num_rolling_effect` / `typewriter_effect` / `fade_in_effect` / `top_to_bottom_effect` / `stage_change_effect` / `debuff_change_effect` / `level_up_effect`）
   - 强耦合：依赖 `game_manager`、`Current.hero`、`SceneManager.create_scene("float_number")`、`Current.public_lock_array`、`Tools.time_sleep`

3. **`scripts/ui/float_number.gd`** (24 行)
   - 飘字节点，依赖 `SceneManager.create_scene("float_number")` 路径耦合

### 现有问题

| 问题 | 表现 |
|------|------|
| 三套职责重叠 | `VFX.spawn_damage_number` vs `EffectManager.float_number_effect` vs `float_number.gd` |
| 强耦合项目代码 | `EffectManager` 无法分享 |
| shader 不可逆 | 25 个 `.gdshader` 挂上去就回不来，原 material 丢失 |
| 参数硬编码 | `VFX.spawn_particles(pos, color, count=15)` 中 15 写死 |
| 多特效无法堆叠 | CanvasItem.material 只能一个，无法同时挂燃烧+中毒+框线 |
| 一次性 vs 持续型混杂 | `spawn_*` 自动 free，`create_*` 返回节点不 free |
| 无序列化 | 特效组合无法保存为 `.tres`，无法在 Inspector 调参 |
| 无编辑器预览 | 改参数必须运行游戏验证 |

### 商业化目标

- **开源核心（MIT）**：18 个基础特效 + 引擎 + Profile 机制，发布到 GitHub + Godot Asset Library
- **付费扩展包**：Fantasy Pack / Sci-Fi Pack / Horror Pack / Nature Pack，每包 $9.99 - $14.99，发布到 itch.io + Gumroad
- **定制服务**：工作室授权 + 优先支持

## Goals / Non-Goals

### Goals

- 新建独立 addon `addons/fx/`，与现有 `addons/vfx_library/` 完全隔离，不引用任何项目特定代码
- 提供统一入口 `Fx` autoload，支持命令式 / 声明式 / 持续型 / 取消四类 API
- 特效配方以 `FxProfile` (Resource) 形式可序列化为 `.tres` 文件
- 每个特效以 `Fx*Effect` Spec 类承载，参数 `@export` 暴露
- 通过 `FxLayer` 装饰节点实现"挂载 → 保存原状态 → 应用 → 结束恢复"的可逆生命周期
- 支持多特效堆叠（先做互斥规则，后续可升级到 `next_pass` 链）
- `FxProfile` 在 Inspector 提供一键 Preview 按钮，`@tool` 实现
- 提供 `demo/showcase.tscn` 独立演示场景，覆盖所有特效的可视化测试
- 搬移原 `vfx_library/` 的 25+ shader 与 30+ 粒子场景到新库（方案 C：纯模板 + Spec 包装 + `.tres` 配方）
- 实现 18 个免费核心特效（6 核心 + 12 补充）
- 原三套特效系统（`addons/vfx_library/` / `effect_manager.gd` / `float_number.gd`）完全保留不动

### Non-Goals

- 不修改 `addons/vfx_library/` 任何文件（VFX / EnvVFX autoload 保留）
- 不修改 `scripts/autoload/effect_manager.gd`（EffectManager 保留）
- 不修改 `scripts/ui/float_number.gd`（浮字脚本保留）
- 不修改任何项目代码中对 VFX / EnvVFX / EffectManager 的调用方
- 不在本 change 实现付费扩展包（Fantasy/Sci-Fi/Horror Pack 留待后续 change）
- 不实现对象池（先用 `instantiate + queue_free`，性能问题留到后续优化 change）
- 不实现 Uber Shader（多特效堆叠先用互斥规则，后续可升级）
- 不实现单元测试框架（用 `demo/showcase.tscn` 可视化测试为主，留待后续）
- 不实现实时预览（改参数立即重播），仅实现"点 Preview 按钮重播"
- 不兼容 Godot 4.5/4.6（仅 4.7）
- 不修改 `scenes/main.tscn` 等项目场景

## Decisions

### 决策 1: addon 路径与命名

**选择**：新库位于 `addons/fx/`，autoload 名 `Fx`，Spec 类命名 `Fx<Name>Effect`（如 `FxShakeEffect` / `FxBurnEffect` / `FxBloodSplashEffect`），库对外名 `fx_library`。

**理由**：
- `fx` 短促易调用（`Fx.shake(node)` 比 `FxLibrary.shake` 顺口）
- `Fx<Name>Effect` 命名清晰区分 Spec 类与执行节点（如 `FxShakeEffect` 是 Spec，`FxTweenLayer` 是执行层）
- 与原 `addons/vfx_library/` 路径完全隔离，便于后续独立 git 仓库化

**替代方案（已否决）**：
- `addons/godot_fx/` + autoload `GodotFx` — 太长
- `addons/fxkit/` + autoload `FxKit` — `FxKit.shake` 不如 `Fx.shake`
- `addons/vfx2/` — 暗示是 vfx 库的延续，但实际是新库
- Spec 类命名 `FxShakeSpec` — 已被用户明确否决，要求用 `FxShakeEffect`

### 决策 2: 声明式可序列化作为核心范式

**选择**：以 `FxProfile` (Resource) 持有一组 `FxEffect` Spec 作为核心抽象，所有特效都通过 Spec 类暴露参数，命令式 API（`Fx.shake(node)`）作为语法糖在引擎内部构造临时 Spec 调用 `Fx.play`。

**理由**：
- 可序列化为 `.tres` 文件，纳入版本控制、跨项目分享、可视化编辑
- 策划/美术可在 Inspector 调参，不依赖程序员改代码
- 一个 Profile 可在多节点复用（如暴击 profile 给所有敌人/玩家/BOSS）
- 数据驱动：未来可从 JSON/CSV 加载 profile 配特效
- 商业化基础：付费包以 `.tres` 配方 + 专属 shader + 粒子场景形式分发

**替代方案（已否决）**：
- 纯命令式 API（`Fx.shake(node, 0.2, 10.0)`）— 参数散落代码里，不可序列化
- 节点挂载式（自定义 `FxShakeNode` 节点拖到场景）— 编辑器集成成本高，违反"最小侵入"原则

### 决策 3: FxLayer 装饰节点机制

**选择**：所有特效通过 `FxLayer` 子类节点挂载到目标节点作为子节点，挂载时快照原状态，结束时自动恢复并 `queue_free`。三种子类：
- `FxTweenLayer` — 操作 `position` / `rotation` / `scale` / `modulate`，快照这些属性
- `FxShaderLayer` — 操作 `CanvasItem.material`，快照原 material 并在结束时恢复
- `FxParticleLayer` — 不挂载目标，而是实例化粒子场景到目标的父节点或场景

**理由**：
- 装饰节点是 Godot 推荐的组合模式（vs 继承），不修改目标脚本
- 节点作为生命周期载体，自然支持 `queue_free` 释放
- 快照机制解决 shader 不可逆、tween 改属性回不来的问题
- 多个 FxLayer 子节点可并存于同一目标（互斥规则见决策 4）

**替代方案（已否决）**：
- 直接在 `Fx` autoload 内部管理特效状态 — 全局可变状态，难以维护
- 修改目标脚本继承 `FxTarget` — 违反最小侵入，无法用于内置节点（Sprite2D / Control 等）

### 决策 4: 多特效堆叠采用互斥规则（初版）

**选择**：同一节点同时只能挂一个 `FxShaderLayer`（即一个 shader 特效），新挂的覆盖旧的（旧的提前结束并恢复）；`FxTweenLayer` 与 `FxParticleLayer` 可与 shader 共存，也可多个并存。

**理由**：
- `CanvasItem.material` 只能有一个，shader 特效天然互斥
- 实现简单，覆盖 80% 场景（敌人不会同时燃烧+中毒+框线）
- 后续可升级到 `next_pass` 链式（决策留待后续 change）

**替代方案（已否决）**：
- `next_pass` 链式 — 不是所有 shader 都支持，性能随链长下降，实现复杂
- Uber Shader — 复杂度高，扩展性差，违反"每个特效独立 Spec"原则

### 决策 5: 命令式 API 作为声明式的语法糖

**选择**：对外提供 `Fx.shake(node, intensity=10.0, duration=0.2)` 命令式 API，但内部构造 `FxShakeEffect` Spec 实例后调用 `Fx.play(node, profile)`，确保两条 API 共享同一执行路径。

**理由**：
- 用户熟悉的命令式调用风格，降低迁移成本
- 内部统一执行路径，避免两套实现双倍维护
- 命令式 API 默认参数 = Spec 类的 `@export` 默认值，保持一致

**替代方案（已否决）**：
- 只提供声明式 API — 用户每次要构造 Spec，啰嗦
- 命令式独立实现 — 两套代码路径，bug 易遗漏

### 决策 6: 持续型特效（环境）返回节点不自动 free

**选择**：环境特效（火把/雨/萤火虫/落叶）通过 `Fx.create_fireflies(parent)` 调用，返回 `Node`，由调用方控制何时 `queue_free`。一次性特效（震屏/伤害数字/血溅）自动 `queue_free`。

**理由**：
- 与原 `EnvVFX.create_*` 系列行为一致，降低迁移成本
- 持续型特效是"挂载"语义，由调用方管理生命周期更合理
- 一次性特效是"播完即销毁"语义，自动 free 减少样板代码

**替代方案（已否决）**：
- 全部返回节点 — 一次性特效每次要写 await + queue_free
- 全部自动 free — 持续型特效调用方无法停止

### 决策 7: 占位符替换机制

**选择**：`Fx.play(target, profile, params: Dictionary = {})` 接受参数字典，引擎在执行前遍历 profile 的所有 Spec，对字符串属性做 `{key}` 替换，对 `Color` / `Vector2` 等强类型属性从字典查找 `{key}` 键值替换。

**理由**：
- 让 `.tres` 配方可参数化（如 `crit_hit.tres` 的浮字 `text = "{damage}"`，调用时 `Fx.play(target, profile, {"damage": 999})`）
- 强类型属性通过字典查找保持类型安全（不会把字符串塞进 Color）
- 实现简单：遍历 `@export` 属性列表，逐个检查并替换

**替代方案（已否决）**：
- 不支持占位符 — 配方必须硬编码，无法复用
- 完整模板引擎（Jinja-like）— 过度设计

### 决策 8: Inspector 预览通过 `@export_tool_button`

**选择**：`FxProfile` 用 `@tool` + `@export_tool_button("Preview", "Play")` 暴露预览按钮，点击时调用 `EditorInterface.get_edited_scene_root()`，从中查找名为 `PreviewNode` 的子节点作为预览目标，调用 `Fx.play(preview_node, self)`。

**理由**：
- `@export_tool_button` 是 Godot 4.x 标准 API，无需自定义 Inspector 插件
- 用户在 demo 场景里放一个 `PreviewNode` 即可预览，无额外配置
- `@tool` 确保在编辑器内可执行实际特效代码

**替代方案（已否决）**：
- 自定义 InspectorPlugin — 复杂度高，需写 EditorInspectorPlugin 子类
- 实时预览（改参数立即重播）— 性能开销大，需要节流，复杂度高

### 决策 9: 方案 C 搬移（声明式 Spec + 纯模板 + `.tres` 配方）

**选择**：原 `addons/vfx_library/effects/*.tscn` 精简为纯模板（去除硬编码的可配置参数，保留节点结构与 texture 引用），原 `addons/vfx_library/shaders/*.gdshader` 原样拷贝（shader 内容不改），为每个特效新建：
- `specs/<type>/fx_<name>_effect.gd` — Spec 类，`@export` 参数 + `_apply()` 实现
- `resources/<category>/<name>.tres` — 默认配方（参数 = 原库默认值）

**理由**：
- 彻底声明式化，符合新库"可序列化、可分享"理念
- 纯模板 `.tscn` 不挂脚本，所有参数由 Spec 注入，灵活
- 默认 `.tres` 让用户开箱即用（`load("res://addons/fx/resources/blood_splash.tres")`）
- shader 内容不改，保留原作者的心血

**替代方案（已否决）**：
- 方案 A（手工迁移）— 30+ 场景 + 25+ shader 逐个验证，工作量过大
- 方案 B（批量拷贝）— 可能带过来项目特定依赖，污染新库

### 决策 10: 不实现对象池（先 instantiate + queue_free）

**选择**：粒子特效每次调用都 `instantiate()` 新节点，播完后 `queue_free()`，不实现对象池。

**理由**：
- 简化首版实现，聚焦架构正确性
- Godot 4.7 的 instantiate 性能可接受，单局游戏调用次数有限
- 性能问题留待后续优化 change（带 benchmark 数据再决定）

**替代方案（已否决）**：
- 立即实现对象池 — 过早优化，没有 benchmark 数据支撑设计

## Risks / Trade-offs

- **[Risk] Godot 4.7 API 变动** → 仅锁定 4.7，未来 Godot 5 发布时单独开 change 适配
- **[Risk] `FxLayer` 装饰节点在场景树里堆积** → 一次性特效立即 `queue_free`，持续型由调用方管理；提供 `Fx.stop(target)` 清理 API
- **[Risk] shader 互斥规则限制场景表现** → 首版接受此限制，后续 change 升级到 `next_pass` 链
- **[Risk] 占位符替换类型不安全** → 强类型属性（Color/Vector2）通过字典查找保持类型，字符串属性做模板替换；写文档明确约定
- **[Risk] `EditorInterface.get_edited_scene_root()` 在某些场景下为 null** → 预览函数开头检查，为 null 时 `push_warning` 并 return
- **[Risk] 原 `vfx_library` 资源被复制两份，项目体积增加** → 接受，新库目标是独立可分享，体积不是核心约束
- **[Trade-off] 不实现对象池** → 高频调用场景（如大量飘字）可能 GC 压力，首版接受
- **[Trade-off] 命令式 API 内部走声明式路径** → 单次调用有微小开销（构造 Spec 对象），首版接受，后续若 benchmark 显示热点再加快速路径
- **[Trade-off] `FxProfile` Preview 仅在场景含 `PreviewNode` 时工作** → 文档明确要求，demo 场景已内置该节点
