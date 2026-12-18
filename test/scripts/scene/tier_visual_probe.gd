extends Node2D
## tier 四族色同屏视觉校验探针（new-elite-boss-slime-appearance task 5.2）
## 用法: godot --path . res://test/scripts/scene/tier_visual_probe.tscn
## （需渲染窗口，勿加 --headless；截图落盘 test/scripts/scene/out/）
##
## 截图1 tier_visual_four_colors.png：每族色一行 [普通 | 精英 | BOSS]（4× 相机，同 main.tscn）
## 截图2 tier_visual_grid_layout.png：真实棋盘间距（16px 格）同屏——
##        蓝色 普通|精英|BOSS 相邻（同色门槛判定场景）+ 混色行（黄精英/绿普通/红BOSS）
## 行为断言：tier 实体 is_high_light=false（无描边）。
## 体型观感（design D5 tier scale）由人工依截图确认。

const OUT_DIR := "res://test/scripts/scene/out"

var _results: Array = []

func _check(step: String, ok: bool, detail: String = "") -> void:
	_results.append("%s %s — %s" % ["PASS:" if ok else "FAIL:", step, detail])

func _ready() -> void:
	await get_tree().process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	## 黑底衬托（贴图边缘清晰）
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.08, 0.1)
	bg.size = Vector2(600, 400)
	add_child(bg)
	## 与 main.tscn 同款 4× 相机（viewport 1280×720 → 世界可视 320×180）
	var camera := Camera2D.new()
	camera.zoom = Vector2(4, 4)
	camera.position = Vector2(110, 100)
	camera.enabled = true
	add_child(camera)

	## ---- 截图1：每族色一行 普通|精英|BOSS ----
	var row_root := Node2D.new()
	row_root.name = "RowLayout"
	add_child(row_root)
	var row := 0
	for scene_name in ["slime_small", "slime_small_red", "slime_small_blue", "slime_small_yellow"]:
		var row_label := Label.new()
		row_label.text = scene_name.trim_prefix("slime_small") + " :"
		row_label.position = Vector2(18, 42 + row * 35)
		row_label.add_theme_font_size_override("font_size", 4)
		row_root.add_child(row_label)
		var col := 0
		for tier in [["normal", false, false], ["elite", true, false], ["boss", false, true]]:
			var slime: Slime = SceneManager.create_scene(scene_name)
			slime.position = Vector2(70 + col * 45, 50 + row * 35)
			row_root.add_child(slime)
			if tier[1]:
				slime.is_elite = true
			if tier[2]:
				slime.is_boss = true
			if tier[1] or tier[2]:
				var high_light: Variant = slime.animated_sprite_2d.material.get_shader_parameter("is_high_light")
				_check("%s %s 无描边高亮" % [scene_name.trim_prefix("slime_small"), tier[0]],
					high_light == false, "is_high_light=%s" % high_light)
			col += 1
		row += 1
	## 等几帧 idle 后截图
	await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var shot_path := ProjectSettings.globalize_path(OUT_DIR + "/tier_visual_four_colors.png")
	img.save_png(shot_path)
	_check("截图落盘", FileAccess.file_exists(OUT_DIR + "/tier_visual_four_colors.png"), shot_path)

	## ---- 截图2：真实棋盘间距（16px 格）同屏 ----
	row_root.visible = false
	var grid_root := Node2D.new()
	grid_root.name = "GridLayout"
	add_child(grid_root)
	var origin := Vector2(56, 60)
	## 画 5×3 格线（16px 格）
	for gx in 5:
		for gy in 3:
			var cell_rect := ReferenceRect.new()
			cell_rect.position = origin + Vector2(gx * 16, gy * 16)
			cell_rect.size = Vector2(16, 16)
			cell_rect.border_color = Color(0.3, 0.35, 0.4, 0.8)
			cell_rect.editor_only = false
			grid_root.add_child(cell_rect)
	## 第一行：蓝色 普通|精英|BOSS 相邻（同色门槛判定场景）
	## 第二行：混色（黄精英 | 绿普通 | 红BOSS）
	var placements := [
		["slime_small_blue", false, false, 0, 0], ["slime_small_blue", true, false, 1, 0],
		["slime_small_blue", false, true, 2, 0],
		["slime_small_yellow", true, false, 0, 1], ["slime_small", false, false, 1, 1],
		["slime_small_red", false, true, 2, 1],
	]
	for p in placements:
		var slime: Slime = SceneManager.create_scene(p[0])
		slime.position = origin + Vector2(p[3] * 16 + 8, p[4] * 16 + 8)
		grid_root.add_child(slime)
		if p[1]:
			slime.is_elite = true
		if p[2]:
			slime.is_boss = true
	await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	var img2 := get_viewport().get_texture().get_image()
	var shot_path2 := ProjectSettings.globalize_path(OUT_DIR + "/tier_visual_grid_layout.png")
	img2.save_png(shot_path2)
	_check("棋盘间距截图落盘", FileAccess.file_exists(OUT_DIR + "/tier_visual_grid_layout.png"), shot_path2)

	print("\n========== tier_visual_probe ==========")
	var fail_count := 0
	for r in _results:
		print("  %s" % r)
		if r.begins_with("FAIL:"):
			fail_count += 1
	print("=======================================\n")
	var result_file := FileAccess.open(OUT_DIR + "/tier_visual_probe_result.txt", FileAccess.WRITE)
	if result_file != null:
		for r in _results:
			result_file.store_line(r)
		result_file.close()
	get_tree().quit(0 if fail_count == 0 else 1)
