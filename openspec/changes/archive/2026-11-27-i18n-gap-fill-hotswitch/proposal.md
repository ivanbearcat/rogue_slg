# i18n 补缺 + 语言热切换修复

## Why

KEY 表本地化管线落地后仍存在两类用户可见缺陷：① 约 125 条文案从未登记进「翻译」sheet（帮助页 18 个标签与 14 块整段 BBCode tooltip、战斗栏按钮、历史记录、自带技能名/描述等），任何非中文语言下都显示中文；② 切换语言只刷新场景静态文本，代码里 `tr()` 烤进 Label 与 `set_tooltip(…, format_*(…))` 预格式化的文本保持旧语言，产生"有些翻译有些残留"。翻译表是所有新文案的唯一漏斗，缺口不清零会随每次迭代继续扩大（audit 也扫不到 config/*.json 展示字段）。

## What Changes

- **翻译表补齐（数据）**：向 `config_table.xlsx`「翻译」sheet 登记全部缺口 key——帮助页标签 18 条 + 帮助页 tooltip 整段 blob 14 条 + 战斗栏按钮/右键取消/历史记录/关卡/加载中/骰型等级奖励/快捷键等 ~10 条 + `hero_skill.json` 6 条 + `buff.json`"金币霸主"1 条；9 语列走既有机翻闭环（`locale/mt/*.json` + `merge_mt/fill_loc/check_mt`），zh_TW 用 OpenCC 预转换，zh_CN 同文；重跑 `export_loc.py` 直至缺翻=0、校验错=0。
- **语言热切换 · tooltip 懒格式化（方案 B）**：`TooltipManager` 新增"存源数据、悬停时再格式化"的动态绑定 API（与既有 `set_skill_tooltip`/`rich_tooltip` 动态路径统一）；迁移 18 处预格式化绑定（金币技能槽位×6、商店 BUFF/金币技能图标×7、难度图标×2、掉落选择按钮×1 等）。顺带修复商店 BUFF tooltip 的家族计数/共振层数被绑定时点冻结的隐藏问题。
- **语言热切换 · label 逐点重赋值（方案 A1）**：主菜单"继续游戏"按钮（含关卡/回合进度行）、金币技能槽位名标签、关卡横幅等 ~5 处，按 `buff_debug_panel`/`help_ui` 先例补 `NOTIFICATION_TRANSLATION_CHANGED` 重赋值。
- **audit 扩展（防再发，工具）**：`tools/i18n_audit.py` ① 增加 `config/*.json` 展示字段扫描（`skill_name`/`skill_tooltip` 等，堵 hero_skill 类漏报）；② 识别括号拼接的多行字符串字面量，重组整串后与 keys 精确比对（帮助页 blob 形态，零漏报零误报）。

## Capabilities

### New Capabilities
- `i18n-hot-switch`: 运行中切换语言时的界面刷新契约——场景静态文本、代码设置的标签文本、已绑定 tooltip 全部按当前语言显示；数据型 tooltip 在显示（悬停）时刻才做翻译与格式化，不缓存成品翻译文本（同时保证家族计数等动态数据实时）；语言名等专有名词维持不翻译纪律。

### Modified Capabilities
<!-- 无：帮助页/自带技能/金币技能 tooltip 的既有需求不变，本次是补齐数据与刷新机制使其成立；既有 spec 钉死的 set_tooltip 调用形态属实现细节，观察行为不变 -->

## Impact

- **表格/数据**：`config/config_table.xlsx`（「翻译」sheet 新增 ~125 行，写前自动备份）、`locale/translations.csv`（重导出）、`locale/mt/*.json`（9 语机翻分片，合并入档）
- **代码**：`scripts/autoload/tooltip_manager.gd`（动态绑定 API 与 `_tooltip_data` 结构，回归面为全部 tooltip 消费者）、`scripts/ui/splash_menu.gd`、`scripts/autoload/current.gd`、`scripts/game_manager.gd`、`scripts/ui/drop_selection_ui.gd`；`scripts/ui/help_ui.gd` 源码形态不动
- **工具**：`tools/i18n_audit.py`
- **验证**：`test/check_phase9.gd` 样本矩阵扩展（帮助页标签/整段 tooltip/自带技能/槽位标签）+ 逐语言冒烟（既有流程）；发布门槛维持 `export_loc.py` 缺翻=0、校验错=0、audit 缺口=0
- **风险提示**：`TooltipManager` 为 autoload 核心，迁移需保持旧 `set_tooltip(String)` 签名兼容（纯静态场景如 help_ui 继续使用）；机翻最常见事故是占位符/BBCode 被改，由既有导出校验拦截
