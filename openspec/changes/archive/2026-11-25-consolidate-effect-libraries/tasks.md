## 1. 萤火虫移植

- [x] 1.1 拷贝 `fireflies.tscn` → `scenes/fireflies.tscn`、`firefly.png` → `images/firefly.png`，场景内纹理引用改指新路径，验证：场景可独立实例化、粒子参数与源场景逐字段一致（仅纹理路径一行差异）
- [x] 1.2 EffectManager 内联 create_fireflies 等价实现（preload 项目场景、同参数语义/挂载位置/销毁时序，含现状"区域随英雄站位漂移"怪癖保真），`level_up_effect` 替换 EnvVFX 调用，验证：升级演出萤火虫与移植前目测一致
- [x] 1.3 headless 回归：升级演出节点创建/销毁时序断言，飘字与萤火虫同刻触发，progression-sfx 相关测试不回归

## 2. 插件停用与 autoload 卸除

- [x] 2.1 全项目引用扫描：确认 scripts/scenes/test 对 addons/vfx_library 仅剩 autoload 注册（路径 + 已知 uid 双口径），验证：扫描结果清单留档
- [x] 2.2 停用 vfx_library 插件（自动卸 VFX/EnvVFX），验证：project.godot [autoload] 无 VFX/EnvVFX、enabled 清单无 vfx_library、headless 启动正常
- [x] 2.3 停用 fx 插件（自动卸 Fx），验证：[autoload] 无 Fx、enabled 清单无 fx、headless 启动正常，且 addons/fx 全目录 git diff 为空

## 3. vfx_library 下架

- [x] 3.1 删除 `addons/vfx_library/` 目录，验证：headless 启动无资源缺失报错、既有全测试套通过
- [x] 3.2 零残留复扫：全项目（路径 + uid 双口径）无 addons/vfx_library 匹配，验证：扫描输出为空

## 4. 收尾与看守

- [x] 4.1 把"启动后 [autoload] 特效入口仅 EffectManager"固化为回归断言（纳入既有测试体系），验证：断言运行通过
- [x] 4.2 `openspec validate consolidate-effect-libraries` 通过，且 add-window-shake 与本 change 同时有效
