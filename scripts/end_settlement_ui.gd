extends CanvasLayer
## 游戏结束结算界面子场景（胜利/失败两态）：内部节点引用集中持有（% 唯一名自持引用）
## 订阅 EventBus run_end 取数显示：buff 列表取 Telemetry 快照，其余取 Current

## 胜利/失败标题文案
const TITLE_WIN := "通关达成"
const TITLE_FAIL := "战败"

@onready var paper_texture: TextureRect = %paper_texture
@onready var end_title_label: Label = %end_title_label
@onready var buff_row: HFlowContainer = %buff_row
@onready var coins_label: Label = %coins_label
@onready var max_once_label: Label = %max_once_label
@onready var total_score_label: Label = %total_score_label
@onready var again_button: TextureButton = %again_button
@onready var end_button: TextureButton = %end_button
@onready var buff_board: NinePatchRect = %buff_board

## 缓冲的数据快照（run_end 时点取值，动效播放期间 Current 可能变化）
var _stats: Dictionary = {}
## 是否正在播放动效（防重入）
var _is_showing := false


func _ready() -> void:
	EventBus.subscribe("run_end", _on_run_end)
	## 双收口按钮信号接线（两态统一：again → 选人重开；end → splash 退出）
	again_button.pressed.connect(_on_again_pressed)
	end_button.pressed.connect(_on_end_button_pressed)


## ============================================================
## EventBus 事件处理
## ============================================================

## run 结束：缓冲数据快照后显示结算画面（win/fail 两态）
func _on_run_end(result: String) -> void:
	if _is_showing:
		return
	_is_showing = true
	## 缓冲快照：buff 列表取遥测 run 级全量清单；金币/总得分取本局毛收入累计器
	## （end-settlement-ui 规格：总金币=本局累计获得金币含起始与花销不扣减，
	## 总得分=本局全程累计分数含过关前各关、胜利清零不切断），单次最高仍取 Current
	_stats = {
		"result": result,
		"buffs": Telemetry.get_run_buffs_snapshot(),
		"coins": Current.run_coins_earned,
		"max_once_score": Current.max_once_score,
		"total_score": Current.run_score_earned,
	}
	_setup_and_show(_stats)


## ============================================================
## 对外接口
## ============================================================

## 注入两态文案并显示（模式对齐 clear_stage_ui：内部自持引用驱动动效）
func setup(result: String, stats: Dictionary) -> void:
	_setup_and_show({"result": result, "stats": stats})


## ============================================================
## 显示与动效（全程 TWEEN_PAUSE_PROCESS，暂停中播放）
## ============================================================

## 结算音效按次音量（sfx-feedback-hookup：胜利/失败共用一档,试听后回写定稿值）
const END_SETTLEMENT_VOLUME_DB := 0.0


