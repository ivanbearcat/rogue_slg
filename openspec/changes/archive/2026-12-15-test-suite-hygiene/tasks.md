# Tasks

## 1. B5 脚本缺陷修复（先行，成本最低）

- [x] 1.1 `end_settlement/startup_probe.gd`、`flow_probe.gd`：`_ready` 中补 `get_tree().current_scene = null` 自保行（bgm_routing_smoke_test 同款惯例，摘除当前场景注册避免被 change_scene 释放）。验证：headless 运行两个探针场景，90s 内正常退出且打印探针结论（不再 TIMEOUT）
- [x] 1.2 删除 `test/scripts/buff/run_buff_tests.gd`（含 .uid），先 grep 确认项目内无引用。验证：`grep run_buff_tests` 仅剩 openspec 归档文档；`buff_test_scene.tscn` 场景版复跑仍为 85 用例口径
- [x] 1.3 `test/scripts/buff/validate_integration.gd`：头部用法注释改为"入口 = integration_test_scene.tscn（27/0），勿以 -s 直跑"，并加 -s 环境守卫（检测到 headless -s 时打印明确指引后 quit）。验证：`godot --headless -s validate_integration.gd` 输出指引并正常退出；`integration_test_scene.tscn` 复跑 27/0
- [x] 1.4 `test/scripts/save/save_close_checker.gd` 头部注明运行契约：必须紧跟 `save_close_test.tscn` 运行；`save_flow_test`、`totals_probe` 等会清空共享存档槽（user://save.bin），中间插入即误报。验证：注释落盘，无代码行为变化（checker 复跑与改前结果一致）

## 2. B3 headless 同步回退（唯一生产代码改动）

- [x] 2.1 `scripts/autoload/scene_manager.gd` 的 `preload_scene()` 首行加 `DisplayServer.get_name() == "headless"` 判定，命中直接 return（不发起 threaded request；change_scene_preloaded 走既有同步回退路径）。验证：headless 复跑四件套——`bgm_routing_smoke_test.tscn`（矩阵全 OK）、`scene_flow_test.tscn`（步骤全过）、`save_flow_test_phase2.tscn`（不再挂死且复验通过项无回退）、`splash_leak_regression.gd`（-s 直跑打印 EXIT_CODE=0）
- [x] 2.2 窗口模式抽查：编辑器正常启动进游戏，选人→进战局正常（预加载提速路径未受影响）。验证：人工开局一局确认转场正常，或经 game_eval 检查 change_scene_preloaded 仍走 threaded 分支

## 3. B1 buff 测试修复

- [x] 3.1 `test/scripts/buff/buff_test_helper.gd` 增加静态兜底函数：meta 缺 `buff_icon` 时按 `buff_id` 从 `config/buff.json` 取真实图标路径，查不到用确认存在的通用占位图标；10 个 `test_*.gd` 的 `create_and_set_buff` 各接入一行调用。验证：headless 跑 `buff_test_scene.tscn`，85 用例中此前 9 个失败用例（free_refresh/tax_collector/fragile/iron_wall/chromatic_frenzy/extra_power_slime/power_cap_up/slime_tide/iron_stomach）全部转 PASS，Total 0 failed
- [x] 3.2 iron_wall clear_buff 裁决落地：先查 `config/buff.json` 中 iron_wall 的可移除性与 `clear_buff` 生产调用链；若存在移除路径则按兄弟 buff 惯例补对称实现（defense -1 + 移除图标节点），若为一次性永久被动则改测试断言为"clear 不回退"。验证：`test_desperation_buffs.gd` 的 test_iron_wall_buff 全断言通过，且裁决依据记录在提交说明

## 4. B4 fireflies 测试对齐

- [x] 4.1 `test/scripts/effect/fireflies_port_test.gd` 期望值更新为当前资源实参（lifetime 1.5、scale_amount_min 0.1，以 scenes/fireflies.tscn 为准）。验证：headless 复跑 `fireflies_port_test.gd`，30/30 PASS

## 5. B2 i18n 帮助文本同步

