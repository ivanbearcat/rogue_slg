extends Node

## 选人界面交互探针（无头）：悬停高亮/点击选中/确认门控/占位职业全链路
## 用法: godot --headless --path . res://test/scripts/scene/hero_select_interaction_probe.tscn
## 覆盖 openspec/changes/hero-select-3-classes 任务 4.2②③④ 与 4.3 的可无头化部分

var _failed := false

func _ready() -> void:
	## 挂具自保（同 scene_flow_test）：change_scene 会释放原生 current_scene，
	## 摘掉 current_scene 职责让驱动节点由 root 直接持有，协程不被随场景释放
	get_tree().current_scene = null
	_run()

func _fail(msg: String) -> void:
	print("[SELECT-PROBE] ❌ ", msg)
	_failed = true

func _check(cond: bool, msg: String) -> void:
	if not cond:
		_fail(msg)

func _left_press() -> InputEventMouseButton:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	return ev

func _right_press() -> InputEventMouseButton:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_RIGHT
	ev.pressed = true
	return ev

func _run() -> void:
	print("[SELECT-PROBE] === 选人交互探针开始 ===")
	SceneManager.change_scene(&"hero_select")
	await get_tree().create_timer(1.0).timeout
	var hs := SceneManager.current_scene
	if hs == null or hs.name != &"HeroSelect":
		_fail("未进入选人场景")
		return _finish()
	var panels := {
		"soldier": hs.get_node("CenterContainer/HeroCard/Panel"),
		"mage": hs.get_node("CenterContainer/HeroCard2/Panel"),
		"archer": hs.get_node("CenterContainer/HeroCard3/Panel"),
	}
	var name_labels := {
		"soldier": hs.get_node("CenterContainer/HeroCard/hero_name"),
		"mage": hs.get_node("CenterContainer/HeroCard2/hero_name"),
		"archer": hs.get_node("CenterContainer/HeroCard3/hero_name"),
	}
	var black: StyleBoxFlat = panels["soldier"].get_theme_stylebox("panel")
	var green: StyleBoxFlat = hs.style_box_green
	var confirm_button: Button = hs.get_node("confirm_button")
	## ① 初始态：hero_icon 均 Ignore、三卡黑框、确认按钮禁用
	for id: String in panels:
		var icon: TextureRect = panels[id].get_node("hero_icon")
		_check(icon.mouse_filter == Control.MOUSE_FILTER_IGNORE, "%s 卡 hero_icon 未预设 Ignore" % id)
		_check(panels[id].get_theme_stylebox("panel") == black, "初始 %s 卡不是黑框" % id)
	_check(confirm_button.disabled == true, "初始确认按钮未禁用")
	if _failed: return _finish()
	print("[SELECT-PROBE] ✅ ① 初始三卡黑框、确认按钮禁用、hero_icon 均 Ignore")
	## ② 悬停：未选卡进入变绿，移开回黑
	panels["mage"].mouse_entered.emit()
	_check(panels["mage"].get_theme_stylebox("panel") == green, "悬停 mage 卡未变绿")
	panels["mage"].mouse_exited.emit()
	_check(panels["mage"].get_theme_stylebox("panel") == black, "移开未选 mage 卡未回黑")
	if _failed: return _finish()
	print("[SELECT-PROBE] ✅ ② 悬停变绿/移开回黑")
	## ③ 点击选中 soldier：绿框+绿名+确认启用；已选卡移开不回退
	panels["soldier"].gui_input.emit(_left_press())
	_check(hs.selected_hero_id == "soldier", "选中态未记录 soldier")
	_check(panels["soldier"].get_theme_stylebox("panel") == green, "soldier 卡未变绿")
	_check(name_labels["soldier"].self_modulate == hs.HIGHLIGHT_COLOR, "选中卡名称未变绿")
	_check(name_labels["mage"].self_modulate == hs.NAME_COLOR_DEFAULT \
	and name_labels["archer"].self_modulate == hs.NAME_COLOR_DEFAULT, "未选中卡名称应为默认色")
	_check(name_labels["soldier"].label_settings == name_labels["mage"].label_settings,
		"三个名称应仍共享同一 LabelSettings（排版共享，颜色逐卡）")
	_check(confirm_button.disabled == false, "选中后按钮仍禁用")
	panels["soldier"].mouse_exited.emit()
	_check(panels["soldier"].get_theme_stylebox("panel") == green, "已选卡移开回退了")
	if _failed: return _finish()
	print("[SELECT-PROBE] ✅ ③ 点击选中绿框绿名、按钮启用、已选卡移开不回退")
	## ③b 切换选中 mage：旧卡完全复原
	panels["mage"].gui_input.emit(_left_press())
	_check(hs.selected_hero_id == "mage", "切换后选中态不是 mage")
	_check(panels["soldier"].get_theme_stylebox("panel") == black, "旧卡未复原黑框")
	_check(name_labels["soldier"].self_modulate == hs.NAME_COLOR_DEFAULT, "旧卡名称未恢复默认色")
	_check(name_labels["mage"].self_modulate == hs.HIGHLIGHT_COLOR, "新卡名称未变绿")
	_check(panels["mage"].get_theme_stylebox("panel") == green, "新卡未变绿")
	## ③c 重复点击已选卡无变化（无反选）
	panels["mage"].gui_input.emit(_left_press())
	_check(hs.selected_hero_id == "mage", "重复点击改变了选中态")
	_check(panels["mage"].get_theme_stylebox("panel") == green, "重复点击改变了视觉")
	if _failed: return _finish()
	print("[SELECT-PROBE] ✅ ③b/③c 切换选中旧卡完全复原、重复点击已选卡无变化")
	## ④ BOSS 行（boss-select-row task 6.1）：默认选中首格、空占位格不可交互、
	## 悬停/点击/切换、tooltip 显示与隐藏
	var boss_panel: PanelContainer = hs.get_node("BossRow/BossCell/Panel")
	var boss_reserved1: PanelContainer = hs.get_node("BossRow/BossCellReserved1/Panel")
	var boss_reserved2: PanelContainer = hs.get_node("BossRow/BossCellReserved2/Panel")
	var boss_name_label: Label = hs.get_node("BossRow/BossCell/boss_name")
	var boss_icon: TextureRect = boss_panel.get_node("boss_icon")
	_check(hs.selected_boss_id == "chaos_king", "BOSS 行默认未选中首格")
	_check(boss_panel.get_theme_stylebox("panel") == green, "BOSS 首格默认未绿框")
	_check(boss_name_label.self_modulate == hs.HIGHLIGHT_COLOR, "BOSS 首格名称未着色")
	_check(boss_icon.texture is AtlasTexture, "BOSS 图标不是场景预设 AtlasTexture")
	var boss_atlas: AtlasTexture = boss_icon.texture
	_check(boss_atlas != null and boss_atlas.region == Rect2(0, 0, 32, 32), "BOSS 图标区域不是首帧切片")
	_check(boss_atlas != null and String(boss_atlas.atlas.resource_path).ends_with("chaos_boss_Slime.png"),
		"BOSS 图标未指向 chaos_boss_Slime 表")
	_check(boss_reserved1.get_theme_stylebox("panel") == black, "占位格 1 不是黑框")
	_check(boss_reserved2.get_theme_stylebox("panel") == black, "占位格 2 不是黑框")
	_check(boss_reserved1.get_node("boss_icon").texture == null, "占位格 1 有图标")
	_check(boss_reserved2.get_node("boss_icon").texture == null, "占位格 2 有图标")
	_check(hs.get_node_or_null("BossRow/BossCellReserved1/boss_name") == null, "占位格 1 有名称标签")
	_check(hs.get_node_or_null("BossRow/BossCellReserved2/boss_name") == null, "占位格 2 有名称标签")
	if _failed: return _finish()
	print("[SELECT-PROBE] ✅ ④a BOSS 首格默认选中态、图标首帧切片、空占位格黑框无图标无名称")
	## ④b 空占位格不可交互且无 tooltip（信号直发无任何响应）
	_check(not TooltipManager._tooltip_data.has(boss_reserved1), "占位格 1 绑定了 tooltip")
	_check(not TooltipManager._tooltip_data.has(boss_reserved2), "占位格 2 绑定了 tooltip")
	boss_reserved1.mouse_entered.emit()
	_check(boss_reserved1.get_theme_stylebox("panel") == black, "占位格 1 悬停产生了视觉变化")
	boss_reserved1.gui_input.emit(_left_press())
	_check(hs.selected_boss_id == "chaos_king", "占位格 1 点击改变了选中态")
	boss_reserved2.mouse_entered.emit()
	boss_reserved2.gui_input.emit(_left_press())
	_check(hs.selected_boss_id == "chaos_king", "占位格 2 点击改变了选中态")
	if _failed: return _finish()
	print("[SELECT-PROBE] ✅ ④b 空占位格不可交互且无 tooltip")
	## ④c BOSS 格 tooltip：已绑定、悬停显示、内容结构、移出隐藏。
	## 语言口径固定 zh_CN（探针不依赖 settings.cfg 的语言残留）
	TranslationServer.set_locale("zh_CN")
	_check(TooltipManager._tooltip_data.has(boss_panel), "BOSS 格未绑定 tooltip")
	boss_panel.mouse_entered.emit()
	_check(TooltipManager._popup.visible, "BOSS 格悬停未显示弹窗")
	var tip_text: String = TooltipManager._rich_label.text
	_check(tip_text.contains("混沌之王"), "BOSS tooltip 缺名称行")
	_check(tip_text.contains("弱点：") and tip_text.contains("同顺"), "BOSS tooltip 缺弱点句")
	_check(tip_text.contains("达成时本次攻击得分 ×2，并驱散 BOSS 的诅咒"), "BOSS tooltip 缺达成说明行")
	_check(tip_text.contains("攻击削弱"), "BOSS tooltip 缺固定诅咒行")
	_check(tip_text.contains("混沌变换"), "BOSS tooltip 缺常驻能力行")
	boss_panel.mouse_exited.emit()
	_check(not TooltipManager._popup.visible, "BOSS 格移出未隐藏弹窗")
	if _failed: return _finish()
	print("[SELECT-PROBE] ✅ ④c BOSS 格 tooltip 显示/内容/移出隐藏")
	## ④c2 语言热切后再次悬停取实时值（task 5.3 验证）
	TranslationServer.set_locale("en")
	boss_panel.mouse_entered.emit()
	var tip_en: String = TooltipManager._rich_label.text
	_check(tip_en.contains("Chaos King") and tip_en.contains("Weakness"), "语言热切后 BOSS tooltip 未取实时语言")
	_check(tip_en.contains("Attack Weaken") and tip_en.contains("Chaos Shift"), "语言热切后诅咒/能力行未取实时语言")
	boss_panel.mouse_exited.emit()
	TranslationServer.set_locale("zh_CN")
	if _failed: return _finish()
	print("[SELECT-PROBE] ✅ ④c2 语言热切后悬停取实时语言")
	## ④d 悬停变绿/移开回黑（未选中态分支）：借清空选中态模拟未选中格；
	## 再点击走完整选中路径复原
	hs.selected_boss_id = ""
	boss_panel.mouse_entered.emit()
	_check(boss_panel.get_theme_stylebox("panel") == green, "未选中 BOSS 格悬停未变绿")
	boss_panel.mouse_exited.emit()
	_check(boss_panel.get_theme_stylebox("panel") == black, "未选中 BOSS 格移开未回黑")
	boss_panel.gui_input.emit(_left_press())
	_check(hs.selected_boss_id == "chaos_king", "点击未恢复选中态")
	_check(boss_panel.get_theme_stylebox("panel") == green, "重新选中后未变绿")
	_check(boss_name_label.self_modulate == hs.HIGHLIGHT_COLOR, "重新选中后名称未着色")
	boss_panel.gui_input.emit(_left_press())
	_check(hs.selected_boss_id == "chaos_king", "重复点击已选 BOSS 格产生了反选")
	if _failed: return _finish()
	print("[SELECT-PROBE] ✅ ④d BOSS 格悬停变绿/移开回黑、点击选中与无反选")
	## ④e 英雄卡 tooltip（task 5.2）：士兵卡三技能名与移动力，法师/弓手卡占位行
	var soldier_tip_panel: PanelContainer = panels["soldier"]
	soldier_tip_panel.mouse_entered.emit()
	var soldier_tip: String = TooltipManager._rich_label.text
	_check(soldier_tip.contains("士兵"), "士兵卡 tooltip 缺职业名")
	_check(soldier_tip.contains("移动力：3 格"), "士兵卡 tooltip 缺移动力行")
	_check(soldier_tip.contains("横斩") and soldier_tip.contains("旋风斩") \
		and soldier_tip.contains("嘲讽"), "士兵卡 tooltip 缺三技能行")
	soldier_tip_panel.mouse_exited.emit()
	for pid: String in ["mage", "archer"]:
		panels[pid].mouse_entered.emit()
		var tip2: String = TooltipManager._rich_label.text
		_check(tip2.contains("技能待实装"), "%s 卡 tooltip 缺占位行" % pid)
		_check(tip2.contains("移动力：2 格"), "%s 卡 tooltip 缺移动力行" % pid)
		panels[pid].mouse_exited.emit()
	if _failed: return _finish()
	print("[SELECT-PROBE] ✅ ④e 英雄卡 tooltip：士兵三技能、法师/弓手占位行与移动力")
	## ⑤ 确认进入战局（mage 全链路）；转场期间重复点击被切换锁忽略
	hs._on_confirm_pressed()
	hs._on_confirm_pressed()
	await get_tree().create_timer(12.0).timeout
	var battle := SceneManager.current_scene
	if battle == null or battle.name != &"game_manager":
		_fail("确认后未进入战局")
		return _finish()
	_check(Current.selected_hero == "mage", "Current.selected_hero 不是 mage")
	## BOSS 选择确认写入（boss-select-row task 6.1）：默认首格随确认写入
	_check(Current.selected_boss == "chaos_king", "Current.selected_boss 不是 chaos_king")
	var heros: Array = battle.get_node("heros").get_children()
	_check(heros.size() > 0 and heros[0].hero_name == "mage", "战局未按 mage 生成英雄")
	_check(Current.game_manager == battle, "Current.game_manager 未注册")
	var skills_root: Node = battle.get_node_or_null("hero_skill/skills_root")
	_check(skills_root != null, "mage 技能 UI 场景未挂载")
	if skills_root != null:
		for p: String in ["HBoxContainer/VBoxContainer/skill_1", "HBoxContainer/VBoxContainer2/skill_2", "HBoxContainer/VBoxContainer3/skill_3"]:
			_check(skills_root.get_node_or_null(p) != null, "技能槽缺失: " + p)
	if _failed: return _finish()
	print("[SELECT-PROBE] ✅ ④ 确认法师进入战局：技能 UI 挂载、三技能槽存在、切换锁防重复确认")
	## ⑤ 职业图标：hero_property["mage"]["class_icon"] 已加载
	var icon_path: String = battle.hero_property["mage"]["class_icon"]
	_check(battle.class_icon.texture != null, "底部职业图标未加载")
	_check(battle.class_icon.texture.resource_path == icon_path, "职业图标纹理与 class_icon 键不一致")
	print("[SELECT-PROBE] ✅ ⑤ 职业图标已加载: ", icon_path)
	## ⑥ 占位技能状态：进入 skill_1 无范围无攻击（skill_num 不被设置），右键回 move
	var hero: Hero = heros[0]
	var skill_ui_1: MarginContainer = skills_root.get_node("HBoxContainer/VBoxContainer/skill_1")
	Current.clicked_hero = hero
	## 模拟鼠标悬停在技能图标上（共用 UI 的左键进技能分支要求 is_enterd）
	skill_ui_1.is_enterd = true
	skill_ui_1._input(_left_press())
	_check(hero.hero_state_machine.state.name == &"skill_1", "点击技能图标未进入 skill_1 状态")
	_check(Current.skill_num == "", "占位状态不应设置 Current.skill_num")
	skill_ui_1._input(_right_press())
	_check(hero.hero_state_machine.state.name == &"move", "右键取消未返回 move")
	## 回合复位事件不报错且复位状态
	hero.hero_state_machine.transition_to("skill_2")
	EventBus.event_emit("reset_all_hero_skills")
	_check(hero.hero_state_machine.state.name in [&"idle", &"move"], "回合复位未回到常规状态")
	if _failed: return _finish()
	print("[SELECT-PROBE] ✅ ⑥ 占位技能：无 skill_num/无范围攻击、右键回 move、复位正常")
	print("[SELECT-PROBE] === 探针全部通过 ===")
	_finish()

func _finish() -> void:
	get_tree().quit(1 if _failed else 0)
