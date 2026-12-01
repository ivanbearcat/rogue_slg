## Context

调用面现状：EffectManager 是游戏侧唯一特效收口（被 game_manager/skill_system/buff 广泛调用）；`VFX`（addons/vfx_library/vfx.gd，screen_shake 所在地）与 `Fx`（addons/fx 插件运行时入口）两个 autoload 注册在跑但游戏侧零调用；vfx_library 与游戏的唯一真实耦合是 `EffectManager.level_up_effect → EnvVFX.create_fireflies`——progression-sfx 规格中"升级飘字与萤火虫效果"演出的视觉部分。autoload 注册机制：vfx_library 插件 `_enter_tree` 经 add_autoload_singleton 注册 VFX/EnvVFX、`_exit_tree` 移除；fx 插件同机制注册 Fx（fx-addon-isolation 规约）。萤火虫实现极薄：`env_vfx.gd create_fireflies` 实例化 `effects/fireflies.tscn`（CPUParticles2D，纹理 assets/effect/firefly.png）挂到父节点并设 `emission_rect_extents = area_size/2`。既有调用怪癖：`level_up_effect` 把英雄坐标传进第二参数（语义为区域尺寸），萤火虫发射区域随英雄站位漂移——属现状行为。动机见 proposal.md。

## Goals / Non-Goals

**Goals:**

- 萤火虫成为项目自有资产后 vfx_library 归零引用，可整体下架；启动不再加载三个零价值/单价值 autoload
- 升级演出视觉零变化（progression-sfx 的萤火虫呈现保持）
- "单一特效库"从口头原则落为可校验契约（effect-library-governance 规格）

**Non-Goals:**

- 不删除 addons/fx（可移植库资产留档，仅停用启用态）
- 不修改 fx 家族规格与 fx 插件任何文件
- 不顺带"修好"萤火虫参数怪癖（行为保真优先，见 D3）
- 不评估 fx 库未来去留（另行决策）
- 不逐个处置 vfx_library 里其他 20+ 个无人调用的效果（整目录下架，无需单个处理）

## Decisions

### D1: 萤火虫移植 = 场景拷贝 + 入口内联，不搬整个 env_vfx

`fireflies.tscn` 与 `firefly.png` 拷入项目（`scenes/fireflies.tscn`、`images/firefly.png`，符合两目录平铺惯例），场景内纹理引用改指新路径；EffectManager 内部 preload 该场景、提供 create_fireflies 等价实现（同参数语义、同挂载位置、同销毁时序）。备选：整文件搬 env_vfx.gd——否决，20+ 个无人调用的环境效果函数不该跟着进游戏库，只移植被用到的萤火虫。

### D2: autoload 卸载走插件停用，不手删 project.godot 行

VFX/EnvVFX/Fx 都是插件 `_enter_tree` 经 add_autoload_singleton 注册的——只删 project.godot 行、插件保持启用，下次编辑器会话会重新注册。正确机制：停用插件 → `_exit_tree` 自动移除注册 → git 里 [autoload] 三行随之消失。备选：手删行 + 插件留启用态——会回挂，否决。

### D3: 萤火虫怪癖保真移植

现状 `level_up_effect` 把英雄坐标传入 area_size 参数，萤火虫发射区域随英雄站位漂移。移植按现状行为照抄（行为保真是本变更的契约——规格场景明确"视觉表现与移植前一致"），怪癖不在本次修正；若要修正属独立一行改动，留给后续观感校准时决定。备选：顺手改传默认区域——引入视觉变化，违反演出保持承诺，否决。

### D4: 下架次序（防引用悬空，每步可独立验证）

1) 萤火虫资产拷入项目 → 2) EffectManager 切到内部实现，全项目扫描确认 vfx_library 仅剩 autoload 注册 → 3) 停用 vfx_library 插件（自动卸 VFX/EnvVFX）→ 4) 停用 fx 插件（自动卸 Fx）→ 5) 删除 addons/vfx_library 目录 → 6) headless 启动 + 全测试套 + 按路径与 uid 双口径复扫零残留。git 提交按步骤切分，任何一步出问题可单步回滚。

### D5: fx 停用而非删除（资产边界）

fx 是 fx-addon-isolation 等 7 个规格家族背书的可移植库（设计上可 submodule 到任意 Godot 项目）。本项目停用插件 = 卸 Fx autoload + 移出 enabled 清单，文件与规格原样留档；未来要用时走"移植进 EffectManager"原则（与 add-window-shake 的 D1 同款）。备选：连 fx 一起删——7 个规格家族随之失效，否决。

## Risks / Trade-offs

- [vfx_library 删除后有未发现的引用浮出（.tscn 内 uid 引用不显路径）] → 删除前按路径与已知 uid（vfx.gd、env_vfx.gd、fireflies 场景、firefly 纹理）双口径扫描；删除后 headless 启动断言无 missing resource 报错
- [萤火虫移植引入视觉差异（拷贝改写路径时的细节误差）] → 场景逐字段拷贝、仅纹理路径一行改动；升级演出与移植前目测对比回归
- [插件停用次序错误导致编辑器重挂] → 严格按 D4 次序；每步停用后检查 project.godot 对应行确实消失再提交
- [未来有人重新启用 fx/vfx_library 插件导致 autoload 回挂] → effect-library-governance 的"启动后特效 autoload 仅 EffectManager"场景固化为回归断言长期看守
- [add-window-shake 的移植参考材料（vfx.gd 的 screen_shake）随目录删除] → 其 design D3/D4 已完整记录抖动手法参数（步长 0.05s、衰减、重启覆盖、基准复位），且 fx 库 FxScreenShakeEffect 留档可作第二参考，实施无依赖损失

## Migration Plan

纯清理 + 资产拷贝，无存档/数据影响。回滚 = git revert（资产拷贝与目录删除均由 git 追踪）。实施完成后的 project.godot 与 addons/ 的 git diff 即验收清单：[autoload] 少三行、enabled 清单少两项、addons/vfx_library 整目录删除、addons/fx 零 diff、scenes/images 各多一个新资产。

## Open Questions

（无——萤火虫怪癖已定保真移植，修正留观感校准期再议；fx 去留明确出界。）
