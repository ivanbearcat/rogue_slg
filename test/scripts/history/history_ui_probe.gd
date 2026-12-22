extends Node

## ============================================================
## history_ui 开合冒烟探针（headless）—— add-run-history-ui task 4.2（含 5.2 语言热切换）
## 用法: godot --headless --path . res://test/scripts/history/history_ui_probe.tscn
##
## 断言：
##   A) 初始隐藏（复制残留修复：分支节点 visible=false）；EventBus 'history_ui'
##      show/hide 开合
##   B) 空态：无完整局记录 → 空态 Label 显示、无行
##   C) 有记录：伪造 2 个 run 文件 → 两行倒序（最新在上）、文本逐项正确
##      （含缺 total_score 的「—」回退行；排序真值=run_end 的 ts）
##   D) 关闭按钮收敛统一 hide 出口；隐藏后可再次打开
##   E) 刷新：新完成一局后再次打开 → 列表重建、新局在最上（3 行）
##   F) 语言热切换：set_locale("en") → 动态行随新语言重建（胜→Win）→ 还原后回「胜」
##
## 遥测目录整目录搬移隔离（同 telemetry_history_probe），结束时原样搬回。
## ============================================================

const TELEMETRY_DIR := "user://telemetry"

var _passed := 0
var _failed := 0
var _fail_names: Array = []
## 备份目录带 ticks 后缀：探针中途崩溃也不会在下一次运行时误删真实遥测数据
var _bak_dir := "user://telemetry_history_probe_bak_%d" % Time.get_ticks_msec()
var _splash: Node
var _prev_locale := ""


func _check(test_name: String, cond: bool) -> void:
	if cond:
		_passed += 1
		print("  [PASS] ", test_name)
	else:
		_failed += 1
		_fail_names.append(test_name)
		print("  [FAIL] ", test_name)


func _ready() -> void:
	if get_tree().current_scene == self:
		get_tree().current_scene = null
	await _run_all()
	if _splash != null:
		_splash.free()  ## 同步释放避免退出泄漏告警干扰退出码
	_restore_telemetry_dir()
	_check("收尾 真实遥测目录已还原（探针目录已删）",
		not DirAccess.dir_exists_absolute(_bak_dir)
		and DirAccess.dir_exists_absolute(TELEMETRY_DIR))
	print("\n=== HistoryUI 冒烟：通过 %d / 失败 %d ===" % [_passed, _failed])
	for fail_name in _fail_names:
		print("  [FAIL-项] ", fail_name)
	await get_tree().process_frame
	get_tree().quit(1 if _failed > 0 else 0)


## ============================================================
## 遥测目录搬移（探针隔离，与 telemetry_history_probe 同款）
## ============================================================

func _delete_dir_recursive(path: String) -> void:
	var dir := DirAccess.open(path)
	if dir == null:
		return
	for file_name in dir.get_files():
		dir.remove(file_name)
	for sub in dir.get_directories():
		_delete_dir_recursive(path + "/" + sub)
	DirAccess.remove_absolute(path)


func _stash_telemetry_dir() -> void:
	if DirAccess.dir_exists_absolute(_bak_dir):
		_delete_dir_recursive(_bak_dir)
	if DirAccess.dir_exists_absolute(TELEMETRY_DIR):
		var err := DirAccess.rename_absolute(TELEMETRY_DIR, _bak_dir)
		if err != OK:
			DirAccess.make_dir_recursive_absolute(_bak_dir)
			var dir := DirAccess.open(TELEMETRY_DIR)
			if dir != null:
				for file_name in dir.get_files():
					DirAccess.rename_absolute(TELEMETRY_DIR + "/" + file_name, _bak_dir + "/" + file_name)
			_delete_dir_recursive(TELEMETRY_DIR)
	DirAccess.make_dir_recursive_absolute(TELEMETRY_DIR)


func _restore_telemetry_dir() -> void:
	_delete_dir_recursive(TELEMETRY_DIR)
	if DirAccess.dir_exists_absolute(_bak_dir):
		DirAccess.rename_absolute(_bak_dir, TELEMETRY_DIR)


