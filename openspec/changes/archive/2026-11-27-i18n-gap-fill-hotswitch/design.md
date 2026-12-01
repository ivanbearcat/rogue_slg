# i18n 补缺 + 语言热切换 · 设计

## Context

管线现状（权威文档 `i18n.md`）：`config_table.xlsx`「翻译」sheet（keys=中文源文本）→ `tools/export_loc.py` 导出 `locale/translations.csv`（含 zh_CN 同文列）→ Godot 派生 10 个 `.translation` 资源；运行时 `tr()`/`T()` 查表，缺 key 回退中文。机翻闭环：`locale/mt/<loc>.json`（可分段）→ `merge_mt.py` → `check_mt.py` → `fill_loc.py` → `export_loc.py`。发布门槛：缺翻=0、校验错=0、audit 缺口=0。

Godot 的两条文本翻译刷新路径是本设计的核心约束：

```
场景静态文本(.tscn text=) ──→ auto_translate 存原文，切语言自动重翻 ✓
代码赋值文本(.text = tr(..)) → 翻译结果被存为"原文"，切语言无人重赋值 ✗
预格式化 tooltip(set_tooltip(n, format_*(row))) → 成品串进 _tooltip_data ✗
```

已有可复用先例：`TooltipManager.set_skill_tooltip`（存 skill_row，悬停时 format）、`rich_tooltip` 动态路径（存 buff_meta，悬停时 format_buff）、`buff_debug_panel`/`help_ui` 的 `NOTIFICATION_TRANSLATION_CHANGED` 重绑定。

