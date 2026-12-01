## Purpose

特效库域契约： addons/fx 声明式通用特效库（Fx 统一入口、Spec/Profile/装饰节点模型、目录契约与编辑器预览）与库的隔离纪律，以及游戏侧特效治理纪律——运行时特效统一经 EffectManager 收口，外部特效库仅作移植素材不作运行时依赖。

## Requirements

### Requirement: Fx 统一入口与四类 API

特效库 SHALL 通过插件注册 Fx autoload 作为统一入口（启用插件时注册、停用时移除），提供四类 API：声明式 `play(target, profile, params)` 按 profile 内特效顺序依次应用，并对 Spec 的字符串属性做 `{key}` 模板替换、强类型属性按 params 字典查表替换占位符；命令式方法与每个 Spec 一一对应（参数默认值与 Spec 一致，内部构造 Spec 后走声明式路径，不绕过）；持续型 `create_*` 方法返回挂载到目标父级的节点实例、由调用方控制生命周期（系统不自动释放）；取消式 `stop(target, effect_name)` 不传名时停止目标上全部特效、传名时仅停止匹配名称的特效，停止时恢复目标原状态。

#### Scenario: 占位符替换

- **WHEN** profile 中浮动文字特效文本为 `{damage}`，调用 `Fx.play(target, profile, {"damage": 999})`
- **THEN** 浮字显示 "999"

#### Scenario: 命令式默认参数

- **WHEN** 调用 `Fx.shake(node)` 不传可选参数
- **THEN** 抖动强度与持续时间等默认值与对应 Spec 的默认值一致

#### Scenario: 持续型特效由调用方销毁

- **WHEN** 调用持续型创建方法（如萤火虫）后对返回节点 queue_free
- **THEN** 节点从场景树移除，特效停止

#### Scenario: 按名取消

- **WHEN** 目标上同时有抖动与闪烁特效，调用 `Fx.stop(target, "shake")`
- **THEN** 抖动恢复原状并结束，闪烁继续执行

### Requirement: 特效 Spec 模型

所有特效 Spec SHALL 继承特效基类（Resource 子类，子类必须实现应用方法）：三个子基类分别覆盖 Tween 属性动画（抖动/闪白/弹跳/淡入淡出/浮动文字/屏幕抖动/冻结帧/打字机/数字滚动等）、ShaderMaterial（燃烧/描边/闪烁/溶解/受击/治疗/中毒/冰冻/石化等）、粒子场景（各类一次性与环境粒子）。全部可配置参数 SHALL 经 @export 暴露（参数默认值与原函数库一致），Spec 标注 @tool 支持编辑器预览；Tween 类 SHALL 适配目标类型（Node2D 操作 position、Control 操作 position、Camera2D 操作 offset），Shader 类携带 shader 资源路径与参数注入，粒子类携带场景路径与粒子参数注入。

#### Scenario: 目标类型适配

- **WHEN** 抖动特效分别应用于 Node2D、Control 与 Camera2D 目标
- **THEN** 分别操作 position、position 与 offset，结束后恢复原值

#### Scenario: 空应用不报错

- **WHEN** Spec 未被实现应用方法
- **THEN** 引擎给出警告提示而非崩溃

### Requirement: FxProfile 资源模型

FxProfile SHALL 为 Resource 子类：effects 数组按顺序持有一组特效 Spec，应用时按序执行、空数组不报错；可保存/加载为文本格式 .tres（git diff 友好），可在 Inspector 中编辑（添加/删除/重排 Spec 与调整参数）。默认配方 SHALL 为每个特效提供 .tres 资源，按类型分目录存放；特效目录可扩展（新增 Spec 类即新增能力，不需改本规格）。库 SHALL 附带独立演示场景：按 Tween/Shader/Particle 分类布局的演示按钮，点击调用对应命令式 API 或加载对应配方作用于预览节点。

#### Scenario: 按序应用多特效

- **WHEN** profile 含抖动、闪白、浮字三个 Spec 并被应用
- **THEN** 三个特效按数组顺序依次作用于目标