func _make_fake_run(file_name: String, ts: float, result: String, stats: Dictionary) -> void:
	## stats 可选键：score/coins/max_once/buffs——缺 = 旧版本日志缺字段
	var lines: Array[String] = [JSON.stringify({
		"schema_ver": 1, "event": "run_start", "ts": ts - 100.0, "device_id": "probe",
		"run_id": "probe", "stage": 1, "round": 1, "coins": 0, "hp": 3, "score": 0,
	})]
	var end_line := {
		"schema_ver": 1, "event": "run_end", "ts": ts, "device_id": "probe",
		"run_id": "probe", "stage": 1, "round": 1, "coins": 0, "hp": 3, "score": 0,
		"result": result,
	}
	if stats.has("score"):
		end_line["total_score"] = stats["score"]
	if stats.has("coins"):
		end_line["total_coins"] = stats["coins"]
	if stats.has("max_once"):
		end_line["max_once_score"] = stats["max_once"]
	if stats.has("buffs"):
		end_line["buffs"] = stats["buffs"]
	lines.append(JSON.stringify(end_line))
	var file := FileAccess.open(TELEMETRY_DIR + "/" + file_name, FileAccess.WRITE)
	if file != null:
		file.store_string("\n".join(lines) + "\n")
		file = null


## ============================================================
## 主流程
## ============================================================

