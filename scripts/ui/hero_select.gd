extends Control

## 英雄选择画面：三张职业卡片（士兵/法师/弓箭手）悬停高亮、点击选中，确认后进入战局
## 视觉资源全部来自场景预设：脚本只在预设样式资源间切换，不生成/赋值任何图片

## 职业 → 卡片容器节点名（与 game_manager.hero_property 键序、卡片文案一致）
const CARD_BY_HERO := {
	"soldier": "HeroCard",
	"mage": "HeroCard2",
	"archer": "HeroCard3",
}
## BOSS 行：boss_id → BossCell 节点名（与 boss_info.json 注册表键一致；
## 仅真实 BOSS 格在此登记，空占位格 BossCellReserved* 不连任何交互信号）
const BOSS_CELL_BY_ID := {
	"chaos_king": "BossCell",
}
## 高亮绿（与场景绿边框 StyleBoxFlat_green 的 border_color 同色）
const HIGHLIGHT_COLOR := Color(0, 1, 0, 1)
## 名称默认色（白）
const NAME_COLOR_DEFAULT := Color(1, 1, 1, 1)

## 选中/悬停高亮的绿边框样式（场景预设 sub-resource，与黑框同几何参数）
@export var style_box_green: StyleBoxFlat

## 当前选中职业（空串 = 未选中）
var selected_hero_id := ""
## 当前选中 BOSS（boss_id；进画面即默认选中首格，恒有选中不设空值分支）
var selected_boss_id := ""
## 切换锁：防止等待预加载期间重复点击触发多次场景切换
var _is_switching := false

## 黑框样式：_ready 时从卡片 Panel 上取三卡共享的既有场景预设资源（同一实例）
var _black_box: StyleBoxFlat

## 职业 → 职业名源文本（与场景卡片 hero_name 文本一致，源文本即翻译 KEY）
const HERO_NAME_KEYS := {
	"soldier": "士兵",
	"mage": "法师",
	"archer": "弓箭手",
}
## hero_property 持有者（移动力取数；script 常量读取不实例化）
const GM_SCRIPT := preload("res://scripts/game_manager.gd")

## tooltip 数据源（_ready 一次装载；翻译/格式化仍按悬停时刻进行——task 5.1/5.2）
var _boss_info_rows: Array = []
var _debuff_rows: Array = []
var _hero_skill_rows: Array = []

func _ready() -> void:
	## 战局场景较大，进入本画面时后台预加载，确认切换不卡帧
	SceneManager.preload_scene(&"main")
	$confirm_button.pressed.connect(_on_confirm_pressed)
	## 悬停/点击都挂在整张卡的 Panel 上（hero_icon 已预设 mouse_filter = Ignore）
	for hero_id: String in CARD_BY_HERO:
		var panel: PanelContainer = get_node("CenterContainer/" + CARD_BY_HERO[hero_id] + "/Panel")
		if _black_box == null:
			_black_box = panel.get_theme_stylebox("panel") as StyleBoxFlat
		panel.mouse_entered.connect(_on_card_mouse_entered.bind(hero_id, panel))
		panel.mouse_exited.connect(_on_card_mouse_exited.bind(hero_id, panel))
		panel.gui_input.connect(_on_card_gui_input.bind(hero_id, panel))
		## 英雄卡 tooltip 动态绑定（task 5.2）：存 hero_id，悬停时刻才翻译与格式化
		TooltipManager.set_dynamic_tooltip(panel, hero_id, _format_hero_tooltip)
	## BOSS 行交互挂接（task 4.2）：与英雄卡同构的悬停/点击/切换三件套；
	## 空占位格（BossCellReserved*）不连信号，脚本不处理即无响应
	for boss_id: String in BOSS_CELL_BY_ID:
		var boss_panel: PanelContainer = get_node("BossRow/" + BOSS_CELL_BY_ID[boss_id] + "/Panel")
		boss_panel.mouse_entered.connect(_on_boss_mouse_entered.bind(boss_id, boss_panel))
		boss_panel.mouse_exited.connect(_on_boss_mouse_exited.bind(boss_id, boss_panel))
		boss_panel.gui_input.connect(_on_boss_gui_input.bind(boss_id, boss_panel))
		## BOSS 格 tooltip 动态绑定（task 5.1）：存 boss_id，悬停时刻组装内容；
		## set_dynamic_tooltip 内部清空原生 tooltip_text 防双显
		TooltipManager.set_dynamic_tooltip(boss_panel, boss_id, _format_boss_tooltip)
	## tooltip 配置数据源一次装载（boss_info/debuff/hero_skill）
	_boss_info_rows = Tools.load_json_file("res://config/boss_info.json")
	_debuff_rows = Tools.load_json_file("res://config/debuff.json")
	_hero_skill_rows = Tools.load_json_file("res://config/hero_skill.json")
	_apply_boss_default_selection()
	## 选人画面（add-scene-bgm）：首页曲幂等补播（从主菜单来同 stream 早退、旋律延续；
	## 从结算"再玩一次"来 BGM 已停则补上菜单旋律）+ 停风声（风仅在主菜单发声，自然淡出）
	AudioManager.play_bgm("res://audio/bgm/首页.ogg") # NO_TRANSLATE 资源路径
	AudioManager.stop_ambient()