缺口清单（实测）：`i18n_audit.py` 报 116 条（help_ui 80 片段、main.tscn 24、soldier_skills 3、splash 1、零散 8）；audit 盲区另有 `hero_skill.json` 6 条 + `buff.json` 1 条（audit 不扫 config/*.json；`gen_initial_sheet.py` 的字段清单漏了 `skill_name/skill_tooltip`，且 `hero_skill.json` 不在 `excel_to_json.py` 导出链中）。

## Goals / Non-Goals

**Goals:**
- 缺口清零：~125 条 key 入表并完成 9 语机翻闭环，export 缺翻=0、校验错=0、audit 缺口=0
- 语言热切换无残留：数据型 tooltip 显示时解析翻译（含实时数据）；代码设置的标签逐点重赋值
- audit 覆盖面补齐：JSON 展示字段 + 括号拼接整串识别，防同类漏报再发

**Non-Goals:**
- 不重构 `help_ui.gd` 文案结构（保持括号拼接形态，见决策 D3）
- 不做行级 key、不引入 gettext（`i18n.md` 方案 B 已否决）
- 不迁移瞬态文本（飘字、事件气泡、升级卡片），不迁移 `buff_debug_panel`（已有刷新机制）
- `hero_skill.json` 不在本次改造为 xlsx 导出 sheet（保持手工 JSON，由 audit JSON 扫描兜底；sheet 化可后置）
- 不动字体切换与场景静态文本机制

## Decisions

### D1 · TooltipManager 懒格式化（方案 B）

新增动态绑定 API，`_tooltip_data` 的值从"成品文本"扩展为两种形态：

```gdscript
## 存源数据+格式化器，悬停时才算翻译与格式化（语言/数据都实时）
func set_dynamic_tooltip(node: Control, source: Variant, formatter: Callable) -> void
# _tooltip_data[node] = {"source": source, "formatter": formatter}
# _on_node_mouse_entered 时: text = formatter.call(source)
```

- **旧 `set_tooltip(String)` 签名原样保留**（纯静态场景继续用，如 help_ui），零 API 破坏
- 迁移清单（19 处预格式化绑定）：`game_manager.gd` ×17（商店 BUFF 图标×4、商店/替换面板金币技能×8、装备槽位×6 不含已列重复、难度图标×2）、`current.gd` ×1（读档装备槽位 1152）、`drop_selection_ui.gd` ×1（39，Callable 闭包捕获 color/point）
- 难度图标等 `tr()` 字符串拼接点用闭包作为 formatter：`func(info): return "[color=...]" + tr(info.stage_type) + "[/color]"`
- 顺带收益：`format_buff` 的家族计数/共振层数从"绑定时快照"变为"悬停实时"（与 `rich_tooltip` 动态路径语义一致）
- 备选方案（逐点通知重绑）被否决：18 处散布 4 文件、部分 row 是局部变量需重新取数、且对未来新绑定无结构性免疫

### D2 · label 逐点重赋值（方案 A1）

按 `buff_debug_panel` 先例补通知分支，复用既有装配函数：

```gdscript
func _notification(what: int) -> void:
    if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
        _refresh_texts()   # 重跑该界面既有的文本装配函数
```

清单：`splash_menu.gd`（`_gating_continue_button`：继续游戏+关卡/回合行）、槽位名标签（`current.gd:1155` 与 `game_manager.gd:2283/2516`，实现时把三处赋值收口为单个刷新函数再挂通知）、关卡横幅（`current.gd:291-294/1171-1174`，顺手收口两处重复）。升级卡片/加载中为瞬态不处理。

### D3 · 帮助页 key 形态 = 1b（源码不动 + audit 拼接重组）

- 表格侧：14 条完整 BBCode blob 作为 key 登记入表（CSV 引号多行字段），运行时 `tr()` 的 key = 拼接整串，与表格 key 严格一致
- 工具侧：`i18n_audit.py` 的 gd 扫描识别括号拼接的多行字符串表达式，片段 unescape 后重组整串再与 keys **精确比对**（不是子串包含），零漏报零误报
- 备选被否决：子串判定有理论漏报且报警粒度差；单行字面量重构牺牲源码可读性；三引号有 GDScript 缩进坑（不去缩进，行首混入 key）
- 配套小改：`export_loc.py` 校验增加"key 与译文的换行数一致"，堵多行 blob 机翻吞行

### D4 · 缺口 key 入表路径

沿既有机翻闭环，不新造轮子：`tools/dump_keys.py` 导出缺口清单 → xlsx「翻译」sheet 加行（zh_CN 列同文）→ 9 语分片机翻（`locale/mt/*.json`，prompt 沿用 i18n.md 模板并附术语表）→ `merge_mt/check_mt/fill_loc` → `export_loc.py` 重导出 → `i18n_audit.py` 缺口=0。写表前自动备份（`fill_loc.py` 内置）。

### D5 · audit 扩展扫 JSON 展示字段

- 扫描 `config/*.json` 中含中文的展示字段值（字段名含 name/tooltip/title/desc/description 的字符串），**排除 `card_description`**（运行时被 `_generate_card_description()` 覆盖，与阶段 4 口径一致）
- 展示字段清单收敛为常量（与 `gen_initial_sheet.py` 的 `JSON_DISPLAY_FIELDS` 对齐并补 `skill_name`/`skill_tooltip`），两处工具共用同一口径

## Risks / Trade-offs

- [TooltipManager 为 autoload 核心，动 `_tooltip_data` 回归面大] → 旧签名保留、新 API 独立方法；迁移后按类逐个 hover 冒烟（槽位/商店/难度/掉落/技能/帮助页）
- [Callable 悬挂失效（节点释放后闭包内对象无效）] → `_on_node_mouse_entered` 已有 `is_instance_valid` 守卫；formatter 只捕获值，source 传数据不传节点
- [悬停时格式化的性能] → `_colorize_numbers` 的 5 个 `RegEx.create_from_string` 提为缓存；`rich_tooltip` 动态路径已每帧如此且无感知，风险低
- [多行 blob 机翻吞行/改标点 → key 对不上静默回退中文] → D3 配套的换行数校验 + `check_mt.py` 标签数校验 + 抽查
- [通知重赋值仍有遗漏可能] → `check_phase9.gd` 样本矩阵增加"切换语言后断言关键 label 文本"用例（继续按钮、槽位名、关卡横幅）
- [xlsx 手工加行误改现有行] → 写前自动备份 + `sync_json_to_excel.py --dry` 值级核验

## Migration Plan

无部署迁移。实施顺序（依赖序）：表格登记 → 机翻闭环 → 导出 CSV → 代码（TooltipManager API → 19 处迁移 → label 通知分支）→ audit 扩展 → 验证矩阵。回滚：CSV 与代码均 `git revert` 即可；xlsx 依赖备份文件。

## Open Questions

- `buff_debug_panel` 的 2 处预格式化绑定是否顺手统一为动态 API（现状已有通知刷新、行为达标）——实现期可顺手，非阻塞
- 关卡横幅刷新函数收口到 `current.gd` 的具体位置——实现期定，不影响契约