#### Scenario: 加载默认配方

- **WHEN** 从 resources 目录加载任一特效配方
- **THEN** 得到对应 Spec 资源实例且参数为默认值

### Requirement: 装饰节点与状态恢复

特效执行 SHALL 以装饰节点（Layer）承载：Tween 层在挂载时快照目标属性（position/rotation/scale/modulate 中目标支持的），结束时恢复快照；Shader 层在挂载时快照原 material 与 modulate、挂载新 ShaderMaterial，结束时恢复；粒子层在挂载时实例化 Spec 场景挂到目标父级（或场景根）并启动发射，按寿命自动释放（持续型除外）。同一目标 SHALL 同时至多挂一个 Shader 层：新的 shader 特效应用时旧的先恢复原状并释放再挂新的；Tween 层之间、Tween 与 Shader 层可共存。取消机制 SHALL 经由装饰节点释放完成状态恢复。

#### Scenario: 抖动后恢复原位置

- **WHEN** 抖动特效作用于某 Node2D（原位置 (100,200)），结束后
- **THEN** 目标 position 恢复为 (100,200)

#### Scenario: shader 特效互斥

- **WHEN** 目标已有燃烧特效层时再应用中毒特效
- **THEN** 燃烧层先恢复原 material 并释放，随后挂载中毒层；Tween 层不受影响

#### Scenario: 粒子一次性自清理

- **WHEN** 一次性粒子特效（如溅血）按寿命结束后
- **THEN** 粒子节点自动释放，目标属性未被修改

### Requirement: 编辑器预览

FxProfile SHALL 在 Inspector 提供预览按钮（仅编辑器内生效，运行时直接返回）：未打开场景或场景内不存在预览目标节点时 SHALL 给出警告提示并返回，存在时对预览目标执行该 profile（预览目标节点名可经属性配置，默认 PreviewNode）。

#### Scenario: 编辑器预览

- **WHEN** 编辑器内打开含 PreviewNode 的场景并点击 Preview
- **THEN** PreviewNode 呈现该 profile 的特效；运行时点击无效

#### Scenario: 无预览目标警告

- **WHEN** 场景内无 PreviewNode 时点击 Preview
- **THEN** 输出警告提示且不报错

### Requirement: 特效库隔离纪律

addons/fx SHALL 自包含可移植：库内文件仅引用自身资源与 Godot 引擎内置能力，SHALL NOT 引用项目脚本/场景、任何项目 autoload、其他 addons 目录；SHALL NOT 修改任何项目场景文件（演示场景全部位于库内 demo 目录）；插件配置遵循标准格式（仅支持 Godot 4.7），插件脚本仅注册/移除 Fx 一个 autoload；库目录设计为可独立仓库化/子模块集成。

#### Scenario: 零项目依赖

- **WHEN** 将 addons/fx 整目录拷贝到其他 Godot 4.7 项目并启用插件
- **THEN** 插件启用、Fx autoload 可用、全部核心功能正常

#### Scenario: 不触碰项目场景

- **WHEN** 启用 fx 插件
- **THEN** 项目场景文件无任何改动（git diff 为空）

### Requirement: 特效治理纪律

游戏侧特效 SHALL 遵循治理纪律：运行时特效统一由 EffectManager 收口（游戏脚本与场景 SHANOT 直接调用外部特效库入口，需要库能力时移植进 EffectManager）；项目 autoload 清单中特效入口仅 EffectManager 一个（VFX/EnvVFX/Fx 随对应插件停用而移除，启动不加载零调用的特效库）；已下架的特效库目录零残留（全项目无路径/uid 引用）；保留的特效库（addons/fx）SHALL 保留文件与规格、仅停用其插件启用态。

#### Scenario: 运行时单一入口

- **WHEN** 游戏启动完成
- **THEN** autoload 清单中特效入口仅 EffectManager；扫描游戏脚本与场景无任何外部特效库引用

#### Scenario: 库文件保留

- **WHEN** 检查 addons 目录
- **THEN** fx 库文件完整保留（仅插件未启用），无 vfx_library 残留
