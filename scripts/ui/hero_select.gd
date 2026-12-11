extends Control

## 英雄选择画面：三张职业卡片（士兵/法师/弓箭手）悬停高亮、点击选中，确认后进入战局
## 视觉资源全部来自场景预设：脚本只在预设样式资源间切换，不生成/赋值任何图片

## 职业 → 卡片容器节点名（与 game_manager.hero_property 键序、卡片文案一致）
const CARD_BY_HERO := {
	"soldier": "HeroCard",
	"mage": "HeroCard2",
	"archer": "HeroCard3",
}
## 高亮绿（与场景绿边框 StyleBoxFlat_green 的 border_color 同色）
const HIGHLIGHT_COLOR := Color(0, 1, 0, 1)
## 名称默认色（白）
const NAME_COLOR_DEFAULT := Color(1, 1, 1, 1)

## 选中/悬停高亮的绿边框样式（场景预设 sub-resource，与黑框同几何参数）
@export var style_box_green: StyleBoxFlat

## 当前选中职业（空串 = 未选中）
var selected_hero_id := ""
## 切换锁：防止等待预加载期间重复点击触发多次场景切换
var _is_switching := false

## 黑框样式：_ready 时从卡片 Panel 上取三卡共享的既有场景预设资源（同一实例）
var _black_box: StyleBoxFlat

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

func _on_confirm_pressed() -> void:
	if _is_switching:
		return
	_is_switching = true
	## 未选中（回归测试直调本入口）时沿用 Current 默认职业，不覆盖为空串；
	## 确认流程本身不因未选中被拦截（门控仅由按钮禁用态承担）
	var hero_id := selected_hero_id if not selected_hero_id.is_empty() else Current.selected_hero
	Current.selected_hero = hero_id
	print("选定英雄： " + hero_id)
	## 遥测:run 生命周期起点(英雄确认进入战局)
	EventBus.event_emit("run_start", [hero_id])
	## 即时反馈：禁用按钮并显示加载状态（等待预加载期间无响应的问题由此消除）
	var confirm_button: Button = $confirm_button
	confirm_button.disabled = true
	confirm_button.text = tr("加载中...")
	## 马赛克帘子转场：铺帘 → 骰子加载 → 等战局就绪(stage_start) → 拉帘进入战局
	await SceneTransition.transition_to(&"main", &"stage_start")
