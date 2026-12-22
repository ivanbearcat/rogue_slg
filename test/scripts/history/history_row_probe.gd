extends Node

## ============================================================
## 行模板冒烟探针（headless）—— add-run-history-ui task 3.2 + 6.3
## 用法: godot --headless --path . res://test/scripts/history/history_row_probe.tscn
##
## 断言：实例化 scenes/history_row.tscn 多行并按固定节点路径填值
##   - 结构：根为 PanelContainer（board.png 区域 StyleBoxTexture 底板、随内容自动
##     撑高），含 score_label/coins_label/max_once_label/result_label/buff_row/
##     time_label 固定路径；buff_row 为 HFlowContainer（可换行撑高行高）；
##     文本标签省略号截断（4.8 枚举 OVERRUN_TRIM_ELLIPSIS=3）；无行脚本
##   - 填值：正常行（总分/金币/单次最高/胜/时间）、「—」回退行、败行，
##     文本逐项正确、多行互不串行、无报错
## ============================================================

const ROW_SCENE := preload("res://scenes/history_row.tscn")

var _passed := 0
var _failed := 0
var _fail_names: Array = []


func _check(test_name: String, cond: bool) -> void:
	if cond:
		_passed += 1
		print("  [PASS] ", test_name)
	else:
		_failed += 1
		_fail_names.append(test_name)
		print("  [FAIL] ", test_name)


func _ready() -> void:
	await _run_all()
	print("\n=== HistoryRow 冒烟：通过 %d / 失败 %d ===" % [_passed, _failed])
	for fail_name in _fail_names:
		print("  [FAIL-项] ", fail_name)
	await get_tree().process_frame
	get_tree().quit(1 if _failed > 0 else 0)


func _fill_row(row: Node, score: String, coins: String, max_once: String,
		result: String, time_text: String) -> void:
	## history_ui.gd 同款固定节点路径填值（含「—」回退分支的模拟）
	row.get_node("row_layout/score_label").text = score
	row.get_node("row_layout/coins_label").text = coins
	row.get_node("row_layout/max_once_label").text = max_once
	row.get_node("row_layout/result_label").text = result
	row.get_node("row_layout/time_label").text = time_text


func _run_all() -> void:
	print("=== HistoryRow 冒烟开始 ===")
	## ---------- 结构 ----------
	var row: Node = ROW_SCENE.instantiate()
	add_child(row)
	_check("行根为 PanelContainer（自动撑高容器形态）", row is PanelContainer)
	var board: StyleBoxTexture = (row as PanelContainer).get_theme_stylebox("panel") as StyleBoxTexture
	_check("行根底板为 board.png 区域 StyleBoxTexture", board != null and board.texture != null)
	_check("行根最小高度 ≥44（VBox 行高下限，内容超出自动撑高）",
		(row as PanelContainer).custom_minimum_size.y >= 44.0)
	_check("行含固定路径六节点（result/score/coins/max_once/buff_scroll+buff_icons/time）",
		row.get_node_or_null("row_layout/result_label") != null
		and row.get_node_or_null("row_layout/score_label") != null
		and row.get_node_or_null("row_layout/coins_label") != null
		and row.get_node_or_null("row_layout/max_once_label") != null
		and row.get_node_or_null("row_layout/buff_scroll") != null
		and row.get_node_or_null("row_layout/buff_scroll/buff_icons") != null
		and row.get_node_or_null("row_layout/time_label") != null)
	_check("胜负列在行首（row_layout 第一个子节点）",
		row.get_node("row_layout").get_child(0) == row.get_node("row_layout/result_label"))
	_check("BUFF 区为区内横向滚动（ScrollContainer 横向 AUTO / 纵向禁用 + HBox 图标行）",
		row.get_node("row_layout/buff_scroll") is ScrollContainer
		and (row.get_node("row_layout/buff_scroll") as ScrollContainer).horizontal_scroll_mode
			== ScrollContainer.SCROLL_MODE_AUTO
		and (row.get_node("row_layout/buff_scroll") as ScrollContainer).vertical_scroll_mode
			== ScrollContainer.SCROLL_MODE_DISABLED
		and row.get_node("row_layout/buff_scroll/buff_icons") is HBoxContainer)
	_check("buff_icons 图标间距运行时生效（separation=10 与字段列间距一致）",
		(row.get_node("row_layout/buff_scroll/buff_icons") as HBoxContainer).get_theme_constant("separation") == 10)
	var score_label: Label = row.get_node("row_layout/score_label")
	var coins_label: Label = row.get_node("row_layout/coins_label")
	var max_once_label: Label = row.get_node("row_layout/max_once_label")
	var result_label: Label = row.get_node("row_layout/result_label")
	var time_label: Label = row.get_node("row_layout/time_label")
	_check("文本标签均省略号截断（4.8 OVERRUN_TRIM_ELLIPSIS=3）",
		score_label.text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS
		and coins_label.text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS
		and max_once_label.text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS
		and result_label.text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS
		and time_label.text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS)
	_check("行内无脚本（节点化约束：运行时只实例化+填值）",
		row.get_script() == null and score_label.get_script() == null
		and time_label.get_script() == null)

	## ---------- 填值：正常行 / 「—」回退行 / 败行 ----------
	_fill_row(row, "12345", "678", "88", "胜", "2026-12-22 15:30")
	_check("正常行文本：总分/金币/单次最高/胜/时间逐项正确",
		score_label.text == "12345" and coins_label.text == "678"
		and max_once_label.text == "88" and result_label.text == "胜"
		and time_label.text == "2026-12-22 15:30")

	var row_fallback: Node = ROW_SCENE.instantiate()
	add_child(row_fallback)
	_fill_row(row_fallback, "—", "—", "—", "败", "2026-01-01 00:00")
	_check("「—」回退行文本正确（旧日志缺字段）",
		row_fallback.get_node("row_layout/score_label").text == "—"
		and row_fallback.get_node("row_layout/coins_label").text == "—"
		and row_fallback.get_node("row_layout/max_once_label").text == "—"
		and row_fallback.get_node("row_layout/result_label").text == "败"
		and row_fallback.get_node("row_layout/time_label").text == "2026-01-01 00:00")

	## 多行并排（同 VBox 场景形态：宽度共涨互不干扰）
	var row3: Node = ROW_SCENE.instantiate()
	add_child(row3)
	_fill_row(row3, "99999", "1", "9999", "胜", "2025-06-30 08:05")
	_check("多行填值互不串行", row3.get_node("row_layout/score_label").text == "99999"
		and row.get_node("row_layout/score_label").text == "12345"
		and row_fallback.get_node("row_layout/score_label").text == "—")
