extends Node

## ============================================================
## 遥测历史能力探针（headless）—— add-run-history-ui tasks 1.1/1.2/2.1/2.2 + 6.1/6.2/6.3
## 用法: godot --headless --path . res://test/scripts/history/telemetry_history_probe.tscn
##
## 覆盖：
##   1.1/6.1 run_end payload：total_score/total_coins（结算毛收入口径）+ buffs
##        （局内获得清单）+ max_once_score（原有），payload 先写、后清 run 引用
##   1.2  run 文件保留上限三场景：超限修剪(55 伪造文件 + run_start → ≤50 且最旧
##        被删)、未超限不动、device.cfg 等非 run 文件原样；_disabled 跳过
##   2.1/6.2 get_run_history：倒序（排序真值=run_end 的 ts 而非文件名序）、缺
##        数值字段记 null（旧日志）、缺 buffs 记 null、非完整局（无 run_end）剔除、
##        limit 上限、解析容错（垃圾行跳过）
##   2.2/6.3 format_run_end_time："YYYY-MM-DD HH:MM" 本地格式串
##        （4.8 API：get_time_zone_from_system 的 bias 分钟偏移）
##
## 探针期把 user://telemetry 整目录搬到备份名下重建空目录（不碰真实遥测数据），
## 结束时原样搬回。
## ============================================================

var _passed := 0
var _failed := 0
var _fail_names: Array = []
## 备份目录带 ticks 后缀：探针中途崩溃也不会在下一次运行时误删真实遥测数据
var _bak_dir := "user://telemetry_history_probe_bak_%d" % Time.get_ticks_msec()

## 伪造 run 文件名前缀（2020 年时间戳，必然排在真实文件之前，保证修剪断言确定）
const FAKE_STAMP := "run_20200101_"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	## 探针保活：本场景作为启动 current_scene 时会被后续 change_scene 释放（防御）
	if get_tree().current_scene == self:
		get_tree().current_scene = null
	await _run_all()
	print("\n=== TelemetryHistory 探针：通过 %d / 失败 %d ===" % [_passed, _failed])
	for fail_name in _fail_names:
		print("  [FAIL-项] ", fail_name)
	await get_tree().process_frame
	get_tree().quit(1 if _failed > 0 else 0)


func _check(test_name: String, cond: bool) -> void:
	if cond:
		_passed += 1
		print("  [PASS] ", test_name)
	else:
		_failed += 1
		_fail_names.append(test_name)
		print("  [FAIL] ", test_name)


## ============================================================
## 遥测目录搬移（探针隔离）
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
	if DirAccess.dir_exists_absolute(Telemetry.TELEMETRY_DIR):
		var err := DirAccess.rename_absolute(Telemetry.TELEMETRY_DIR, _bak_dir)
		if err != OK:
			## 兜底：逐文件搬移
			DirAccess.make_dir_recursive_absolute(_bak_dir)
			var dir := DirAccess.open(Telemetry.TELEMETRY_DIR)
			if dir != null:
				for file_name in dir.get_files():
					DirAccess.rename_absolute(
						Telemetry.TELEMETRY_DIR + "/" + file_name, _bak_dir + "/" + file_name)
				_delete_dir_recursive(Telemetry.TELEMETRY_DIR)
	## 重建空遥测目录（autoload 已就绪，探针写入都进这里）
	DirAccess.make_dir_recursive_absolute(Telemetry.TELEMETRY_DIR)


func _restore_telemetry_dir() -> void:
	_delete_dir_recursive(Telemetry.TELEMETRY_DIR)
	if DirAccess.dir_exists_absolute(_bak_dir):
		DirAccess.rename_absolute(_bak_dir, Telemetry.TELEMETRY_DIR)


## ============================================================
## 伪造文件工具
## ============================================================

