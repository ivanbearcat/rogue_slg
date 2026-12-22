extends Node

## ============================================================
## 集成链探针（headless）—— add-run-history-ui task 5.3（自动化部分）
## 用法: godot --headless --path . res://test/scripts/history/history_chain_probe.tscn
##
## 全链复现：进战局（真 main 场景）→ 注入得分/金币/buff → 通关 → 结算画面出现
## → 退回主菜单 → 点「历史」→ 行数据与结算 _stats 一致（总分/总金币/单次最高/
## 胜负/BUFF 图标数）→ 再伪造旧格式 run 文件（缺全部新字段）重开 → 「—」回退行
## 在最上、新局在其下。
##
## 隔离：user://telemetry 整目录搬移（同 telemetry_history_probe）；
## 存档三文件改名暂存、收尾原样搬回（不删真实存档）。
## 完整真人对局 smoke 仍由用户手动执行（任务 5.3 手动部分）。
## ============================================================

const TELEMETRY_DIR := "user://telemetry"

var _passed := 0
var _failed := 0
var _fail_names: Array = []
## 备份目录带 ticks 后缀：探针中途崩溃也不会在下一次运行时误删真实数据
var _bak_dir := "user://telemetry_history_probe_bak_%d" % Time.get_ticks_msec()
var _saved_stash: Array = []   ## [原路径, 暂存路径]


func _check(test_name: String, cond: bool) -> void:
	if cond:
		_passed += 1
		print("  [PASS] ", test_name)
	else:
		_failed += 1
		_fail_names.append(test_name)
		print("  [FAIL] ", test_name)


func _wait_until(predicate: Callable, timeout_s := 30.0, poll_s := 0.06) -> bool:
	var deadline := Time.get_ticks_msec() + int(timeout_s * 1000)
	while Time.get_ticks_msec() < deadline:
		if predicate.call():
			return true
		await get_tree().create_timer(poll_s).timeout
	return false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if get_tree().current_scene == self:
		get_tree().current_scene = null
	await _run_all()
	print("\n=== HistoryChain 探针：通过 %d / 失败 %d ===" % [_passed, _failed])
	for fail_name in _fail_names:
		print("  [FAIL-项] ", fail_name)
	await get_tree().process_frame
	get_tree().quit(1 if _failed > 0 else 0)


## ============================================================
## 隔离工具（telemetry 整目录 + 存档三文件改名暂存）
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


func _stash_saves() -> void:
	_saved_stash = []
	for path: String in [SaveManager.SAVE_PATH, SaveManager.STAGING_PATH, SaveManager.CORRUPT_PATH]:
		if FileAccess.file_exists(path):
			var stash := path + ".chain_probe_bak"
			DirAccess.rename_absolute(path, stash)
			_saved_stash.append([path, stash])


func _restore_saves() -> void:
	for pair in _saved_stash:
		var path: String = pair[0]
		var stash: String = pair[1]
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
		DirAccess.rename_absolute(stash, path)
	_saved_stash = []


## ============================================================
## 战局启动（totals_probe 同款判定）
## ============================================================

func _boot_main() -> Node:
	SceneManager.change_scene(&"main")
	var got := await _wait_until(func() -> bool:
		var sc: Node = SceneManager.current_scene
		if sc == null or not (sc is Node2D) or not sc.is_inside_tree() \
			or not sc.is_node_ready() or SceneManager._pending_scene != null:
			return false
		return not sc.turn_button.disabled, 60.0)
	if not got:
		_check("战局启动", false)
		return null
	return SceneManager.current_scene


## ============================================================
## 主流程
## ============================================================

