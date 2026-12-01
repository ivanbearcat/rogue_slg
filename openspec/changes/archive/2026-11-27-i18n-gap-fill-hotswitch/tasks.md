# Tasks · i18n 补缺 + 语言热切换

## 1. 工具扩展（audit + 导出校验）

- [x] 1.1 `tools/export_loc.py` 增加"key 与每语译文换行数一致"校验：对现有 CSV 重跑输出 0 错误（既有单行 key 不受影响）
- [x] 1.2 `tools/i18n_audit.py` gd 扫描增加"括号拼接表达式重组整串"判定：实跑确认 help_ui 的 84 个行片段不再按片段报警，改为按整串报 18 条缺口（任务原文估 80/14 系 design 基线早于 6667c1c 新增"骰型组合"blob；判定行为与 D3 一致）
- [x] 1.3 `tools/i18n_audit.py` 增加 `config/*.json` 展示字段扫描（字段名含 name/tooltip/title/desc/description 的中文值，排除 `card_description`）：实跑应报 `hero_skill.json` 6 条 + `buff.json`"金币霸主"1 条

## 2. 翻译表补缺与机翻闭环

- [x] 2.1 备份 `config_table.xlsx` 后，在「翻译」sheet 登记全部缺口 key（帮助页 18 标签 + 14 整段 blob + 快捷键整块 + 战斗栏按钮/右键取消/历史记录/关卡/加载中/骰型等级奖励/快捷键 + hero_skill 6 + 金币霸主 ≈ 125 条，zh_CN 列同文）；验证：`tools/export_loc.py` 导出无缺翻
- [x] 2.2 按既定 prompt 模板（附术语表 sheet）产出 9 语机翻分片 `locale/mt/*.json`（可分段，`tools/merge_mt.py` 合并）；验证：`tools/check_mt.py` 占位符/BBCode/换行计数全部通过
- [x] 2.3 `tools/fill_loc.py` 回填（zh_TW 走 OpenCC s2twp 预转换）后重跑 `tools/export_loc.py`：缺翻=0、校验错=0；`py -3.14 -X utf8 tools/i18n_audit.py` 缺口=0
- [x] 2.4 Godot 重导入派生 `.translation`（`--headless --path . --import`），headless 断言 10 语言抽查新 key 命中（含一条帮助页整段 blob 与"横斩"）

## 3. TooltipManager 懒格式化（方案 B）

- [x] 3.1 `tooltip_manager.gd` 新增 `set_dynamic_tooltip(node, source, formatter)`，`_tooltip_data` 支持双形态（成品文本 / 源+格式化器），`_on_node_mouse_entered` 按 `formatter.call(source)` 取文本；旧 `set_tooltip(String)` 行为不变；验证：Godot headless `load()` 编译通过
- [x] 3.2 迁移 19 处预格式化绑定：`game_manager.gd` ×17、`current.gd` ×1（1152）、`drop_selection_ui.gd` ×1（39，闭包捕获 color/point）；`buff_debug_panel` ×2 已有通知刷新，可顺手统一非必须；验证：逐类 hover 冒烟（金币技能槽位/商店 BUFF/金币技能/替换面板/难度图标/掉落按钮）
- [x] 3.3 `tooltip_formatter.gd` 的 `_colorize_numbers` 将 5 个 `RegEx` 提为缓存（static 惰性初始化）；验证：hover 商店 BUFF tooltip 功能不变、无脚本错误
- [x] 3.4 数据实时性验证：商店 BUFF 图标 tooltip 中家族计数/共振层数为悬停实时值（对照 `dynamic-buff-tooltip` 既有行为）

## 4. label 逐点重赋值（方案 A1）

- [x] 4.1 `splash_menu.gd` 加 `NOTIFICATION_TRANSLATION_CHANGED` 分支重跑 `_gating_continue_button`；验证：主菜单切语言后 6 按钮含"继续游戏"进度行全部随语言刷新
- [x] 4.2 槽位名标签三处赋值（`current.gd:1155`、`game_manager.gd:2283/2516`）收口为单个刷新函数并挂通知分支；验证：战局中切语言后 Q/W/E 槽位名立即随语言
- [x] 4.3 关卡横幅（`current.gd:291-294/1171-1174`）收口为单函数并挂通知分支；验证：切语言后横幅立即刷新
- [x] 4.4 瞬态文本不处理的边界复核：升级卡片/加载中/掉落面板按 spec 免责；`grep` 复核无新增 `set_tooltip(…, format_*(…))` 预格式化残留

## 5. 验证矩阵与发布门槛

- [x] 5.1 扩展 `test/check_phase9.gd` 样本：帮助页标签、帮助页整段 tooltip、英雄技能名/描述、金币技能槽位名、继续按钮进度行，10 语言逐条与 CSV 期望值比对；验证：RESULT: PASS
- [x] 5.2 逐语言冒烟 ×10（`--language X --quit-after 10` headless）：退出码全 0、无脚本错误
- [x] 5.3 热切换行为抽测（真机操作脚本或手动清单）：主菜单切语言→无中文残留；战局切语言→槽位名/横幅/悬停 tooltip 全随语言；验证：对照 `specs/i18n-hot-switch` 全部场景通过
- [x] 5.4 发布门槛三绿归档：`export_loc.py` 缺翻=0 且校验错=0；`i18n_audit.py` 缺口=0；冒烟矩阵全绿
