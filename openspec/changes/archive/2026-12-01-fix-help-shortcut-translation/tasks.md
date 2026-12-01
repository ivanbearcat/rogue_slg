# 任务:修复帮助页快捷键列表翻译不生效

## 1. 数据侧归一(去行首 TAB)

- [x] 1.1 备份 `config/config_table.xlsx` 到仓库外临时目录(如 `%TEMP%/opencode/config_table.backup.xlsx`),校验副本可正常打开(读回 sheet 名列表)
- [x] 1.2 用文本级替换修复 `locale/translations.csv`:定位以 `[img=30]res://images/ui_icon/esc.tres` 开头、共 11 行的该条目,把该条目内 10 处 `\n\t` 替换为 `\n`(key 与 10 个语言列都在同一 CSV 行的字段内);验证:python csv 解析后该 key == `scenes/main.tscn` 中 `shorcut_key/Label` 的 text(553 字符,逐字符相等),且全文件其他行字节不变(`git diff` 仅 1 行)
- [x] 1.3 用 openpyxl 定向修改 `config/config_table.xlsx` "翻译"表中该条目单元格:单元格内每行行首 TAB 去除;改后重开工作簿校验:目标单元格 == 场景 text(553 字符)、sheet 数与抽查单元格不变;若校验失败,回退人工在 Excel 中编辑该单元格并重跑校验
- [x] 1.4 修复 `locale/mt/*.json`(en/ja/ko/de/es/fr/it/pt_BR 共 8 个)与 `locale/mt/gap/*.json`(同 8 个):对含 `esc.tres` 锚定条目的 key 与 value 做 `\\n\\t` → `\\n` 文本级替换;验证:16 个文件 json.load 后该 key == 场景 text,全部语言 value 行数 == 11 且后续行无行首 TAB

## 2. 重导入与守护检查

- [x] 2.1 新增 `test/check_help_shortcut_alignment.gd`(SceneTree 模式,参照 `test/check_gap_keys.gd`):运行时读取 `main.tscn` 中 `shorcut_key/Label` 的 text 作为唯一基准,断言 ① CSV key 逐字符等于基准 ② Excel 单元格逐字符等于基准 ③ zh_CN value 等于基准 ④ 其余 9 语言 value 与基准行数一致且无行首 TAB;验证:脚本可独立运行并输出 PASS/FAIL 清单
- [x] 2.2 执行翻译重导入(`godot --headless --import` 或打开 Godot 编辑器触发),确认 10 个 `locale/translations.*.translation` 的时间戳更新且无导入报错
- [x] 2.3 运行既有自检 + 新守护检查:`godot --headless -s test/check_phase8.gd`、`test/check_phase9.gd`、`test/check_gap_keys.gd`、`test/check_help_shortcut_alignment.gd` 全部通过
- [x] 2.4 人工验证:游戏内切英语/日语打开帮助页,快捷键列表显示译文且排版与中文一致(每行顶格、图标后双 TAB 对齐);切回中文显示不变;验证后若 `help_ui` 的 `visible = false` 属临时测试改动,提醒用户自行还原(不在本变更提交内)

## 3. 收尾

- [x] 3.1 `git diff` 审查提交范围:本变更仅含 `locale/translations.csv`、`config/config_table.xlsx`、16 个 mt/gap JSON、新增检查脚本与 `scenes/main.tscn`(用户已完成的角色文本编辑);确认无误后按项目惯例提交
