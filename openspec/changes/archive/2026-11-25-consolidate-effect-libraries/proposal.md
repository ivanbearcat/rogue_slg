## Why

游戏特效的真实收口只有 EffectManager，但插件侧还挂着三条名不副实的运行时线：`VFX` 与 `Fx` 两个 autoload 每次启动照常加载却全项目零调用；EffectManager 内部还调着 `addons/vfx_library` 的 `EnvVFX.create_fireflies`（升级演出萤火虫）——这根唯一的真实耦合线让插件目录下不了架。按"特效统一收口 EffectManager（唯一特效库）"的项目原则，把最后的耦合线移植掉、把闲置加载清掉、把零引用的 vfx_library 整体下架，项目回到单一特效库的干净状态。

## What Changes

- 萤火虫实现从 `addons/vfx_library/env_vfx.gd` 移植进 EffectManager：`fireflies.tscn` 与 `firefly.png` 拷入项目自有资源区（`scenes/` 与 `images/` 平铺惯例），`level_up_effect` 改用 EffectManager 内部实现，视觉行为与现状一致（含现状调用怪癖一并保真，见 design D3）
- 卸除 `VFX`/`EnvVFX` autoload：经停用 vfx_library 插件由其 `_exit_tree` 自动移除（autoload 是插件注册的，手删 project.godot 行会被编辑器重挂，见 design D2）
- 卸除 `Fx` autoload：经停用 fx 插件由其 `_exit_tree` 自动移除
- **BREAKING**（仅指仓库资产面，游戏行为不变）：`addons/vfx_library/` 目录整体删除（零引用后执行）；`addons/fx/` 保留不动——它是刻意建设的可移植库（7 个 spec 家族背书），本项目仅停用启用态，文件与规格留档
- `progression-sfx` 规格的升级演出（飘字与萤火虫同刻）视觉保持，该能力需求不变

## Capabilities

### New Capabilities

- `effect-library-governance`: 游戏侧特效库治理契约——运行时特效统一经 EffectManager 收口、外部库能力按需移植而不引运行时依赖、特效类 autoload 仅 EffectManager 一个、无引用的插件库下架零残留、fx 库资产保留不删。

### Modified Capabilities

（无——`progression-sfx` 的升级演出视觉由移植保形，需求不变；`fx-addon-isolation` 等 fx 家族规格描述的是插件自身设计，本项目停用启用态不修改其契约。）

## Impact

- `scripts/autoload/effect_manager.gd`：萤火虫实现内联（preload `scenes/fireflies.tscn`，替换 EnvVFX 调用）
- `scenes/fireflies.tscn`、`images/firefly.png`：新增（自 addons/vfx_library 拷入，场景内纹理引用改指新路径）
- `project.godot`：[autoload] 失去 VFX/EnvVFX/Fx 三行（插件停用自动移除）；enabled 插件清单移除 vfx_library 与 fx 两项
- `addons/vfx_library/`：目录整体删除（含 20+ 个零引用的效果场景与 env_vfx.gd/vfx.gd）
- `addons/fx/`：零文件改动（仅启用状态位变化）
- 回归：升级演出目测不变、headless 启动与全测试套通过、全项目零残留引用扫描
