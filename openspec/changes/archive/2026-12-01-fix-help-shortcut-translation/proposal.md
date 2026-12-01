# 修复帮助页快捷键列表翻译不生效

## Why

帮助界面"快捷键"面板的多行 BBCode 富文本(`scenes/main.tscn` 的 `help_ui/Panel/shorcut_key/Label`)在所有非中文语言下始终显示中文:Godot 自动翻译按**整串逐字符精确匹配**查 key,而场景文本与 `locale/translations.csv` 的 key 之间存在行首 TAB 差异,查表静默未命中后回退显示源中文。这违反 `i18n-hot-switch` spec 中"帮助页快捷键说明 SHALL 在每个已配置语言下显示对应译文"的既有契约。场景侧(每行去掉行首 TAB)已由用户在 `scenes/main.tscn` 完成,但翻译数据侧(CSV / Excel 源 / mt 管线 JSON)仍是旧的"首行无 TAB、其余 10 行行首有 TAB"结构(563 字符 vs 场景 553 字符),不匹配依旧存在。

## What Changes

- 将 `locale/translations.csv` 中该条目(整段多行 BBCode key + 全部 10 个语言列 value)各行的行首 TAB 去除,使其与场景文本逐字符一致(563 → 553 字符)。
- 同步把 `config/config_table.xlsx` "翻译"表对应单元格(源头)的行内行首 TAB 去除,防止下次 `tools/dump_keys.py` 重建管线时把 TAB 写回。
- 同步把 `locale/mt/*.json`(8 个)与 `locale/mt/gap/*.json`(8 个)中该条目的 key 与 value 行首 TAB 去除,保持翻译管线中间产物自洽。
- 在 Godot 中重新导入翻译,使 `locale/translations.*.translation` 十个编译产物从新 CSV 再生。
- 新增一个逐字符对齐守护检查(场景文本 == CSV key == zh_CN value),把"改一个空格就静默失效"这类回归变成显式失败。
- 范围外:`shorcut_key` 节点拼写 typo(缺 t)不改名;用户工作区中对 `help_ui` 的 `visible = false` 删除是用户自己的改动,不在本提案内。

## Capabilities

### New Capabilities

(无)

### Modified Capabilities

(无——本变更是纯数据修复,让实现回到 `i18n-hot-switch` 已声明的既有行为,不产生 spec 级行为变化;故 `.openspec.yaml` 设 `skip_specs: true`。)

## Impact

- `locale/translations.csv`:1 行 × 11 列(key + zh_CN/en/ja/ko/zh_TW/fr/de/es/pt_BR/it)。
- `config/config_table.xlsx`:"翻译"表 1 个单元格(编辑 xlsx 有丢失格式/图元的风险,见 design 的缓解措施)。
- `locale/mt/*.json`、`locale/mt/gap/*.json`:16 个文件各 1 条 key/value。
- `locale/translations.*.translation`:10 个编译产物随 CSV 重新导入再生。
- 运行时行为:非中文语言下帮助页快捷键列表显示对应译文,且各语言渲染排版与中文一致(每行顶格,图标后双 TAB 对齐保留);zh_CN 显示不变。
- 无代码逻辑改动;无存档/结算影响。
