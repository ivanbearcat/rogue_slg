extends CanvasLayer
## 主菜单历史记录面板（run-history）：读取遥测完整局记录（带 run_end 行的 run 文件），
## 倒序展示每局结算同口径数据：总得分/总金币/单次最高（缺字段的旧日志显示「—」）、
## 胜负标记、BUFF 图标行（buff.json 查表实例化 buff_texture.tscn 挂 rich tooltip，
## 结算 buff 板同款；缺 buffs 字段的旧日志不渲染图标）与结束时间。
## 行模板为 scenes/history_row.tscn（无行脚本，行高统一，BUFF 超宽经区内
## 横向滚动条查看），
## 运行时只实例化并按固定节点路径填值（buff_texture.tscn 同模式）。
## 开合走 EventBus 'history_ui' ['show'/'hide']（对齐 setting_ui 先例：面板自订阅，
## 多关闭路径收敛统一出口）；每次打开按当前日志重建列表（新完成的一局即时可见）。

const ROW_SCENE := preload("res://scenes/history_row.tscn")
const BUFF_ITEM_SCENE := preload("res://scenes/buff_texture.tscn")
## buff 配置表（结算 _lookup_buff_meta 同源）
const BUFF_CFG_PATH := "res://config/buff.json"
## 旧版本日志缺数值字段的占位符
const SCORE_PLACEHOLDER := "—"
## 胜/败标记着色（实例级 self_modulate 调制白字，黑描边保持黑；
## 共享 LabelSettings 资源不可逐实例改色）
const RESULT_WIN_COLOR := Color(0.45, 1, 0.45)
const RESULT_FAIL_COLOR := Color(1, 0.42, 0.42)
## 行内 BUFF 图标边长（源图为 11px，结算板以 4x 缩放显示；行内取 24px 悬停热区）
const BUFF_ICON_SIZE := 24.0

@onready var row_container: VBoxContainer = %row_container
@onready var empty_label: Label = %empty_label
@onready var end_button: TextureButton = %end_button


func _ready() -> void:
	EventBus.subscribe('history_ui', _on_history_ui_event)
	end_button.pressed.connect(_on_close_pressed)


func _notification(what: int) -> void:
	## 语言热切换后重建动态行（静态文案由引擎自动刷新；对齐 splash_menu 先例）
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready() and visible:
		_rebuild_rows()


## ============================================================
## EventBus 事件处理
## ============================================================

## 开合统一入口（design D6）：show 先重建列表再显示；hide 收敛出口
func _on_history_ui_event(ops: String) -> void:
	if ops == 'show':
		_rebuild_rows()
		show()
	elif ops == 'hide':
		hide()


## 关闭按钮：与未来其他关闭路径收敛到统一 EventBus 出口
func _on_close_pressed() -> void:
	EventBus.event_emit('history_ui', ['hide'])


## ============================================================
## 列表重建
## ============================================================

## 重建列表：清行容器 → 按 get_run_history 结果实例化 history_row 填值；
## 无完整局记录显示空态 Label
func _rebuild_rows() -> void:
	for child in row_container.get_children():
		child.queue_free()
	var history: Array = Telemetry.get_run_history()
	empty_label.visible = history.is_empty()
	## buff.json 单次加载内存查（Tools.load_json_file 不缓存，逐条重读开销大）
	var buff_cfg: Array = Tools.load_json_file(BUFF_CFG_PATH)
	for entry: Dictionary in history:
		var row: Node = ROW_SCENE.instantiate()
		row_container.add_child(row)
		_fill_row(row, entry, buff_cfg)


## 按固定节点路径填一行（buff_texture.tscn 同模式）
func _fill_row(row: Node, entry: Dictionary, buff_cfg: Array) -> void:
	var result: String = str(entry["result"])
	var result_label: Label = row.get_node("row_layout/result_label")
	result_label.text = tr("胜") if result == "win" else tr("败")
	result_label.self_modulate = RESULT_WIN_COLOR if result == "win" else RESULT_FAIL_COLOR
	row.get_node("row_layout/score_label").text = _stat_text(entry["total_score"])
	row.get_node("row_layout/coins_label").text = _stat_text(entry["total_coins"])
	row.get_node("row_layout/max_once_label").text = _stat_text(entry["max_once_score"])
	row.get_node("row_layout/time_label").text = Telemetry.format_run_end_time(float(entry["ts"]))
	## BUFF 图标条：缺清单（旧日志 null）不渲染；debuff 不在 buff.json 中，查表
	## 不命中自然跳过不上屏（对齐结算先例：结算只展示 buff）。
	## 图标超宽由 buff_scroll 区内横向滚动，行高保持统一
	var buff_icons: HBoxContainer = row.get_node("row_layout/buff_scroll/buff_icons")
	var buffs: Variant = entry["buffs"]
	if buffs is Array:
		for buff_entry: Dictionary in buffs:
			var meta := _lookup_buff_meta(str(buff_entry.get("id", "")), buff_cfg)
			if meta.is_empty():
				continue
			var icon: PanelContainer = BUFF_ITEM_SCENE.instantiate()
			icon.custom_minimum_size = Vector2(BUFF_ICON_SIZE, BUFF_ICON_SIZE)
			icon.texture = load(str(meta["icon_path"]))
			icon.set_meta("buff_meta", meta["meta"])
			icon.set_rich_tooltip(TooltipFormatter.format_buff(meta["meta"]))
			buff_icons.add_child(icon)


## 数值 → 文本（旧版本日志缺字段显示「—」占位）
func _stat_text(value: Variant) -> String:
	return SCORE_PLACEHOLDER if value == null else str(value)


## 按 buff_id 查表（buff_cfg 为单次加载的 config/buff.json；查不到返回空字典，
## 调用方跳过该条——debuff 不在 buff.json 中，自然不上屏，对齐结算先例）
func _lookup_buff_meta(buff_id: String, buff_cfg: Array) -> Dictionary:
	if buff_id.is_empty():
		return {}
	for row: Dictionary in buff_cfg:
		if str(row.get("buff_id", "")) == buff_id:
			return {"icon_path": row.get("buff_icon", ""), "meta": row}
	return {}