func _setup_and_show(data: Dictionary) -> void:
	## 陈旧 tooltip 回收（tooltip-over-settlement 修复）：结算弹出即暂停树，
	## mouse_exited 不再派发，悬停残留 tooltip 会以 layer 100 叠在结算纸上方；
	## 本面板 buff 图标自身的 tooltip 不受影响（悬停时重新弹出）
	TooltipManager.hide_tooltip()
	## 打开时确认暂停（失败路径已 paused；胜利路径此处暂停收口流程）
	get_tree().paused = true
	## 公共锁登记（pause_ui 的 ESC 守卫只认 public_lock_array）：终局结算期间禁止 ESC
	## 切暂停；否则关暂停把 paused 拍回 false，WHEN_PAUSED 的本层收不到输入（两收口按钮失活）
	Current.public_lock_array.append("end_settlement")
	var result: String = data.get("result", "fail")
	## 结算收口（sfx-feedback-hookup）：弹层第一时刻按 result 分支播胜利/失败音，
	## 同刻停 BGM 与赋能火把循环（战斗已结束,火把不烧进结算；
	## 纸落下即响先例：结算音先于动效,AudioManager 暂停态照常播完,不阻塞节奏）
	AudioManager.stop_bgm()
	AudioManager.stop_loop_sfx("torch_loop")
	AudioManager.play_sfx("victory" if result == "win" else "gameover", 0.0, 0.0, END_SETTLEMENT_VOLUME_DB)
	var stats: Dictionary = data.get("stats", data)
	## 两态标题
	end_title_label.text = tr(TITLE_WIN) if result == "win" else tr(TITLE_FAIL)
	## buff 图标行：先清空再按快照重建（图标经 config buff/debuff 的 icon 键映射，tooltip 走 rich_tooltip 通路）
	for child in buff_row.get_children():
		child.queue_free()
	for buff_entry in stats.get("buffs", []):
		var icon_item := _create_buff_icon_item(buff_entry)
		if icon_item != null:
			buff_row.add_child(icon_item)
	## 数值行归零（等待滚动动效）
	coins_label.text = "0"
	max_once_label.text = "0"
	total_score_label.text = "0"
	## 重置可见态
	paper_texture.visible = true
	end_title_label.hide()
	buff_row.hide()
	coins_label.get_parent().hide()
	max_once_label.get_parent().hide()
	total_score_label.get_parent().hide()
	again_button.hide()
	end_button.hide()
	buff_board.hide()
	## 显示整层
	show()
	## 动效序列：面板掉入 → 标题/行打字机 → 数值滚动 → buff 图标逐个 → 确定按钮
	await EffectManager.top_to_bottom_effect(paper_texture, 0.5)
	end_title_label.show()
	await EffectManager.typewriter_effect(end_title_label, end_title_label.text, 0.5)
	var coins_row: Control = coins_label.get_parent()
	coins_row.show()
	await EffectManager.label_num_rolling_effect(coins_label, stats.get("coins", 0))
	var max_once_row: Control = max_once_label.get_parent()
	max_once_row.show()
	await EffectManager.label_num_rolling_effect(max_once_label, stats.get("max_once_score", 0))
	var total_row: Control = total_score_label.get_parent()
	total_row.show()
	await EffectManager.label_num_rolling_effect(total_score_label, stats.get("total_score", 0))
	buff_board.show()
	buff_row.show()
	for icon_item in buff_row.get_children():
		EffectManager.buff_pop_effect(icon_item)
		await Tools.time_sleep(0.08)
	again_button.disabled = false
	end_button.disabled = false
	## 动效完成后两按钮同时弹出
	again_button.show()
	end_button.show()


## buff 图标条目：PanelContainer+TextureRect（buff_texture.tscn 同款结构）+ buff_meta 元数据
func _create_buff_icon_item(buff_entry: Dictionary) -> Control:
	var item: PanelContainer = load("res://scenes/buff_texture.tscn").instantiate()
	var meta := _lookup_buff_meta(str(buff_entry.get("id", "")))
	if meta.is_empty():
		return null
	item.texture = load(str(meta["icon_path"]))
	item.set_meta("buff_meta", meta["meta"])
	item.set_rich_tooltip(TooltipFormatter.format_buff(meta["meta"]))
	return item


## 按 id 在 buff 配置中查找图标路径与元数据（结算只展示 buff，debuff 不上屏）
func _lookup_buff_meta(buff_id: String) -> Dictionary:
	if buff_id.is_empty():
		return {}
	for row: Dictionary in Tools.load_json_file("res://config/buff.json"):
		if str(row.get("buff_id", "")) == buff_id:
			return {"icon_path": row.get("buff_icon", ""), "meta": row}
	return {}


## ============================================================
## 收口按钮（两态统一：again → 选人重开，end → splash 退出）
## ============================================================

## "再玩一次"：解除暂停并回到选人画面，run_start 重置链由选人画面自然触发
func _on_again_pressed() -> void:
	## run 结束清档（task 6.1）：跳转处理开头同步删除存档槽，
	## 保证其后的新 run 与旧档隔离（不依赖退出路径）
	SaveManager.delete_save()
	## 释放终局结算锁（与 _setup_and_show 的登记对称，避免泄漏阻塞后续 ESC 暂停）
	Current.public_lock_array.erase("end_settlement")
	_is_showing = false
	hide()
	## 先恢复运行再切场景，避免暂停树阻塞场景切换
	get_tree().paused = false
	SceneManager.change_scene(&"hero_select")


## "退出"：解除暂停并回到游戏初始界面
func _on_end_button_pressed() -> void:
	## run 结束清档（task 6.1）：同上，两个出口都必须清档
	SaveManager.delete_save()
	## 释放终局结算锁（与 _setup_and_show 的登记对称，避免泄漏阻塞后续 ESC 暂停）
	Current.public_lock_array.erase("end_settlement")
	_is_showing = false
	hide()
	get_tree().paused = false
	SceneManager.change_scene(&"splash")