func _run_all() -> void:
	print("=== HistoryChain 探针开始 ===")
	_stash_telemetry_dir()
	_stash_saves()
	## 取 buff.json 首个可渲染条目作真实 buff
	var buff_cfg: Array = Tools.load_json_file("res://config/buff.json")
	var buff_row_cfg: Dictionary = {}
	for cfg_row: Dictionary in buff_cfg:
		if not str(cfg_row.get("buff_id", "")).is_empty() \
				and not str(cfg_row.get("buff_icon", "")).is_empty():
			buff_row_cfg = cfg_row
			break
	_check("前置：buff.json 存在可渲染条目", not buff_row_cfg.is_empty())

	## ---------------- 进战局并注入本局数据 ----------------
	var gm: Node = await _boot_main()
	if gm == null:
		return
	## 直启 main 不经选人，手动补 run_start（telemetry 建文件）
	EventBus.event_emit("run_start", ["soldier"])
	Current.total_score += 234
	Current.total_coins += 45
	Current.total_coins -= 5   ## 花销不扣毛收入（结算同口径验证点）
	EventBus.event_emit("buff_acquired", [str(buff_row_cfg["buff_id"]), "shop"])
	## 置第 12 关再点通关按钮：>=12 走胜利分支弹结算（<12 会进商店流程并等待
	## 商店关闭，无人操作即挂起——totals_probe 同款用法）
	Current._count_stage = 12

	## ---------------- 通关 → 结算 ----------------
	await gm._on_stage_clear_button_pressed()
	var settle: Node = gm.get_node_or_null("end_settlement_ui")
	if settle == null:
		_check("结算节点存在", false)
		return
	var shown := await _wait_until(func() -> bool: return settle.visible, 12.0)
	_check("通关后结算画面出现", shown)
	var stats: Dictionary = settle._stats
	_check("结算快照总分>0", int(stats.get("total_score", -1)) > 0)
	_check("结算快照总金币>0（花销不扣）", int(stats.get("coins", -1)) > 0)

	## 链1：遥测 run_end 与结算快照同口径（settlement ↔ telemetry 文件）
	var history: Array = Telemetry.get_run_history()
	_check("链1 遥测读取到本局（1 条完整局）", history.size() == 1)
	if history.size() == 1:
		var entry: Dictionary = history[0]
		_check("链1 run_end 三值与结算快照一致",
			int(entry["total_score"]) == int(stats["total_score"])
			and int(entry["total_coins"]) == int(stats["coins"])
			and int(entry["max_once_score"]) == int(stats["max_once_score"]))
		_check("链1 buffs 与结算快照同源（1 条）",
			entry["buffs"] is Array and (entry["buffs"] as Array).size() == 1
			and (stats["buffs"] as Array).size() == 1
			and str((entry["buffs"] as Array)[0].get("id", ""))
				== str((stats["buffs"] as Array)[0].get("id", "")))
		_check("链1 result=win", str(entry["result"]) == "win")

	## ---------------- 退回主菜单 → 点「历史」 ----------------
	settle._on_end_button_pressed()
	var splash_ready := await _wait_until(func() -> bool:
		var sc: Node = SceneManager.current_scene
		return sc != null and sc.name == &"SplashMenu" and sc.is_node_ready(), 20.0)
	_check("退回主菜单", splash_ready)
	if not splash_ready:
		return
	await get_tree().create_timer(0.4).timeout
	var splash: Node = SceneManager.current_scene
	var history_ui: CanvasLayer = splash.get_node("history_ui")
	splash.get_node("ButtonColumn/history_button").pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	_check("链2 点「历史」→ 面板弹出、非空态", history_ui.visible
		and not history_ui.empty_label.visible)
	var row_container: VBoxContainer = history_ui.row_container
	_check("链2 一行记录", row_container.get_child_count() == 1)
	if row_container.get_child_count() == 1:
		var row0: Node = row_container.get_child(0)
		_check("链3 行数据=结算画面（总分/总金币/单次最高）",
			row0.get_node("row_layout/score_label").text == str(int(stats["total_score"]))
			and row0.get_node("row_layout/coins_label").text == str(int(stats["coins"]))
			and row0.get_node("row_layout/max_once_label").text == str(int(stats["max_once_score"])))
		_check("链3 行胜负=胜、时间=run_end 本地格式",
			row0.get_node("row_layout/result_label").text == tr("胜")
			and row0.get_node("row_layout/time_label").text
				== Telemetry.format_run_end_time(float(Telemetry.get_run_history()[0]["ts"])))
		_check("链3 行 BUFF 图标数=结算快照条数",
			row0.get_node("row_layout/buff_scroll/buff_icons").get_child_count()
				== (stats["buffs"] as Array).size())

	## ---------------- 旧格式文件回退（集成态）----------------
	var entry_ts: float = float(Telemetry.get_run_history()[0]["ts"])
	var old_file := FileAccess.open(TELEMETRY_DIR + "/run_20261231_235959_oldfmt.jsonl", FileAccess.WRITE)
	if old_file != null:
		old_file.store_line(JSON.stringify({
			"schema_ver": 1, "event": "run_start", "ts": entry_ts - 100.0, "device_id": "probe",
			"run_id": "old", "stage": 1, "round": 1, "coins": 0, "hp": 3, "score": 0,
		}))
		old_file.store_line(JSON.stringify({
			"schema_ver": 1, "event": "run_end", "ts": entry_ts + 5000.0, "device_id": "probe",
			"run_id": "old", "stage": 1, "round": 1, "coins": 0, "hp": 3, "score": 0,
			"result": "fail",
		}))
		old_file = null
	EventBus.event_emit('history_ui', ['hide'])
	await get_tree().process_frame
	splash.get_node("ButtonColumn/history_button").pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	_check("链4 重开重建为两行（新局+旧格式）", row_container.get_child_count() == 2)
	if row_container.get_child_count() == 2:
		var old_row: Node = row_container.get_child(0)
		var new_row: Node = row_container.get_child(1)
		_check("链4 旧格式行在最上且「—」×3、无图标、败标",
			old_row.get_node("row_layout/score_label").text == "—"
			and old_row.get_node("row_layout/coins_label").text == "—"
			and old_row.get_node("row_layout/max_once_label").text == "—"
			and old_row.get_node("row_layout/buff_scroll/buff_icons").get_child_count() == 0
			and old_row.get_node("row_layout/result_label").text == tr("败"))
		_check("链4 新局在其下且数据不变",
			new_row.get_node("row_layout/score_label").text == str(int(stats["total_score"])))

	## ---------------- 收尾：还原真实数据 ----------------
	_restore_saves()
	_restore_telemetry_dir()
	_check("收尾 真实遥测目录与存档已还原",
		not DirAccess.dir_exists_absolute(_bak_dir)
		and DirAccess.dir_exists_absolute(TELEMETRY_DIR)
		and not FileAccess.file_exists(SaveManager.SAVE_PATH + ".chain_probe_bak"))
