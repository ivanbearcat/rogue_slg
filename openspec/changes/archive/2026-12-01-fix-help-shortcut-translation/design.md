# 设计:修复帮助页快捷键列表翻译不生效

## Context

Godot 自动翻译对控件文本做**整串逐字符精确匹配**查 key。`help_ui/Panel/shorcut_key/Label` 的多行 BBCode 文本此前与翻译目录 key 存在行首 TAB 分叉(场景 564 字符 vs CSV 563 字符,唯一差异是首行一个 TAB)。用户已把场景侧改成"每行顶格"(553 字符,行内 `[/img]\t\t` 双 TAB 对齐保留,并调 `offset_left` 补偿整体边距);翻译数据侧(CSV、Excel 源、mt 管线 JSON)仍是"首行无 TAB、其余 10 行行首各 1 个 TAB"的 563 字符版。翻译链路:`config/config_table.xlsx`(翻译表)→ `tools/dump_keys.py` → `locale/keys_unique.txt` → `locale/mt/parse_keys.py` + gap 流程(`build_gap_mt.py`/`add_gap_keys.py`/`merge_*_mt.py`)→ `locale/translations.csv` → Godot 导入出 `locale/translations.*.translation`。运行时只读 `.translation`。

契约依据:`i18n-hot-switch` spec"帮助页与自带技能文案按语言显示"已要求快捷键说明在所有已配置语言显示译文——本变更是让数据回到该契约,故 `skip_specs: true`。

## Goals / Non-Goals

**Goals:**
- 场景文本与翻译目录 key 逐字符一致,非中文语区快捷键列表显示译文。
- 全部 4 个数据层(Excel 源 / mt JSON / gap JSON / CSV→.translation)同步归一,管线再生成不回退。
- 新增守护检查,把"key 静默分叉"从运行时不可见失败变成显式断言失败。

**Non-Goals:**
- 不改翻译内容本身(10 语言译文文本不动,只去行首 TAB)。
- 不改 `shorcut_key` 节点拼写;不动 `help_ui` 的可见性(用户工作区已有自己的改动)。
- 不重构翻译管线(dump/merge 脚本逻辑保持原样)。

## Decisions

1. **对齐方向:数据侧向场景侧看齐(去掉行首 TAB),不反向。**
   场景侧已定稿(用户编辑 + 边距补偿),代表最终视觉意图"每行顶格";数据侧是派生产物。若反向(恢复场景 TAB)需同时改回 `offset_left`,且与用户明确表达的去 TAB 意图相悖。

2. **CSV 采用文本级精准替换,不用 csv 模块全量重写。**
   目标条目是 CSV 中唯一的跨行带引号字段(以 `esc.tres` 定位),只把该条目内的 `\n\t` 替换为 `\n`。csv 模块重写会改变全文件引号/换行风格,产生大量无关 diff;文本级替换 diff 限于 1 行。**注意**:`[img=30]...esc.tres` 图标引用可能出现在其他 tooltip 条目里,替换必须锚定"整段 key 的首 60 字符 + 行结构"定位,逐条替换后用解析校验(该 key 与场景文本逐字符相等)兜底。

3. **Excel 用 openpyxl 定向改单元格 + 改前备份 + 改后校验。**
   openpyxl 全量重写有丢失图表/图元的风险;`config_table.xlsx` 是数据表,风险低但仍需兜底:改前复制一份副本,改后重新打开校验(读回目标单元格值、sheet 数与抽查单元格不变)。备选方案是人工在 Excel 里删 1 个单元格内的行首 TAB(若 openpyxl 校验失败则退到此路径)。

4. **mt / gap JSON 用文本级替换转义序列,不用 json 重排。**
   JSON 内 TAB 以 `\t` 转义存在,对该条目字符串替换 `\\n\\t[img` → `\\n[img`(仅 esc.tres 锚定的条目)。json 重排会产生全文件格式 diff,不利审查。替换后 json.load 校验:16 个文件的该 key 与场景文本逐字符相等、10 语言 value 行数一致且无行首 TAB。

5. **重导入 + 既有自检链验证。**
   CSV 改后需再生 10 个 `.translation`(Godot 编辑器导入或 `godot --headless --import`)。已有 `test/check_phase8.gd`(读 CSV)、`test/check_phase9.gd`(.translation 派生自 CSV)必须继续通过;新增守护检查按 `test/check_gap_keys.gd` 的 SceneTree 模式编写:以场景 RichTextLabel 的实际 text 为基准,断言 `TranslationServer.translate(scene_text)` 在非中文语区**不等于源文本**(命中≠回退),zh_CN 等于原文。

6. **守护检查基准取"场景文本",不取硬编码常量。**
   现有 check 脚本把期望值硬编码在常量里(如 `BLOB_KEY`);本次检查改为运行时从 `main.tscn` 读 RichTextLabel 文本作为基准,与 CSV key、Excel 单元格、10 语言 value 比对——这样将来改场景文案时,检查失败会直接指向"数据层未同步",而不是产生第二份需要人肉同步的常量。

## Risks / Trade-offs

- [openpyxl 重写 xlsx 可能丢失非数据内容(图表/图元/部分格式)] → 改前复制副本存到仓库外临时目录;改后校验 sheet 结构与抽查单元格;失败则回退人工编辑 Excel。
- [文本级替换可能误伤其他含 `esc.tres` 图标的条目] → 锚定整段 key 的特征前缀定位,替换仅限该条目字符串内部;替换后以"解析回读 == 场景文本"逐层校验兜底。
- [CSV 改后忘记重导入,.translation 仍是旧 key,翻译看似未修] → 任务显式列出重导入步骤,并以 check_phase9 + 新守护检查的双重断言拦截。
- [用户工作区已含 `help_ui` visible 等无关改动,提交时易混入] → 提交前 `git diff` 审查,本变更提交限定在翻译数据文件与新增检查脚本;场景文件保持用户已有编辑,不在本变更内再动。
- [dump_keys.py 的 `.strip()` 只去首尾空白,后续行 TAB 未来仍可能从其他途径再次进入场景文本] → 守护检查逐字符比对会在 CI/自检阶段显式失败,而非运行时静默。

## Migration Plan

1. 备份 `config/config_table.xlsx`。
2. 文本级修复 CSV 该条目(key + 10 语言 value)。
3. 修复 Excel 单元格;失败则人工编辑。
4. 修复 16 个 mt/gap JSON 条目。
5. 新增守护检查脚本(场景 text == CSV key == Excel 单元格 == zh_CN;10 语言 value 结构一致;非中文语区 translate 命中)。
6. `godot --headless --import` 重导入,跑 check_phase8 / check_phase9 / check_gap_keys / 新守护检查。
7. 回滚策略:全部是文本/数据文件改动,`git checkout` 单文件即可回滚;Excel 依赖备份副本。

## Open Questions

(无)
