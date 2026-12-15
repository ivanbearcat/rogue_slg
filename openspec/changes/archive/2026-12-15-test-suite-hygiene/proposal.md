# Proposal: test-suite-hygiene

## Why

2026-12-14 全量测试体检（Godot 4.8-stable headless 实跑）显示 35 个可自动运行入口中 27 个全绿，但存在 5 类实证问题：9 个 buff 用例因测试 meta 漂移失败、i18n 对齐守护抓到帮助页文本真实漂移、`load_threaded` 预加载路径在 4.8 headless 下全线失效（4 个测试挂死/失败，同步路径正常，文档记录 4.7.2 通过）、fireflies 测试期望落后于已调参资源、若干测试脚本自身缺陷（自毁挂死、重复实现、隐含运行契约），且约 10 个诊断工具混居在活测试目录中无法区分。每次回归验证都要先人工排雷，测试网的可信度被侵蚀。

## What Changes

- **B1 buff 测试修复**：9 个失败用例（free_refresh / tax_collector / fragile / iron_wall / chromatic_frenzy / extra_power_slime / power_cap_up / slime_tide / iron_stomach）根因是测试内联 meta 缺 `buff_icon` 键，而 buff 实现首行即 `load(buff_meta["buff_icon"])`（生产 meta 来自配置表有该键）。在测试 helper 层统一注入 `buff_icon`（对齐生产形状），使 9 用例复活；同步裁决 `iron_wall_buff.clear_buff()` 空实现与测试期望"clear 时 -1"的矛盾（以设计意图定实现或改测试）。
- **B2 i18n 漂移修复**：main.tscn 帮助快捷键文本（563 字符）在 `locale/translations.csv` 无对应 key（连近似匹配都没有）、Excel 同缺，9 语言 translate 全回退。同步 CSV + config_table.xlsx 后重导入 .translation，使 9 语言命中而非回退。
- **B3 headless 预加载路径恢复**：`scene_manager.gd` 的 `preload_scene()`（`load_threaded_request`）在 4.8 headless 下线程编译断链（orchestrator preload score_token/score_balloon 失败 → skill_system 编译失败）或永不完成（`-s` 模式）。在 SceneManager 增加 headless 环境判定，headless 下自动退回同步加载，复活 4 个测试：bgm_routing_smoke_test、scene_flow_test、save_flow_test_phase2、splash_leak_regression。窗口模式真实游戏行为不变。
- **B4 fireflies 测试对齐**：`fireflies.tscn` 已调参（lifetime 1.5、scale_amount_min 0.1），`fireflies_port_test` 仍期望 3.0/0.5（28/30 过、2 败）。以代码为准更新测试期望值。
- **B5 脚本缺陷修复**：
  - `end_settlement/startup_probe.gd`、`flow_probe.gd`：补 `get_tree().current_scene = null` 自保行（bgm_routing_smoke_test 同款惯例），消除自毁挂死；
  - 删除 `buff/run_buff_tests.gd`（双重缺陷的重复实现：`-s` 下 Current.target_score getter 依赖场景节点 Nil 崩溃 + test_runner SceneTree→Node2D 类型不匹配；场景版 `buff_test_scene.tscn` 才是正主）；
  - `buff/validate_integration.gd`：以场景孪生 `integration_test_scene.tscn`（27/0 通过）为唯一入口，修正或标注 headless 直跑不可用；
  - `save/save_close_checker.gd` 头部注明运行契约（必须紧跟 save_close_test 运行；`save_flow_test`、`totals_probe` 等会清空共享存档槽）。
- **B6 诊断工具归档**：将非自动测试的一次性工具迁出活测试目录——`check_phase7.gd`（纯打印无断言）、`splash_leak_regression.gd`（已失效，若 B3 修复后复验通过则转正为活测试）、`scene/hotzone_probe.gd`、`hotzone_click_logger.gd`、`live_click_logger.gd`、`live_scan.gd`、`live_scan2.gd`、`skill_hover_diag.gd`（game_eval 注入式诊断）迁至 `test/diag/`；视觉探针 `buff/float_icon_probe.*`、`score_board_float_probe.*`（需窗口渲染，用法即不带 --headless）迁至 `test/visual/`；同步修正各文件头部用法注释中的路径。若项目工具脚本有引用这些路径，一并更新。

## Capabilities

### New Capabilities

（无——本变更全部为测试工程修复与数据同步，不引入新的系统行为。）

### Modified Capabilities

- `platform-meta`：「语言热切换」需求——将"帮助页快捷键列表"细化为 MUST-HIT 契约：帮助页快捷键列表的源文本 SHALL 存在于翻译表（CSV key 与 Excel 翻译表单元格逐字符一致），各已配置语言 translate 命中该 key，而非落入"查表未命中回退中文"兜底。其余语言热切换行为不变。

## Impact

- **测试目录**：`test/` 下约 15 个脚本/场景修复、修改或迁移（B1/B4/B5/B6）。
- **生产代码（唯一一处）**：`scripts/autoload/scene_manager.gd` 增加 headless 同步回退分支（B3）；`scripts/buff/iron_wall_buff.gd` 视 B1 裁决结果可能补 clear_buff 实现。
- **本地化数据**：`locale/translations.csv`、`config/config_table.xlsx`、重导入生成的 `.translation` 产物（B2）。
- **不涉及**：存档格式、战斗/计分逻辑、配置表结构（仅内容行同步）、场景节点结构。
- **风险**：B3 改动 autoload 敏感区（SceneManager），需全量回归 headless 套件确认无副作用；B2 需重导入翻译资源后复验 9 语言命中。