## 悬停临时高亮：悬停卡边框切绿（已选中卡本就是绿，重复切换同资源无副作用）
func _on_card_mouse_entered(hero_id: String, panel: PanelContainer) -> void:
	panel.add_theme_stylebox_override("panel", style_box_green)

## 移开：未选中卡回黑框；已选中卡不回退（保持绿）
func _on_card_mouse_exited(hero_id: String, panel: PanelContainer) -> void:
	if hero_id != selected_hero_id:
		panel.add_theme_stylebox_override("panel", _black_box)

## 点击选中：点击已选卡为无操作（无反选）；点新卡先复原旧卡再置新卡为选中。
## 不变量：任意时刻至多一张卡处于选中态
func _on_card_gui_input(event: InputEvent, hero_id: String, panel: PanelContainer) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT \
	and event.is_pressed() == true:
		if hero_id == selected_hero_id:
			return
		_restore_selected_card()
		selected_hero_id = hero_id
		panel.add_theme_stylebox_override("panel", style_box_green)
		$confirm_button.disabled = false
		## 名称逐卡着色走各自 Label 的 self_modulate（绿=选中，白=默认）：
		## 三个名称共享同一 LabelSettings，直接改其 font_color 会全组生效，
		## 无法表达"仅选中卡名称变绿、旧卡名称恢复默认"，故共享资源保持默认白不动
		_name_label(hero_id).self_modulate = HIGHLIGHT_COLOR

## 复原旧选中卡：黑框 + 名称恢复默认色
func _restore_selected_card() -> void:
	if selected_hero_id.is_empty():
		return
	var old_panel: PanelContainer = get_node("CenterContainer/" + CARD_BY_HERO[selected_hero_id] + "/Panel")
	old_panel.add_theme_stylebox_override("panel", _black_box)
	_name_label(selected_hero_id).self_modulate = NAME_COLOR_DEFAULT
	selected_hero_id = ""

## 职业 → 该卡名称 Label
func _name_label(hero_id: String) -> Label:
	return get_node("CenterContainer/" + CARD_BY_HERO[hero_id] + "/hero_name")

## BOSS 行默认选中（spec"BOSS 行默认选中"）：进画面即选中第一格（当前混沌之王），
## 呈现与点击选中一致的选中态（绿框 + 名称变绿），不出现无选中态
func _apply_boss_default_selection() -> void:
	selected_boss_id = BOSS_CELL_BY_ID.keys()[0]
	var first_panel: PanelContainer = get_node("BossRow/" + BOSS_CELL_BY_ID[selected_boss_id] + "/Panel")
	first_panel.add_theme_stylebox_override("panel", style_box_green)
	_boss_name_label(selected_boss_id).self_modulate = HIGHLIGHT_COLOR

## BOSS 格悬停临时高亮（与英雄卡同款绿框资源）
func _on_boss_mouse_entered(boss_id: String, panel: PanelContainer) -> void:
	panel.add_theme_stylebox_override("panel", style_box_green)

## BOSS 格移开：未选中格回黑框；已选中格不回退（保持绿）
func _on_boss_mouse_exited(boss_id: String, panel: PanelContainer) -> void:
	if boss_id != selected_boss_id:
		panel.add_theme_stylebox_override("panel", _black_box)

## BOSS 格点击选中：与英雄卡同构——已选格无反选；切换先复原旧格再置新格选中
func _on_boss_gui_input(event: InputEvent, boss_id: String, panel: PanelContainer) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT \
	and event.is_pressed() == true:
		if boss_id == selected_boss_id:
			return
		_restore_selected_boss_cell()
		selected_boss_id = boss_id
		panel.add_theme_stylebox_override("panel", style_box_green)
		_boss_name_label(boss_id).self_modulate = HIGHLIGHT_COLOR

## 复原旧选中 BOSS 格：黑框 + 名称恢复默认色
func _restore_selected_boss_cell() -> void:
	if selected_boss_id.is_empty():
		return
	var old_panel: PanelContainer = get_node("BossRow/" + BOSS_CELL_BY_ID[selected_boss_id] + "/Panel")
	old_panel.add_theme_stylebox_override("panel", _black_box)
	_boss_name_label(selected_boss_id).self_modulate = NAME_COLOR_DEFAULT
	selected_boss_id = ""

## boss_id → 该格名称 Label
func _boss_name_label(boss_id: String) -> Label:
	return get_node("BossRow/" + BOSS_CELL_BY_ID[boss_id] + "/boss_name")

