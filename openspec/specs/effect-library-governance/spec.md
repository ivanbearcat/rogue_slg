# effect-library-governance Specification

## Purpose

约束游戏侧特效的依赖纪律：运行时特效统一经 EffectManager 收口，外部特效库只作移植素材不作运行时依赖，启动加载面不驻留零调用的特效库，被下架的插件库零残留。

## Requirements

### Requirement: 运行时特效统一收口 EffectManager

游戏代码（scripts/ 与 scenes/ 下的脚本与场景）SHALL 通过 EffectManager 触发运行时特效，SHALL NOT 直接调用外部特效库入口（VFX / EnvVFX / Fx autoload）。需要外部特效库的能力时 SHALL 将其实现移植进 EffectManager 后使用。

#### Scenario: 升级萤火虫经 EffectManager

- **WHEN** 英雄升级演出进行
- **THEN** 萤火虫由 EffectManager 内部实现提供，视觉表现与移植前一致：与升级飘字同刻触发、锚定英雄、飘字演出结束后销毁

#### Scenario: 引用扫描零外部特效库

- **WHEN** 扫描 scripts/ 与 scenes/ 的全部脚本与场景资源
- **THEN** 不出现对 addons/ 下特效库的运行时调用或资源引用

### Requirement: 特效类 autoload 纪律

project.godot 的 autoload 清单 SHALL 仅含 EffectManager 一个特效入口；VFX 与 EnvVFX SHALL 随 vfx_library 插件停用而移除；Fx SHALL 随 fx 插件停用而移除。游戏启动 SHALL NOT 加载任何游戏代码零调用的特效库。

#### Scenario: 启动后特效 autoload 仅一个

- **WHEN** 游戏启动完成
- **THEN** project.godot 的 [autoload] 清单中特效入口仅 EffectManager，无 VFX / EnvVFX / Fx

#### Scenario: 启动加载面干净

- **WHEN** 游戏启动
- **THEN** 不实例化任何 addons/ 下的特效库运行时，零调用特效库不驻留内存

### Requirement: vfx_library 下架零残留

addons/vfx_library 目录 SHALL 移除（停用其插件后删除）；全项目 SHALL 无任何指向该目录的引用残留——脚本 preload/load、场景 ext_resource、autoload 注册、插件启用清单、uid 引用均零匹配。

#### Scenario: 引用零残留

- **WHEN** 在全项目范围按路径与已知 uid（vfx.gd、env_vfx.gd、fireflies 场景、firefly 纹理）双口径扫描 addons/vfx_library
- **THEN** 除 git 历史外无任何匹配

#### Scenario: 移除后游戏正常

- **WHEN** addons/vfx_library 删除后启动游戏
- **THEN** headless 启动无资源缺失报错，既有全测试套通过

### Requirement: fx 库资产保留

addons/fx 目录与其规格家族 SHALL 保留：本项目仅停用其插件启用态（从而卸除 Fx autoload），SHALL NOT 删除其文件或修改其规格内容。

#### Scenario: fx 库文件完整

- **WHEN** 本变更完成后检查 addons/fx
- **THEN** 目录内文件与变更前一致，仅插件启用状态不同

#### Scenario: fx 规格不受影响

- **WHEN** fx 家族规格（fx-engine、fx-addon-isolation 等）被校验
- **THEN** 其内容与本变更前一致，未因插件停用而修改
