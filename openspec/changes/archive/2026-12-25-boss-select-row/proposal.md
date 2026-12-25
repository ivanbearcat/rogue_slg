# Proposal

## Why

当前最终 BOSS（混沌王）是唯一硬编码事实：玩家无法选择对手，数据内联在 stage_info.json 第 12 关、常驻能力硬编码在生成逻辑里。选人界面是 run 的起点，把 BOSS 选择放进这里（与英雄选择同屏同交互），为后续扩充更多 BOSS 打好数据与交互的地基。

## What Changes

- 选人界面在英雄卡与确认按钮之间新增一行 BOSS 选择格：图标用 BOSS 精灵表首帧（场景预设 AtlasTexture），带名称标签；交互（悬停绿框/点击选中/切换复原）完全复用英雄卡三件套
- 职业卡与 BOSS 格接入悬停 tooltip（TooltipManager 动态绑定）：职业卡显示移动力与技能简介（无配置行的占位职业显示"技能待实装"）；BOSS 格显示弱点门槛（含 ×2 与驱散说明）、固定诅咒与常驻能力
- 进入选人画面默认选中第一格（混沌之王）；确认出征时写入 `Current.selected_boss` 并随 `run_start` 遥测附带 boss_id
- 选中格子决定战局最终 BOSS 的形象（精灵表）、弱点门槛与固定诅咒、常驻能力
- 新增 `config/boss_info.json`：boss_id → 精灵表名/弱点门槛/固定诅咒/常驻能力，作为 BOSS 数据唯一真值源；第 12 关行只留 boss_id 兜底
- BOSS 生成、弱点驱散、读档重建三处统一按选中 boss_id 查表取数（当前分散读 stage 行）
- `chaos_transform` 常驻能力从硬编码注册改为按 BOSS 配置注册
- **重命名** `images/character/boss_Slime*.png` 四张表 → `chaos_boss_Slime*.png`（为后续不同 BOSS 的表名区分），slime_small 表名映射改为按 boss 身份查（读 `Current.selected_boss`）
- 存档新增 `meta.boss`；继续游戏恢复；旧档缺字段回退 `chaos_king`
- BOSS 行空格子以禁用交互的黑框空面板占位，预留后续 BOSS 选项
- 新增文案（BOSS 名称、行标题）进 translations.csv 与 mt 翻译管线

## Capabilities

### New Capabilities

（无——BOSS 行属于既有选人界面能力，BOSS 数据/生成属于既有史莱姆与 BOSS 域）

### Modified Capabilities

- `hero-and-select`: 选人界面新增 BOSS 选择行的交互契约（默认选中、悬停/点击/切换、确认写入 Current.selected_boss），原三职业卡片契约不变
- `slimes-and-bosses`: "BOSS 关卡配置契约"改为 BOSS 注册表契约（boss_info.json 按选中 boss_id 取数，第 12 关行字段让位）；"BOSS 史莱姆"形象来源改为按选中 BOSS 的精灵表；"混沌变换能力"注册来源改为 BOSS 配置；精灵表命名带 chaos 前缀
- `platform-meta`: 新增"BOSS 选择随存档持久化"——meta.boss 落盘、继续游戏恢复、旧档回退混沌王，读档重建的 BOSS 形象与诅咒和存档选择一致
- `tooltips`: 新增"选人画面悬停 tooltip"——职业卡与 BOSS 格的动态绑定挂接点（悬停显示/移出隐藏/悬停时刻翻译格式化），占位职业"技能待实装"占位行，BOSS 格内容结构（弱点行含 ×2 与驱散说明）

## Impact

- 场景：`scenes/hero_select.tscn`（新增 BOSS 行节点 + 版式重排——英雄行上移/确认按钮调整）
- 脚本：`scripts/ui/hero_select.gd`（BOSS 格子交互）、`scripts/autoload/current.gd`（selected_boss）、`scripts/autoload/save_manager.gd`（meta.boss）、`scripts/ui/splash_menu.gd`（继续游戏恢复）、`scripts/game_manager.gd`（_spawn_boss_slime/_record_boss_fixed_curse_refs 查表化）、`scripts/slime_small.gd`（表名映射）
- 数据：`config/boss_info.json`（新建）、`config/stage_info.json`（第 12 关字段瘦身）、`locale/translations.csv` + `locale/mt/*`（新 KEY）
- 资源：`images/character/boss_Slime*.png` → `chaos_boss_Slime*.png`（含 .import 再生成）
- 测试：`test/scripts/scene/hero_select_interaction_probe.gd`（BOSS 行交互与 tooltip 扩展）、`test/scripts/scene/tier_visual_smoke_test.gd`、`test/scripts/scene/stage_cadence_smoke_test.gd`（表路径/注册表断言）
- tooltip 基建：复用 `TooltipManager` 弹窗与 `TooltipFormatter` 格式化（BOSS 门槛句式/着色常量），`scripts/ui/hero_select.gd` 新增动态绑定，无新 popup 组件
- 存档兼容：旧档无 meta.boss 回退 chaos_king，行为不变