- [x] 5.1 以 `main.tscn` 帮助快捷键 Label 当前文本（563 字符）为 KEY：在 `locale/translations.csv` 新增该 key 行，并走 `tools/` 既有 MT/合并脚本（build_gap_mt / merge_gap_mt / fill_loc 等）补 9 语言译文与 `config/config_table.xlsx` 翻译表单元格。验证：CSV/Excel 中能以该 key 命中且与场景文本逐字符一致
- [x] 5.2 重导入翻译产物：`Godot --headless --import` 重建 .translation。验证：导入无报错，.translation 文件时间戳更新
- [x] 5.3 复验 i18n 双测试：`check_help_shortcut_alignment.gd`（①②⑤ 全过、RESULT PASS）与 `check_hot_switch.gd`（PASS）。验证：两条命令退出码 0

## 6. B6 诊断工具归档

- [x] 6.1 全局清点引用：grep `res://test/` 与 `test/scripts/`、`test/scenes/` 的交叉引用（含 .tscn ext_resource 路径、.gd load 路径、openspec 现行 changes 中的引用）。验证：引用清单落盘到任务说明，归档文档中的历史路径明确不改
  - 迁移目标入站引用清点（res://test/ 口径，全项目 grep，.godot/openspec/test 自身除外）：
    - `check_phase7.gd`（test 顶层）——零入站引用
    - `scripts/scene/hotzone_probe.gd`——仅 `test/scenes/hotzone_probe.tscn` ext_resource 引用（该 tscn 是 test/scenes/ 目录唯一内容，随迁 test/diag/，ext_resource 路径同步更新）
    - `scripts/scene/hotzone_click_logger.gd`、`live_click_logger.gd`、`live_scan.gd`、`live_scan2.gd`——零入站引用（game_eval 注入式，按头部用法路径手工调用）
    - `scripts/scene/skill_hover_diag.gd`——仅同名 .tscn ext_resource 引用（三件套随迁）
    - `scripts/buff/float_icon_probe.gd`、`score_board_float_probe.gd`——仅同名 .tscn ext_resource 引用（三件套随迁）；二者代码内写截图到 `res://test/scripts/buff/out/...`（输出目录不随迁，路径仍有效）
    - `splash_leak_regression.gd`——零入站引用（6.3 裁决转正，留原地）
  - openspec 现行 changes 中仅本变更文档提及上述名称（计划文本，非代码引用）；`add-scene-bgm` 零引用
  - 归档文档（openspec/changes/archive/**）中的历史路径保持原貌不改
- [x] 6.2 迁移三件套（.gd + .uid + .tscn）：诊断类（check_phase7、splash_leak_regression、scene/hotzone_probe、hotzone_click_logger、live_click_logger、live_scan、live_scan2、skill_hover_diag）→ `test/diag/`；视觉探针（buff/float_icon_probe.*、score_board_float_probe.*）→ `test/visual/`；同步修正各文件头部用法注释中的路径；理清 `test/scenes/hotzone_probe.tscn` 与 `test/scripts/scene/hotzone_probe.gd` 的对应关系。验证：迁移后 `res://test/` 引用 grep 零断链
- [x] 6.3 splash_leak_regression 定去留：结合 2.1 复验结果——通过则转正为活测试（留原地并入回归口径），仍不通过则留 `test/diag/` 并在头部标注失效原因。验证：处置决定与文件位置一致
- [x] 6.4 迁移后全量复跑活测试套件（第 1–5 组全部入口）。验证：无因路径迁移产生的断链/加载失败，全绿口径成立

## 7. 收口

- [x] 7.1 全量 headless 回归：按体检同口径复跑全部活测试入口（根目录 headless 9 项、effect 3 项、save 4 项、buff 场景+validate、audio 5 项、scene 7 项、end_settlement 3 项），记录 35/35 全绿。验证：各入口退出码/PASS 行留档

## Workflow follow-up

- 归档前先 `openspec sync`：把 platform-meta「语言热切换」delta 并入主 spec（项目规则：归档不得跳过 sync）。
- 归档后按项目流程 `openspec archive test-suite-hygiene` 并验证归档结果。
