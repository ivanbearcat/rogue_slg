# vfx_library 引用扫描留档（task 2.1 / 3.2）

扫描时间：2026-11-24（task 2.1，萤火虫移植完成后、插件停用前）
扫描工具：PowerShell Select-String（简单字符串匹配）
扫描范围：scripts/、scenes/、test/、images/、resources/、shaders/、fonts/、config/、locale/ 全部文件
（.godot/ 引擎缓存与 addons/vfx_library 自身、openspec/ 文档不计入——前两者非项目资产引用面）

## 口径 A：路径 `addons/vfx_library`

| 目录 | 匹配数 |
| --- | --- |
| scripts/ | 0 |
| scenes/ | 0 |
| test/ | 0 |
| images/ | 0 |
| 其余资源目录 | 0 |

## 口径 B：已知 uid（5 个）

| uid | 归属 | 匹配数 |
| --- | --- | --- |
| uid://ecyiymmaj3jv | vfx.gd | 0 |
| uid://qomyut16hnoi | env_vfx.gd | 0 |
| uid://bt3kgg7xyom88 | plugin.gd | 0 |
| uid://c5m8oap0q1r2s | fireflies.tscn（源场景） | 0 |
| uid://bbghnd0vvme2d | firefly.png（源纹理） | 0 |

## 口径 C：project.godot（预期仅剩 autoload 注册与插件启用清单）

```
38: VFX="*uid://ecyiymmaj3jv"
39: EnvVFX="*uid://qomyut16hnoi"
55: enabled=PackedStringArray(..., "res://addons/vfx_library/plugin.cfg")
```

结论：游戏代码（scripts/scenes/test）对 addons/vfx_library 零引用，仅剩
project.godot 中由插件 `_enter_tree` 注册的 VFX/EnvVFX autoload 两行与
enabled 插件清单一项——满足停用插件前置条件（task 2.1 通过）。

---

## task 3.2 复扫（vfx_library 目录删除后）

扫描时间：2026-11-24（addons/vfx_library 目录删除、vfx_library/fx 插件停用后）

### 口径 A：路径 `addons/vfx_library`

游戏资产面（scripts/、scenes/、test/、images/、resources/、config/、locale/、
shaders/、fonts/、addons/godot_ai、addons/godot_sfxr、addons/script-ide、
project.godot）：**无匹配**。

### 口径 B：已知 uid（5 个：vfx.gd / env_vfx.gd / plugin.gd / 源 fireflies.tscn / 源 firefly.png）

同范围：**无匹配**。（project.godot 的过期临时副本 project.godot~*.TMP
已清理——内容为旧 autoload 状态的原子写残留，引擎不加载。）

### 口径 C：project.godot

（[autoload] 无 VFX/EnvVFX/Fx；[editor_plugins] enabled 无 vfx_library、无 fx）

### 甄别说明：addons/fx 内部的命中（非残留，保留不动）

addons/fx（保留的移植库，规格 SHALL NOT 修改其文件）内部有 5 处对
vfx_library 的历史引用——docs/migration_from_vfx_library.md（库自带迁移
文档）与 effects/ 下 4 个场景的素材引用（falling_leaves/fireflies/sparks/
torch_fire.tscn，其中 fireflies.tscn 引用源 firefly.png 的 uid）。这些是
fx 库自身的原始内容，不属游戏代码（scripts/scenes）运行时引用面；fx 插件
已停用、游戏零调用这些场景，不影响游戏运行。删除它们将违反「fx 库文件
完整」要求，故保留。

结论：游戏资产面路径 + uid 双口径零残留（task 3.2 通过）。