func _run_all() -> void:
	print("=== HistoryUI 冒烟开始 ===")
	_stash_telemetry_dir()
	_splash = load("res://scenes/splash.tscn").instantiate()
	add_child(_splash)
	await get_tree().process_frame
	await get_tree().process_frame
	var history_ui: CanvasLayer = _splash.get_node("history_ui")
	var row_container: VBoxContainer = history_ui.row_container
	var empty_label: Label = history_ui.empty_label

	## ---------------- A. 初始隐藏与 EventBus 开合 ----------------
	_check("A 初始隐藏（复制残留修复：分支节点 visible=false）", not history_ui.visible)
	EventBus.event_emit('history_ui', ['show'])
	await get_tree().process_frame
	_check("A show 后可见", history_ui.visible)
	EventBus.event_emit('history_ui', ['hide'])
	await get_tree().process_frame
	_check("A hide 后隐藏", not history_ui.visible)

	## ---------------- B. 空态 ----------------
	EventBus.event_emit('history_ui', ['show'])
	await get_tree().process_frame
	_check("B 空态：无完整局记录 → 空态 Label 显示",
		history_ui.visible and empty_label.visible)
	_check("B 空态：无行", row_container.get_child_count() == 0)
	EventBus.event_emit('history_ui', ['hide'])
	await get_tree().process_frame

	## ---------------- C. 有记录倒序 + 文本（含「—」回退）+ BUFF 图标 ----------------
	## 取 buff.json 中首个可渲染条目（有 buff_id 与 buff_icon）作伪造 buff
	var buff_cfg: Array = Tools.load_json_file("res://config/buff.json")
	var buff_row_cfg: Dictionary = {}
	for cfg_row: Dictionary in buff_cfg:
		if not str(cfg_row.get("buff_id", "")).is_empty() \
				and not str(cfg_row.get("buff_icon", "")).is_empty():
			buff_row_cfg = cfg_row
			break
	_check("C 前置：buff.json 存在可渲染条目", not buff_row_cfg.is_empty())
	var buff_entry := {"id": str(buff_row_cfg.get("buff_id", "")),
		"source": "shop", "acquired_stage": 1}
	## 名字序与 ts 序刻意相反：b 文件名更新但 ts 更老（验证排序真值 = ts）
	_make_fake_run("run_20260101_000001_a.jsonl", 2000.0, "win",
		{"score": 300, "coins": 55, "max_once": 120, "buffs": [buff_entry]})
	_make_fake_run("run_20260101_000002_b.jsonl", 1000.0, "fail", {})
	EventBus.event_emit('history_ui', ['show'])
	await get_tree().process_frame
	_check("C 两行、空态隐藏", history_ui.visible and not empty_label.visible
		and row_container.get_child_count() == 2)
	var row0: Node = row_container.get_child(0)
	var row1: Node = row_container.get_child(1)
	_check("C 最新局文本：总分 300/金币 55/单次最高 120/胜/本地时间",
		row0.get_node("row_layout/score_label").text == "300"
		and row0.get_node("row_layout/coins_label").text == "55"
		and row0.get_node("row_layout/max_once_label").text == "120"
		and row0.get_node("row_layout/result_label").text == tr("胜")
		and row0.get_node("row_layout/time_label").text == Telemetry.format_run_end_time(2000.0))
	_check("C 最新局 BUFF 图标 1 枚（buff.json 查表 + tooltip 挂载）",
		row0.get_node("row_layout/buff_scroll/buff_icons").get_child_count() == 1)
	var icon: PanelContainer = row0.get_node("row_layout/buff_scroll/buff_icons").get_child(0)
	_check("C BUFF 图标贴图与 meta 挂载（结算同款数据链）",
		icon.texture != null and icon.has_meta("buff_meta"))
	_check("C 胜/败标记着色（胜绿/败红，实例级 self_modulate）",
		row0.get_node("row_layout/result_label").self_modulate == history_ui.RESULT_WIN_COLOR
		and row1.get_node("row_layout/result_label").self_modulate == history_ui.RESULT_FAIL_COLOR)
	_check("C 旧局缺字段 → 「—」×3 回退、无图标、败标照常",
		row1.get_node("row_layout/score_label").text == "—"
		and row1.get_node("row_layout/coins_label").text == "—"
		and row1.get_node("row_layout/max_once_label").text == "—"
		and row1.get_node("row_layout/buff_scroll/buff_icons").get_child_count() == 0
		and row1.get_node("row_layout/result_label").text == tr("败")
		and row1.get_node("row_layout/time_label").text == Telemetry.format_run_end_time(1000.0))
	_check("C 倒序真值=ts（文件名更新但 ts 更老的 b 在第 2 行）",
		row1.get_node("row_layout/score_label").text == "—")

	## ---------------- D. 关闭按钮收敛 + 可再次打开 ----------------
	history_ui.end_button.pressed.emit()
	await get_tree().process_frame
	_check("D 关闭按钮 → 统一 EventBus hide 出口", not history_ui.visible)
	EventBus.event_emit('history_ui', ['show'])
	await get_tree().process_frame
	_check("D 隐藏后可再次打开", history_ui.visible)

	## ---------------- E. 刷新：新完成一局后重建列表 ----------------
	_make_fake_run("run_20260101_000003_c.jsonl", 3000.0, "win",
		{"score": 999, "coins": 7, "max_once": 88, "buffs": [buff_entry]})
	EventBus.event_emit('history_ui', ['hide'])
	await get_tree().process_frame
	EventBus.event_emit('history_ui', ['show'])
	await get_tree().process_frame
	_check("E 再次打开列表重建（3 行）", row_container.get_child_count() == 3)
	var new_row0: Node = row_container.get_child(0)
	_check("E 新完成的一局在最上（999/7）",
		new_row0.get_node("row_layout/score_label").text == "999"
		and new_row0.get_node("row_layout/coins_label").text == "7"
		and new_row0.get_node("row_layout/time_label").text == Telemetry.format_run_end_time(3000.0))

	## ---------------- F. 语言热切换重建动态行（5.2）----------------
	_prev_locale = TranslationServer.get_locale()
	TranslationServer.set_locale("en")
	await get_tree().process_frame
	_check("F 热切换 en：动态行随新语言重建（胜→Win）",
		row_container.get_child_count() == 3
		and row_container.get_child(0).get_node("row_layout/result_label").text == tr("胜")
		and row_container.get_child(0).get_node("row_layout/result_label").text == "Win")
	_check("F 热切换 en：静态文案查表生效（历史记录→History）",
		TranslationServer.translate("历史记录") == tr("历史记录")
		and tr("历史记录") == "History"
		and history_ui.get_node("%end_title_label").auto_translate_mode
			!= Control.AUTO_TRANSLATE_MODE_DISABLED)
	TranslationServer.set_locale(_prev_locale)
	await get_tree().process_frame
	_check("F 还原语言后文案回原语言（胜）",
		row_container.get_child(0).get_node("row_layout/result_label").text == tr("胜")
		and row_container.get_child(0).get_node("row_layout/result_label").text == "胜")

	## ---------------- G. 主菜单「历史」按钮接线（5.1）----------------
	EventBus.event_emit('history_ui', ['hide'])
	await get_tree().process_frame
	var history_button: TextureButton = _splash.get_node("ButtonColumn/history_button")
	history_button.pressed.emit()
	await get_tree().process_frame
	_check("G 主菜单点「历史」→ 面板弹出（按钮→EventBus 接线）", history_ui.visible)
	_check("G 弹出后列表重建（仍 3 行）", row_container.get_child_count() == 3)
