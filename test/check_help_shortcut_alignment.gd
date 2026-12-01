extends SceneTree

## 帮助页快捷键列表对齐守护检查（i18n）。
## 基准 = main.tscn 中 help_ui/Panel/shorcut_key/Label 的实际 text（运行时读取，不硬编码）。
## 断言：① CSV key 逐字符等于基准 ② Excel"翻译"表单元格逐字符等于基准
##       ③ zh_CN value 等于基准 ④ 其余 9 语言 value 行数与基准一致且无行首 TAB
##       ⑤ 非中文语区 translate(scene_text) 命中（≠回退），zh_CN 同文回显
## 依赖：CSV/Excel/场景文本修复后，需重导入 .translation 再跑 ⑤。

const TSCN_PATH := "res://scenes/main.tscn"
const CSV_PATH := "res://locale/translations.csv"
const XLSX_PATH := "res://config/config_table.xlsx"
## GameSettings 缺席时的兜底语序（与 scripts/autoload/game_settings.gd LANGUAGES 一致）
const FALLBACK_LOCALES := ["zh_CN", "en", "ja", "ko", "zh_TW", "fr", "de", "es", "pt_BR", "it"]

var fails: PackedStringArray = []

func _initialize() -> void:
	await _run()

func _run() -> void:
	await process_frame
	await process_frame

	## —— 基准：场景 RichTextLabel 的 text ——
	var scene_text := _read_scene_text()
	if scene_text.is_empty():
		print("FATAL: 无法从 main.tscn 解析 shorcut_key/Label 的 text")
		quit(1)
		return
	var base_lines := scene_text.split("\n")
	print("基准: %d 字符 / %d 行（运行时读取自 main.tscn）" % [scene_text.length(), base_lines.size()])

	## —— ①/③/④：CSV 行比对 ——
	var csv_row := _find_csv_row(scene_text)
	_check("① CSV key 逐字符 == 场景 text", csv_row.size() >= 1)
	if csv_row.size() >= 1:
		var header := _read_csv_header()
		_check("③ zh_CN value == 场景 text", _col(header, csv_row, "zh_CN") == scene_text)
		for loc in _locales():
			if loc == "zh_CN":
				continue
			var v := _col(header, csv_row, loc)
			var lines := v.split("\n") if not v.is_empty() else PackedStringArray()
			var n_ok := lines.size() == base_lines.size()
			var t_ok := true
			for ln in lines:
				if ln.begins_with("\t"):
					t_ok = false
			_check("④ [%s] value 行数 %d/%d 且无行首 TAB" % [loc, lines.size(), base_lines.size()], n_ok and t_ok)

	## —— ②：Excel"翻译"表单元格 == 场景 text ——
	_check("② Excel 翻译表单元格逐字符 == 场景 text", _xlsx_has_string(scene_text))

	## —— ⑤：运行时查表命中（需重导入 .translation 后才成立）——
	for loc in _locales():
		TranslationServer.set_locale(loc)
		var got := TranslationServer.translate(scene_text)
		if loc == "zh_CN":
			_check("⑤ [zh_CN] translate 同文回显", got == scene_text)
		else:
			_check("⑤ [%s] translate 命中（≠回退）" % loc, got != scene_text)

	for f in fails:
		print("✗ ", f)
	print("RESULT: ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)

func _check(label: String, ok: bool) -> void:
	if ok:
		print("✓ ", label)
	else:
		fails.append(label)

func _locales() -> Array:
	var gs := root.get_node_or_null("/root/GameSettings")
	if gs != null:
		var out := []
		for lang in gs.LANGUAGES:
			out.append(str(lang["locale"]))
		return out
	return FALLBACK_LOCALES

## 从 .tscn 文本中解出 Label 节点的 text 属性（支持 \" \\ \n \t 转义）
func _read_scene_text() -> String:
	var src := FileAccess.get_file_as_string(TSCN_PATH)
	var node_marker := '[node name="Label" type="RichTextLabel" parent="help_ui/Panel/shorcut_key"'
	var node_idx := src.find(node_marker)
	if node_idx < 0:
		return ""
	var t_idx := src.find('text = "', node_idx)
	if t_idx < 0:
		return ""
	var start := t_idx + 'text = "'.length()
	var i := start
	while i < src.length():
		var c := src[i]
		if c == "\\":
			i += 2
			continue
		if c == '"':
			break
		i += 1
	var raw := src.substr(start, i - start)
	var out := ""
	var j := 0
	while j < raw.length():
		var c := raw[j]
		if c == "\\" and j + 1 < raw.length():
			var n := raw[j + 1]
			if n == "n":
				out += "\n"
				j += 2
				continue
			elif n == "t":
				out += "\t"
				j += 2
				continue
			elif n == '"':
				out += '"'
				j += 2
				continue
			elif n == "\\":
				out += "\\"
				j += 2
				continue
		out += c
		j += 1
	return out

## 逐行扫描 CSV，返回 key == scene_text 的那一行（get_csv_line 支持跨行引号字段）
func _find_csv_row(scene_text: String) -> PackedStringArray:
	var f := FileAccess.open(CSV_PATH, FileAccess.READ)
	if f == null:
		return PackedStringArray()
	while not f.eof_reached():
		var row := f.get_csv_line()
		if row.size() > 0 and row[0] == scene_text:
			return row
	return PackedStringArray()

func _read_csv_header() -> PackedStringArray:
	var f := FileAccess.open(CSV_PATH, FileAccess.READ)
	if f == null:
		return PackedStringArray()
	return f.get_csv_line()

## header 中找到 loc 的列号，再从 row 取该列；找不到返回空串
func _col(header: PackedStringArray, row: PackedStringArray, loc: String) -> String:
	for i in header.size():
		if header[i] == loc and i < row.size():
			return row[i]
	return ""

## xlsx 是 zip：在 sharedStrings / 各 sheet XML 的 <t> 文本里找与基准逐字符相等的字符串
func _xlsx_has_string(want: String) -> bool:
	var z := ZIPReader.new()
	if z.open(XLSX_PATH) != OK:
		return false
	var found := false
	for path in z.get_files():
		if not (path == "xl/sharedStrings.xml" or path.begins_with("xl/worksheets/sheet")):
			continue
		var buf: PackedByteArray = z.read_file(path, true)
		var p := XMLParser.new()
		if p.open_buffer(buf) != OK:
			continue
		var in_t := false
		var cur := ""
		while p.read() == OK:
			match p.get_node_type():
				XMLParser.NODE_ELEMENT:
					in_t = p.get_node_name() == "t" and not p.is_empty()
					cur = ""
				XMLParser.NODE_TEXT:
					if in_t:
						cur += p.get_node_data()
				XMLParser.NODE_ELEMENT_END:
					if in_t and p.get_node_name() == "t":
						## openpyxl/et_xmlfile 在 Windows 上会把文本内 \n 写成 \r\n；
						## XML 语义等价，Godot XMLParser 不归一化，比较前先归一。
						var norm := cur.replace("\r\n", "\n").replace("\r", "\n")
						if norm == want:
							found = true
						in_t = false
						cur = ""
		if found:
			break
	z.close()
	return found
