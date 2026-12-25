# Tasks

## 1. 数据基座与精灵表改名

- [x] 1.1 新建 `config/boss_info.json`：`chaos_king` 条目（精灵表名 chaos_boss_Slime、boss_gate_type tongshun、boss_gate_count 3、boss_fixed_curses [attack_weaken]、boss_abilities [chaos_transform]、boss_curse_count 0、boss_extra_elites 0）；`config/stage_info.json` 第 12 关行瘦身仅留 `boss_id`。验证：战局启动加载无报错，第 12 关仍按混沌王配置生成（headless 启动打印条目命中）
- [x] 1.2 改名 `images/character/boss_Slime*.png` 四张 → `chaos_boss_Slime*.png`（Godot 重新导入 .import）；同步 `slime_small.gd` 表名默认字面量与 `test/scripts/scene/tier_visual_smoke_test.gd`、`stage_cadence_smoke_test.gd` 的路径断言。验证：全局检索 `boss_Slime` 引用清零（改名后新名除外），tier 视觉冒烟测试通过

## 2. BOSS 取数统一（同源查注册表）

- [x] 2.1 `game_manager.gd` 新增"选中 boss_id → 注册表条目"查询入口（回退链：`Current.selected_boss` → 第 12 关行 `boss_id` → 空）；`_spawn_boss_slime` 的门槛/固定诅咒/随机诅咒数/额外精英全部改走条目。验证：headless 直调 spawn 路径打印的 gate/诅咒与条目一致
- [x] 2.2 `chaos_transform` 硬编码注册块改为遍历条目 `boss_abilities`；`_record_boss_fixed_curse_refs` 与弱点驱散改读条目 `boss_fixed_curses`（与 spawn 同源）。验证：`stage_cadence_smoke_test.gd` 相关断言更新后通过（弱点驱散与读档重建引用一致）
- [x] 2.3 `slime_small.gd` boss 表名解析改注册表驱动（读 `Current.selected_boss` 查条目精灵表名，回退 `chaos_boss_Slime` 字面量）；`_get_boss_roll_frames` 四色轮换帧同口径。验证：`tier_visual_probe` / `stage_cadence_smoke_test` 中 BOSS 形象断言（`chaos_boss_Slime_red.png`）通过

## 3. 全局状态与存档持久化

- [x] 3.1 `Current` 新增 `selected_boss: String = "chaos_king"`（默认值即旧档回退语义；不进 `reset_run_state` 清单，与 `selected_hero` 同口径）。验证：字段声明后现有脚本解析无报错
- [x] 3.2 `save_manager._build_snapshot` meta 增加 `"boss"`；`splash_menu.gd` 继续路径恢复（`data.meta.get("boss", "chaos_king")`）。验证：`save_flow_test` 快照 round-trip 含 meta.boss；构造缺字段旧档继续可读且回退混沌王

## 4. 选人界面 BOSS 行

- [x] 4.1 `hero_select.tscn` 版式重排（英雄行上移压缩、确认按钮下移）+ 新增 BossRow：`BossCell`（Panel > AtlasTexture 首帧图标 + boss_name 标签）+ 两个空占位格（黑框空面板、不连交互信号）。验证：场景打开无重叠、占位格无图标无名称
- [x] 4.2 `hero_select.gd` BOSS 格交互：`_boss_cells` 映射、`selected_boss_id` 默认选中首格（_ready 应用绿框+名称着色）、悬停/点击/切换复用 `style_box_green`/`_black_box`；确认时写入 `Current.selected_boss`，`run_start` 遥测附 boss_id 第二参数；确认按钮门控不感知 BOSS 行。验证：headless 手动触发信号流（悬停/切换/确认）状态正确
- [x] 4.3 文案进翻译管线：`locale/translations.csv` 新增 KEY（"混沌之王"、"选择BOSS"）+ `locale/mt` 各语言补译。验证：中文默认显示新文案，KEY 已入表

## 5. 选人画面悬停 tooltip

- [x] 5.1 BOSS 格 tooltip 动态绑定：悬停时刻组装（注册表条目弱点句式复用 TooltipFormatter 门槛句构建入口 + "×2 并驱散"说明行；固定诅咒/常驻能力逐条 debuff 格式化）、移出隐藏、清空原生 tooltip_text；空占位格不绑定。验证：headless 触发悬停断言弹窗文本含弱点句、诅咒名与常驻能力名，移出后弹窗隐藏
- [x] 5.2 英雄卡 tooltip 动态绑定：职业名 + 移动力行（hero_property.movement）+ `hero_skill.json` 按职业过滤的技能行（名称+描述）；无配置行职业显示"技能待实装"占位行。验证：headless 断言士兵卡含三技能名、法师/弓手卡含占位行与移动力
- [x] 5.3 新增文案 KEY（"技能待实装"、"移动力：N 格"句式所需词）进 `translations.csv` + mt 各语言。验证：KEY 入表，语言热切后再次悬停显示实时语言

## 6. 集成回归

- [x] 6.1 `hero_select_interaction_probe.gd` 扩展 BOSS 行断言：初始首格选中态、空占位格不可交互且无 tooltip、悬停变绿/移开回黑、点击切换选中、确认后 `Current.selected_boss` 正确、悬停 tooltip 显示/移出隐藏基本行为；职业卡既有断言不动。验证：探针 headless 通过
- [x] 6.2 全链路回归：选人确认 → 第 12 关 BOSS 形象/门槛/固定诅咒/常驻能力与选中一致；继续游戏恢复后形象与诅咒一致；现有 headless 套件（scene_flow / save_flow / stage_cadence / tier_visual / telemetry / tooltip 相关）全绿。验证：套件运行输出全绿 + 第 12 关冒烟截图/日志核对

## Workflow follow-up

- 归档前先 `openspec sync` 把三个 delta 并入主 spec（项目规则：归档不得跳过）
- 归档变更并核对主 spec 版本