## ============================================================
## 选人画面悬停 tooltip（task 5.1/5.2）：formatter 均为悬停时刻才翻译与格式化
## （语言热切换后再次悬停取实时值）；数据 = 配置文件按 ID 查行
## ============================================================

## BOSS 格 tooltip 内容（boss-select-row task 5.1）：标题行（BOSS 名称，紫 BOSS
## 语义色）→ 分割线 → 弱点行（TooltipFormatter 门槛句构建入口：门槛句 + 达成说明）
## → 固定诅咒行 → 常驻能力行（逐条 format_debuff 同款布局）。条目缺对应字段时
## 该行省略且不产生错误
func _format_boss_tooltip(boss_id: String) -> String:
	var entry := _find_boss_row(boss_id)
	if entry.is_empty():
		return ""
	var bbcode: String = "[color=%s][font_size=20]%s[/font_size][/color]" % [
		TooltipFormatter.BOSS_COLOR, tr(str(entry.get("boss_name", "")))]
	bbcode += "\n[hr color=#777777 height=1 width=100%]"
	if entry.has("boss_gate_type"):
		bbcode += "\n" + TooltipFormatter.format_weakness_sentence(
			str(entry["boss_gate_type"]), int(entry.get("boss_gate_count", 0)))
	for curse_id in entry.get("boss_fixed_curses", []):
		var curse_row := _find_debuff_row(str(curse_id))
		if not curse_row.is_empty():
			bbcode += "\n" + TooltipFormatter.format_debuff(curse_row)
	for ability_id in entry.get("boss_abilities", []):
		var ability_row := _find_debuff_row(str(ability_id))
		if not ability_row.is_empty():
			bbcode += "\n" + TooltipFormatter.format_debuff(ability_row)
	return bbcode

## 英雄卡 tooltip 内容（task 5.2）：职业名行 → 移动力行（hero_property.movement，
## "移动力：%d 格"）→ 技能行（hero_skill.json 按职业过滤，逐条"技能名：描述"）；
## 该职业无配置行时显示"技能待实装"占位行（实装后加配置行即自动补全）
func _format_hero_tooltip(hero_id: String) -> String:
	var bbcode: String = "[color=#FFD700][font_size=20]%s[/font_size][/color]" % tr(str(HERO_NAME_KEYS.get(hero_id, hero_id)))
	bbcode += "\n[hr color=#777777 height=1 width=100%]"
	var movement: int = int(GM_SCRIPT.hero_property[hero_id]["movement"])
	bbcode += "\n" + tr("移动力：%d 格") % movement
	var skill_rows: Array = []
	for row: Dictionary in _hero_skill_rows:
		if str(row.get("hero_id", "")) == hero_id:
			skill_rows.append(row)
	if skill_rows.is_empty():
		bbcode += "\n" + tr("技能待实装")
	else:
		for row: Dictionary in skill_rows:
			bbcode += "\n" + tr(str(row.get("skill_name", ""))) + "：" + tr(str(row.get("skill_tooltip", "")))
	return bbcode

## boss_info.json 按 boss_id 查条目（未命中返回空 Dictionary）
func _find_boss_row(boss_id: String) -> Dictionary:
	if boss_id.is_empty():
		return {}
	for row: Dictionary in _boss_info_rows:
		if str(row.get("boss_id", "")) == boss_id:
			return row
	return {}

## debuff.json 按 debuff_id 查行（固定诅咒/常驻能力 tooltip 取数）
func _find_debuff_row(debuff_id: String) -> Dictionary:
	for row: Dictionary in _debuff_rows:
		if str(row.get("debuff_id", "")) == debuff_id:
			return row
	return {}

func _on_confirm_pressed() -> void:
	if _is_switching:
		return
	_is_switching = true
	## 未选中（回归测试直调本入口）时沿用 Current 默认职业，不覆盖为空串；
	## 确认流程本身不因未选中被拦截（门控仅由按钮禁用态承担）
	var hero_id := selected_hero_id if not selected_hero_id.is_empty() else Current.selected_hero
	Current.selected_hero = hero_id
	## BOSS 行恒有选中（进画面默认选中首格），直接写入当前选中（task 4.2）
	Current.selected_boss = selected_boss_id
	print("选定英雄： " + hero_id + " / BOSS：" + selected_boss_id)
	## 遥测:run 生命周期起点(英雄确认进入战局)——第二参数附带 boss_id（design D7）
	EventBus.event_emit("run_start", [hero_id, selected_boss_id])
	## 即时反馈：禁用按钮并显示加载状态（等待预加载期间无响应的问题由此消除）
	var confirm_button: Button = $confirm_button
	confirm_button.disabled = true
	confirm_button.text = tr("加载中...")
	## 马赛克帘子转场：铺帘 → 骰子加载 → 等战局就绪(stage_start) → 拉帘进入战局
	await SceneTransition.transition_to(&"main", &"stage_start")