func _write_file(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(text)
		file = null


func _fake_envelope(event: String, ts: float) -> String:
	return JSON.stringify({
		"schema_ver": 1, "event": event, "ts": ts, "device_id": "probe",
		"run_id": "probe", "stage": 1, "round": 1, "coins": 0, "hp": 3, "score": 0,
	})


func _make_fake_run(file_name: String, events: Array) -> void:
	var lines: Array[String] = []
	for ev: Dictionary in events:
		var record := {
			"schema_ver": 1, "event": str(ev.get("event", "")), "ts": float(ev.get("ts", 0.0)),
			"device_id": "probe", "run_id": "probe", "stage": 1, "round": 1,
			"coins": 0, "hp": 3, "score": 0,
		}
		## payload 字段(result/total_score 等)并入信封——与真实 _safe_write 的 merge 同构
		record.merge(ev, true)
		lines.append(JSON.stringify(record))
	_write_file(Telemetry.TELEMETRY_DIR + "/" + file_name, "\n".join(lines) + "\n")


func _make_fake_fakes(count: int) -> void:
	for i in range(count):
		_make_fake_run("%s%06d_%04d.jsonl" % [FAKE_STAMP, i, i],
			[{"event": "run_end", "ts": float(i)}])


func _count_run_files() -> int:
	var dir := DirAccess.open(Telemetry.TELEMETRY_DIR)
	var count := 0
	if dir != null:
		for file_name in dir.get_files():
			if file_name.begins_with("run_") and file_name.ends_with(".jsonl"):
				count += 1
	return count


func _file_exists(name: String) -> bool:
	return FileAccess.file_exists(Telemetry.TELEMETRY_DIR + "/" + name)


func _read_last_line(path: String) -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return ""
	var last := ""
	while not file.eof_reached():
		var line := file.get_line()
		if not line.is_empty():
			last = line
	file = null
	return last


## ============================================================
## 主流程
## ============================================================

func _run_all() -> void:
	print("=== TelemetryHistory 探针开始 ===")
	_stash_telemetry_dir()
	## ---------------- C0. 空目录读取（2.1 前置）----------------
	_check("C0 空遥测目录 get_run_history 返回空数组", Telemetry.get_run_history().is_empty())

	## ---------------- A. run_end 补结算同口径字段（1.1/6.1）----------------
	Current._run_score_earned = 777
	Current._run_coins_earned = 555
	Current.max_once_score = 88
	EventBus.event_emit("run_start", ["soldier"])
	var run_file: String = Telemetry.run_file_path
	_check("A run_start 落盘产生 run 文件", _file_exists(run_file.get_file()))
	## 注入本局 buff 清单（run_start 会重置累积，故在 run_start 之后写入）
	Telemetry._run_buffs = [{"id": "probe_buff", "source": "shop", "acquired_stage": 1}]
	EventBus.event_emit("run_end", ["win"])
	var last_line := _read_last_line(run_file)
	var parsed: Variant = JSON.parse_string(last_line)
	_check("A run_end 末行可解析且 event=run_end",
		parsed is Dictionary and str(parsed.get("event", "")) == "run_end")
	_check("A run_end 含 total_score 与毛收入一致（777）",
		parsed is Dictionary and int(parsed.get("total_score", -1)) == 777)
	_check("A run_end 含 total_coins 与毛收入一致（555）",
		parsed is Dictionary and int(parsed.get("total_coins", -1)) == 555)
	_check("A run_end 含 max_once_score（88，原有字段保留）",
		parsed is Dictionary and int(parsed.get("max_once_score", -1)) == 88)
	_check("A run_end 含 buffs 清单（id/source/acquired_stage）", parsed is Dictionary \
		and parsed.get("buffs") is Array \
		and (parsed.get("buffs") as Array).size() == 1 \
		and str((parsed.get("buffs") as Array)[0].get("id", "")) == "probe_buff" \
		and str((parsed.get("buffs") as Array)[0].get("source", "")) == "shop")
	_check("A run_end 含 result=win", parsed is Dictionary and str(parsed.get("result", "")) == "win")
	_check("A 信封字段保留（schema_ver/device_id）",
		parsed is Dictionary and int(parsed.get("schema_ver", 0)) == 1
			and str(parsed.get("device_id", "")) == Telemetry.device_id)
	_check("A run_end 后 run 引用已清空（payload 先写后清）",
		Telemetry.run_file_path.is_empty() and Telemetry.run_id.is_empty())
	Current._run_score_earned = 0
	Current._run_coins_earned = 0
	Telemetry._run_buffs = []

	## ---------------- B. 保留上限（1.2 三场景）----------------
	## B1 超限修剪：A 的真实文件 + 55 伪造 = 56 个，再 run_start（同秒名冲突防御：等 1.1s）
	await get_tree().create_timer(1.1).timeout
	_make_fake_fakes(55)
	_write_file(Telemetry.TELEMETRY_DIR + "/device.cfg", "fake-device-content")
	_write_file(Telemetry.TELEMETRY_DIR + "/notes.cfg", "decoy-non-run-file")
	var cfg_before := FileAccess.get_file_as_bytes(Telemetry.TELEMETRY_DIR + "/device.cfg")
	_check("B1 预置 56 个 run 文件", _count_run_files() == 56)
	EventBus.event_emit("run_start", ["soldier"])
	_check("B1 超限修剪后 run 文件数 ≤50（=50）", _count_run_files() == 50)
	_check("B1 最旧的 7 个被删（0000 与 0006 不在）",
		not _file_exists(FAKE_STAMP + "000000_0000.jsonl")
		and not _file_exists(FAKE_STAMP + "000006_0006.jsonl"))
	_check("B1 第 8 旧起保留（0007 在）", _file_exists(FAKE_STAMP + "000007_0007.jsonl"))
	_check("B1 本局新文件保留", not Telemetry.run_file_path.is_empty()
		and _file_exists(Telemetry.run_file_path.get_file()))
	_check("B1 device.cfg 未被修剪", _file_exists("device.cfg")
		and FileAccess.get_file_as_bytes(Telemetry.TELEMETRY_DIR + "/device.cfg") == cfg_before)
	_check("B1 非 run 文件 notes.cfg 原样", _file_exists("notes.cfg"))
	EventBus.event_emit("run_end", ["fail"])

	## B2 未超限不动：清空后放 3 个伪造
	_delete_dir_recursive(Telemetry.TELEMETRY_DIR)
	DirAccess.make_dir_recursive_absolute(Telemetry.TELEMETRY_DIR)
	_make_fake_fakes(3)
	_write_file(Telemetry.TELEMETRY_DIR + "/device.cfg", "fake-device-content")
	await get_tree().create_timer(1.1).timeout
	EventBus.event_emit("run_start", ["soldier"])
	_check("B2 未超限不删任何既有文件（3 伪造 + 新 1 = 4）",
		_count_run_files() == 4 and _file_exists(FAKE_STAMP + "000000_0000.jsonl")
		and _file_exists(FAKE_STAMP + "000002_0002.jsonl"))
	EventBus.event_emit("run_end", ["fail"])

	## B3 _disabled 时跳过修剪：置禁用后 run_start 不写盘、不修剪
	Telemetry._disabled = true
	var b3_count := _count_run_files()
	await get_tree().create_timer(1.1).timeout
	EventBus.event_emit("run_start", ["soldier"])
	_check("B3 _disabled 时 run_start 不落盘、不修剪（数量不变）", _count_run_files() == b3_count)
	Telemetry._disabled = false

	## ---------------- C. get_run_history 与格式化（2.1/2.2）----------------
	_delete_dir_recursive(Telemetry.TELEMETRY_DIR)
	DirAccess.make_dir_recursive_absolute(Telemetry.TELEMETRY_DIR)
	## 名字序与 ts 序刻意相反：name 最新的 late 反而 ts 最老（验证排序真值 = ts）
	_make_fake_run("run_20260101_000001_early.jsonl", [
		{"event": "run_start", "ts": 2900.0},
		{"event": "run_end", "ts": 3000.0, "result": "win", "total_score": 1200,
			"total_coins": 88, "max_once_score": 300,
			"buffs": [{"id": "probe_buff", "source": "shop", "acquired_stage": 1}]},
	])
	_make_fake_run("run_20260101_000002_mid.jsonl", [
		{"event": "run_end", "ts": 2000.0, "result": "fail"},  ## 旧版本日志：缺全部新字段
	])
	_make_fake_run("run_20260101_000003_late.jsonl", [
		{"event": "run_end", "ts": 1000.0, "result": "win", "total_score": 50},  ## 半旧：有分无金币/buff
	])
	_make_fake_run("run_20260101_000004_broken.jsonl", [
		{"event": "run_start", "ts": 500.0},
		{"event": "stage_start", "ts": 510.0},
	])
	## 解析容错：垃圾行 + 合法 run_end 混排（垃圾行跳过、文件仍计入）
	_write_file(Telemetry.TELEMETRY_DIR + "/run_20260101_000005_dirty.jsonl",
		"not-a-json-line\n" + _fake_envelope("run_end", 4000.0) + "\n")
	var history: Array = Telemetry.get_run_history()
	_check("C 非完整局（无 run_end）剔除：broken 不产生条目（共 4 条）", history.size() == 4)
	_check("C 倒序按 run_end 的 ts（非文件名序）：3000→2000→1000→4000 前置", \
		history.size() == 4
		and float(history[0]["ts"]) == 4000.0 and float(history[1]["ts"]) == 3000.0
		and float(history[2]["ts"]) == 2000.0 and float(history[3]["ts"]) == 1000.0)
	_check("C total_score 正常收集（1200）", int(history[1]["total_score"]) == 1200)
	_check("C total_coins/max_once_score/buffs 正常收集", \
		int(history[1]["total_coins"]) == 88 \
		and int(history[1]["max_once_score"]) == 300 \
		and history[1]["buffs"] is Array \
		and (history[1]["buffs"] as Array).size() == 1 \
		and str((history[1]["buffs"] as Array)[0].get("id", "")) == "probe_buff")
	_check("C 缺字段记 null（旧日志回退：mid 全缺、late 半缺）", \
		history[2]["total_score"] == null and history[2]["total_coins"] == null \
		and history[2]["max_once_score"] == null and history[2]["buffs"] == null \
		and int(history[3]["total_score"]) == 50 and history[3]["total_coins"] == null \
		and history[3]["buffs"] == null)
	_check("C result 收集（fail/win）", str(history[2]["result"]) == "fail"
		and str(history[1]["result"]) == "win")
	var limited: Array = Telemetry.get_run_history(1)
	_check("C limit=1 只返回最新 1 条（ts=4000）",
		limited.size() == 1 and float(limited[0]["ts"]) == 4000.0)

	## 2.2 本地格式串：形状 + 与 datetime dict 直算交叉验证（4.8 API：bias 为分钟）
	var fmt := Telemetry.format_run_end_time(3000.0)
	var regex := RegEx.new()
	regex.compile("^\\d{4}-\\d{2}-\\d{2} \\d{2}:\\d{2}$")
	_check("C2 格式串形状 YYYY-MM-DD HH:MM", regex.search(fmt) != null)
	var offset_sec := int(Time.get_time_zone_from_system()["bias"]) * 60
	var d := Time.get_datetime_dict_from_unix_time(int(3000.0 + offset_sec))
	var expected := "%04d-%02d-%02d %02d:%02d" % [d["year"], d["month"], d["day"], d["hour"], d["minute"]]
	_check("C2 本地时间=UTC+时区偏移（交叉验证）", fmt == expected)
	_check("C2 小数秒按分钟截断", Telemetry.format_run_end_time(3000.7) == expected)

	## ---------------- 收尾：还原真实遥测目录 ----------------
	_restore_telemetry_dir()
	_check("收尾 真实遥测目录已还原（探针目录已删）",
		not DirAccess.dir_exists_absolute(_bak_dir)
		and DirAccess.dir_exists_absolute(Telemetry.TELEMETRY_DIR))
