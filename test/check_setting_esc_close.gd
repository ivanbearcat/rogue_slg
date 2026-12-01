extends SceneTree

## 设置面板 ESC 关闭守护检查（splash + main 共存回归）。
## 对应 specs/setting-ui/spec.md 的各 scenario：
## ① splash：点"设置"打开面板 → 注入物理 ESC 码 → 面板隐藏且 EventBus 'setting_ui'/'hide' 发出
## ② splash：点右上角 X → 面板隐藏且 hide 事件发出（统一事件出口）
## ③ splash：面板不可见时注入 ESC → 无任何状态变化（无 hide 事件、面板保持隐藏、树未暂停）
## ④ main：未暂停且面板可见 → ESC 关面板且 get_tree().paused 保持 false（pause_ui 现有关闭路径）
## ⑤ main：已暂停（暂停菜单开、面板可见）→ ESC 关面板且保持 paused
## 运行（Godot 4.7 headless）：
##   Godot_v4.7-stable_win64_console.exe --headless --path <项目> --script res://test/check_setting_esc_close.gd
## 输出 RESULT: PASS 视为通过。

var fails: PackedStringArray = []
var hide_events := 0  ## 监听窗口内 EventBus 'setting_ui'/'hide' 事件计数

func _initialize() -> void:
	await _run()

func _run() -> void:
	await process_frame
	await process_frame

	var bus: Node = root.get_node_or_null("/root/EventBus")
	if bus == null:
		print("FATAL: 无 EventBus")
		quit(1)
		return
	bus.subscribe('setting_ui', _on_evt)

	## —— splash 场景：ESC 自关 + X 按钮统一出口 + 隐藏态 ESC 无副作用 ——
	var splash: Node = (load("res://scenes/splash.tscn") as PackedScene).instantiate()
	root.add_child(splash)
	await process_frame

	var setting: CanvasLayer = splash.get_node("setting_ui")
	_check("splash: setting_ui 初始隐藏", is_instance_valid(setting) and not setting.visible)

	# 模拟点"设置"（真实按钮路径：splash_menu → EventBus 'setting_ui'/'show'）
	var settings_btn: TextureButton = splash.get_node("ButtonColumn/settings_button")
	hide_events = 0
	settings_btn.pressed.emit()
	await process_frame
	_check("splash: 点设置后面板显示", setting.visible)

	# ① 面板可见时注入物理 ESC 码：面板隐藏 + hide 事件恰好发出 1 次
	_inject_esc_press()
	await process_frame
	await process_frame
	_check("splash: ESC 关闭面板", not setting.visible)
	_check("splash: ESC 关闭发出 'setting_ui'/'hide' 事件", hide_events == 1)

	# ③ 面板不可见时注入 ESC：无任何状态变化
	hide_events = 0
	_inject_esc_press()
	await process_frame
	await process_frame
	_check("splash: 面板隐藏时 ESC 不发 hide 事件", hide_events == 0)
	_check("splash: 面板保持隐藏", not setting.visible)
	_check("splash: 树未被误暂停", not paused)

	# ② X 按钮统一事件出口：重开面板 → 点右上角 X → 面板隐藏 + hide 事件恰好 1 次
	hide_events = 0
	bus.event_emit('setting_ui', ['show'])
	await process_frame
	_check("splash: 重新打开面板", setting.visible)
	var close_btn: TextureButton = setting.get_node("NinePatchRect/TextureButton")
	close_btn.pressed.emit()
	await process_frame
	_check("splash: X 按钮关闭面板", not setting.visible)
	_check("splash: X 关闭发出 'setting_ui'/'hide' 事件", hide_events == 1)

	splash.free()
	await process_frame

	## —— main 场景共存回归 ——
	var main_scene: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main_scene)
	await process_frame
	await process_frame
	paused = false  # 基线：未暂停

	var m_setting: CanvasLayer = main_scene.get_node("setting_ui")
	var p_ui: CanvasLayer = main_scene.get_node("pause_ui")
	_check("main: setting_ui 初始隐藏", not m_setting.visible)

	# ④ 未暂停 + 面板可见 → ESC 关面板且不进暂停
	hide_events = 0
	bus.event_emit('setting_ui', ['show'])
	await process_frame
	_check("main: 面板显示", m_setting.visible)
	_inject_esc_press()
	await process_frame
	await process_frame
	_check("main: 未暂停时 ESC 关闭面板", not m_setting.visible)
	_check("main: 未暂停时 ESC 不进暂停（paused 保持 false）", not paused)
	_check("main: ESC 关闭发出 'setting_ui'/'hide' 事件", hide_events >= 1)

	# ⑤ 已暂停 + 面板可见 → ESC 关面板且保持 paused（真实路径：暂停菜单开 → 设置）
	hide_events = 0
	p_ui.show()
	paused = true
	bus.event_emit('setting_ui', ['show'])
	await process_frame
	_check("main: 进入暂停（菜单可见且树 paused）", p_ui.visible and paused)
	_check("main: 暂停下面板显示", m_setting.visible)
	_inject_esc_press()
	await process_frame
	await process_frame
	_check("main: 暂停态 ESC 关闭面板", not m_setting.visible)
	_check("main: 暂停态 ESC 保持 paused", paused)
	_check("main: 暂停态 ESC 发出 'setting_ui'/'hide' 事件", hide_events >= 1)

	# 收尾
	p_ui.hide()
	paused = false

	for f in fails:
		print("✗ ", f)
	print("RESULT: ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)

## 注入一次物理 ESC 码按压（与 project.godot esc action 一致：physical_keycode=KEY_ESCAPE）
func _inject_esc_press() -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = KEY_ESCAPE
	ev.pressed = true
	Input.parse_input_event(ev)

## EventBus 'setting_ui' 事件监听（负载只有一个 ops 字符串，见 event_bus.gd event_emit）
func _on_evt(ops: String) -> void:
	if ops == 'hide':
		hide_events += 1

func _check(label: String, ok: bool) -> void:
	if ok:
		print("✓ ", label)
	else:
		fails.append(label)
