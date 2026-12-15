# Design: test-suite-hygiene

## Context

体检证据与动机见 proposal.md「Why」。补充三条实现层面的关键事实：

- **helper 重复**：`create_and_set_buff` 在 10 个 `test_*.gd` 中各自重复定义（每个 L26），meta 直传 buff 构造函数；9 个失败用例的内联 meta 均缺 `buff_icon`，而 buff 脚本 `set_buff()` 首行即 `load(buff_meta["buff_icon"])`，缺 key 触发运行时错误中断函数，属性修改永远执行不到。
- **clear_buff 现状**：`Buff` 基类（`scripts/buff/buff.gd:41`）的 `clear_buff()` 本身就是 `pass`；多数 buff 子类各自实现了真实清理。`iron_wall_buff` 的空 clear_buff 与基类同形，但测试契约（set/clear 对称）要求有实现。
- **headless 判定**：Godot 4.8 中 `DisplayServer.get_name() == "headless"` 是可靠的 headless 识别方式；`change_scene_preloaded` 已内建同步回退路径（`load_threaded_get_status` 为 INVALID 时跳过取回、由 `change_scene` 同步 load），因此 B3 的最小切口在 `preload_scene()`。

## Goals / Non-Goals

**Goals:**

- 全部可自动运行入口恢复绿色（27 → 35/35，B6 迁移后口径为活测试入口）
- 活测试与诊断工具在目录上可区分，`test/` 顶层只剩可自动运行入口
- 唯一的生产代码改动（SceneManager headless 回退）对窗口模式零行为变化
- i18n 守护（check_help_shortcut_alignment）恢复 PASS 并沉淀为 platform-meta 的 MUST-HIT 契约

**Non-Goals:**

- 不重构 buff 测试框架（不合并 10 份重复 helper 以外的结构）
- 不补齐 check_phase7 等诊断工具的断言能力（它们保持工具属性，只搬家）
- 不处理引擎升级本身的兼容问题（4.7→4.8 的 threaded 行为变化只在测试路径规避）
- 不改动存档格式、战斗逻辑、配置表结构

## Decisions

### D1（B3）headless 回退只加在 `preload_scene()`，不动 `change_scene`

`preload_scene()` 首行判定 `DisplayServer.get_name() == "headless"`，命中时直接 return（不发起 threaded request）。后续 `change_scene_preloaded` 因 status 为 INVALID 走既有同步回退；`splash_leak_regression` 类的同步 `load()` 也不会再被 in-progress threaded request 卡死。

- 备选 A：在 `change_scene_preloaded` 里判定——不选，因为它已内建回退逻辑，重复判定徒增分支。
- 备选 B：把 orchestrator 的 `const preload` 改运行时 `load()`——不选，改动生产代码面更大，且绕过的是症状不是通路。
- 窗口模式不受影响（get_name 非 headless），真实游戏的预加载提速保持原样。

### D2（B1）meta 缺键在 helper 层统一兜底，而非逐测试手补

兜底顺序：meta 缺 `buff_icon` 时按 `buff_id` 从 `config/buff.json`（行为唯一真值源）取真实图标路径；查不到再用一张确认存在的通用占位图标。落点选在共享处：若测试文件已有共同基类则在基类 `create_and_set_buff` 兜底；现实是 helper 重复了 10 份，则把兜底收敛为 `buff_test_helper.gd` 中的静态函数，10 处 `create_and_set_buff` 各加一行调用（不做大合并，控制改动半径）。

- 备选：buff 脚本改 `buff_meta.get("buff_icon", 兜底)` 防御——不选，生产路径 key 一直存在，防御会掩盖测试与生产形状漂移这类问题（本次体检正是靠它暴露的）。

### D3（B1）iron_wall clear_buff 按"可移除性"裁决

实现前先查 `config/buff.json` 与调用链：若 iron_wall 在游戏中存在被移除的路径（商店刷新/替换、clear 调用点），则补对称实现（defense -1 + 移除图标节点，对齐有实现的兄弟 buff）；若它本质是一次性永久被动，则改测试断言（clear 不回退）。裁决标准写死在任务里，避免实现与测试互相将就。

### D4（B2）i18n 同步走既有工具链，不手改 xlsx

流程：以 main.tscn 当前文本为 KEY 新增 `locale/translations.csv` 行 → 用 `tools/` 下既有 MT/合并脚本（build_gap_mt / merge_gap_mt / fill_loc 等）补 9 语言译文与 Excel 翻译表 → `godot --headless --import` 重导入 → 复验 `check_help_shortcut_alignment` 与 `check_hot_switch`。

- 备选：openpyxl 手写 xlsx 单元格——不选，项目已有成套 i18n 工具（宁可复用）；译文质量由 MT 脚本既有流程保证，与既有文案同水准。

### D5（B5）run_buff_tests.gd 删除而非修复

它相对场景版 runner 缺两样结构性能力：装配 mock game_manager（Current.target_score getter 依赖场景节点）、Node2D 类型契约（test_runner 字段）。修复意味着重写 90% 逻辑成场景版的影子，无独立价值。`validate_integration.gd` 保留文件但在头部注明"入口 = integration_test_scene.tscn，勿以 -s 直跑"，并加显式守卫（检测到 -s 环境时打印明确指引后退出），把失败变成可读信息。

### D6（B6）迁移按"移动 .gd + .uid + .tscn 三件套 + 全局引用清点"执行

新布局：`test/diag/`（check_phase7、splash_leak_regression、hotzone_*、live_*、skill_hover_diag）、`test/visual/`（float_icon_probe.*、score_board_float_probe.*）。迁移前 grep `res://test/` 全项目引用（含 .tscn 的 ext_resource 路径与 .gd 的 load 路径），逐处更新；`test/scenes/hotzone_probe.tscn` 与 `test/scripts/scene/` 的对应关系在迁移时一并理清。openspec 归档文档中的历史路径不改（历史记录保持原貌）。迁移后活测试全量复跑一次，确认无断链。

## Risks / Trade-offs

- [B3 改动 autoload 敏感区] → 改动仅 2 行且只在 headless 生效；迁移后全量复跑 headless 套件 + 用户窗口模式抽查一次开局/读档。
- [B2 重导入触碰全部 .translation] → 先备份 locale/ 目录；复验跑 check_hot_switch（语言热切换）与守护测试双重确认；失败可回滚 CSV 后重新导入。
- [B1 兜底图标与生产不一致] → buff.json 命中时用的是真值，仅占位兜底极端情况；断言的是数值属性，不依赖图标内容。
- [D3 若补 clear_buff 会改变游戏内 buff 移除行为] → 先以配置与调用链证据裁决，存疑时维持现状只改测试，游戏行为变更另行立项。
- [B6 迁移遗漏引用] → 全局 grep 清点 + 迁移后全量复跑兜底。
