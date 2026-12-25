extends Node2D
## tier 独立形象冒烟自检（headless）：new-elite-boss-slime-appearance tasks 1.1/2.1/2.2/2.3
## 用法: godot --headless --path . res://test/scripts/scene/tier_visual_smoke_test.tscn
##
## 覆盖：
##   1.1  8 张 tier 精灵表（elite_Slime*/chaos_boss_Slime* × 四族色）可加载且尺寸 480×32
##   2.1  运行时 SpriteFrames（"elite_red"/"boss_blue" 键）：帧数（idle 6 / die 5）、
##        动画名（idle/die，无 roll）、速度/循环、族色贴图、切帧矩形与 .tscn 一致
##   2.2a 实例化→赋标志→入树（读档路径时序）：setter 未就绪只存标志、入树后即新形象
##   2.2b 已入树实例直接赋标志：即时换装（含 scale）
##   2.2c 普通史莱姆外观不变（场景默认贴图与 scale 0.6）
##   2.3  击杀精英与 BOSS：die 动画完整播放、FRAME_SFX 死亡音效触发、离场切曲回调
## 结果同步落盘 test/scripts/scene/out/tier_visual_smoke_result.txt

const OUT_DIR := "res://test/scripts/scene/out"
## die 五帧 @5fps = 1.0s，等待上限留足余量
const DIE_WAIT_LIMIT_SEC := 6.0

var _results: Array = []

class MockGameManager extends Node2D:
	var grid_size := Vector2(16, 16)
	var start_pos := Vector2.ZERO
	var leaving_calls := 0
	func add_exp(_amount: int) -> void:
		pass
	func reset_astar_solid() -> void:
		pass
	func on_elite_or_boss_leaving() -> void:
		leaving_calls += 1

func _check(step: String, ok: bool, detail: String = "") -> void:
	_results.append("%s %s — %s" % ["PASS:" if ok else "FAIL:", step, detail])

func _ready() -> void:
	await get_tree().process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	await _run_all()
	print("\n========== tier_visual_smoke_test ==========")
	var fail_count := 0
	for r in _results:
		print("  %s" % r)
		if r.begins_with("FAIL:"):
			fail_count += 1
	print("============================================\n")
	var result_file := FileAccess.open(OUT_DIR + "/tier_visual_smoke_result.txt", FileAccess.WRITE)
	if result_file != null:
		for r in _results:
			result_file.store_line(r)
		result_file.close()
	get_tree().quit(0 if fail_count == 0 else 1)

## ---------- 场景 ----------

func _run_all() -> void:
	## 挂 mock 战局（slime 动画结束回调用），结束恢复测试前引用
	var prev_gm = Current.game_manager
	var prev_hero = Current.hero
	var mock_gm := MockGameManager.new()
	add_child(mock_gm)
	Current.game_manager = mock_gm
	Current.hero = Hero.new()
	await _scenario_sheets_loadable()
	await _scenario_runtime_frames()
	await _scenario_flag_before_tree()
	await _scenario_flag_after_tree_and_normal()
	await _scenario_die_and_sfx(mock_gm)
	Current.game_manager = prev_gm
	Current.hero = prev_hero

## 1.1：8 张 tier 表可加载且 480×32
func _scenario_sheets_loadable() -> void:
	for prefix in ["elite_Slime", "chaos_boss_Slime"]:
		for suffix in ["", "_red", "_blue", "_yellow"]:
			var path := "res://images/character/%s%s.png" % [prefix, suffix]
			var tex: Texture2D = load(path)
			var ok := tex != null and tex.get_width() == 480 and tex.get_height() == 32
			_check("表可加载 %s" % path.get_file(), ok,
				"size=%s×%s" % [tex.get_width() if tex else -1, tex.get_height() if tex else -1])

## 2.1：运行时 SpriteFrames 帧数/动画名/族色贴图/切帧矩形（临时代码取 elite_red / boss_blue 键）
func _scenario_runtime_frames() -> void:
	var slime_script := load("res://scripts/slime_small.gd")
	for key in [["elite", "red", "elite_Slime_red"], ["boss", "blue", "chaos_boss_Slime_blue"]]:
		var tier: String = key[0]
		var color: String = key[1]
		var sheet_file: String = key[2]
		var frames: SpriteFrames = slime_script._get_tier_frames(tier, color)
		if frames == null:
			_check("%s_%s SpriteFrames 构建" % [tier, color], false, "返回 null")
			continue
		_check("%s_%s 动画名 idle/die" % [tier, color],
			frames.has_animation("idle") and frames.has_animation("die"),
			"anims=%s" % str(frames.get_animation_names()))
		_check("%s_%s 无 roll 动画（D1：新形象不做 roll）" % [tier, color], not frames.has_animation("roll"), "")
		_check("%s_%s 帧数 idle=6 die=5" % [tier, color],
			frames.get_frame_count("idle") == 6 and frames.get_frame_count("die") == 5,
			"idle=%d die=%d" % [frames.get_frame_count("idle"), frames.get_frame_count("die")])
		_check("%s_%s 速度/循环 idle 5fps 循环 die 5fps 单次" % [tier, color],
			frames.get_animation_speed("idle") == 5.0 and frames.get_animation_loop("idle")
			and frames.get_animation_speed("die") == 5.0 and not frames.get_animation_loop("die"), "")
		## 族色贴图：每帧 AtlasTexture 指向对应表
		var sheet_path := "res://images/character/%s.png" % sheet_file
		var atlas_ok := true
		for anim in ["idle", "die"]:
			for i in frames.get_frame_count(anim):
				var atlas: AtlasTexture = frames.get_frame_texture(anim, i)
				atlas_ok = atlas_ok and atlas != null \
					and atlas.atlas != null and atlas.atlas.resource_path == sheet_path
		_check("%s_%s 族色贴图=%s" % [tier, color, sheet_file], atlas_ok, "")
		## 切帧矩形：idle x=0..160 六帧、die x=288..416 五帧，32×32
		var region_ok := true
		for i in 6:
			var atlas: AtlasTexture = frames.get_frame_texture("idle", i)
			region_ok = region_ok and atlas.region == Rect2(32 * i, 0, 32, 32)
		for i in 5:
			var atlas: AtlasTexture = frames.get_frame_texture("die", i)
			region_ok = region_ok and atlas.region == Rect2(288 + 32 * i, 0, 32, 32)
		_check("%s_%s 切帧矩形与 .tscn 一致" % [tier, color], region_ok, "")
	## 懒建缓存：同键二次调用返回同一实例
	var first: SpriteFrames = slime_script._get_tier_frames("elite", "red")
	var second: SpriteFrames = slime_script._get_tier_frames("elite", "red")
	_check("(tier,颜色) 缓存复用", first == second, "")

## 2.2a：实例化→赋标志→入树（读档重建路径时序：setter 时未就绪只存标志，_ready 兜底换装）
func _scenario_flag_before_tree() -> void:
	var slime: Slime = SceneManager.create_scene("slime_small_red")
	slime.is_elite = true
	## 对照组：同色普通实例（场景默认贴图）
	var plain: Slime = SceneManager.create_scene("slime_small_red")
	add_child(plain)
	add_child(slime)
	await get_tree().process_frame
	_check("读档时序：入树后即显示精英新形象",
		slime.animated_sprite_2d.sprite_frames != plain.animated_sprite_2d.sprite_frames, "")
	var idle_tex: AtlasTexture = slime.animated_sprite_2d.sprite_frames.get_frame_texture("idle", 0)
	_check("精英红贴图指向 elite_Slime_red",
		idle_tex != null and idle_tex.atlas.resource_path == "res://images/character/elite_Slime_red.png", "")
	_check("tier scale=0.7（design D5 预留）",
		slime.animated_sprite_2d.scale.is_equal_approx(Vector2(0.7, 0.7)),
		"scale=%s" % slime.animated_sprite_2d.scale)
	_check("对照组普通史莱姆 scale=0.6",
		plain.animated_sprite_2d.scale.is_equal_approx(Vector2(0.6, 0.6)), "")
	slime.queue_free()
	plain.queue_free()
	await get_tree().process_frame

## 2.2b/2.2c：已入树实例直接赋标志即时换装；普通史莱姆外观不变
func _scenario_flag_after_tree_and_normal() -> void:
	var slime: Slime = SceneManager.create_scene("slime_small_blue")
	add_child(slime)
	await get_tree().process_frame
	var plain: Slime = SceneManager.create_scene("slime_small_blue")
	add_child(plain)
	var default_frames = plain.animated_sprite_2d.sprite_frames
	## 普通史莱姆：场景默认贴图 + 场景 scale 0.6
	_check("普通史莱姆外观不变（默认贴图 + scale 0.6）",
		slime.animated_sprite_2d.sprite_frames == default_frames
		and slime.animated_sprite_2d.scale.is_equal_approx(Vector2(0.6, 0.6)), "")
	slime.is_boss = true
	_check("在树赋 BOSS 标志即时换装",
		slime.animated_sprite_2d.sprite_frames != default_frames
		and slime.animated_sprite_2d.animation == &"idle"
		and slime.animated_sprite_2d.is_playing(), "")
	var idle_tex: AtlasTexture = slime.animated_sprite_2d.sprite_frames.get_frame_texture("idle", 0)
	_check("BOSS 蓝贴图指向 chaos_boss_Slime_blue",
		idle_tex != null and idle_tex.atlas.resource_path == "res://images/character/chaos_boss_Slime_blue.png", "")
	_check("BOSS tier scale=0.8（design D5 预留）",
		slime.animated_sprite_2d.scale.is_equal_approx(Vector2(0.8, 0.8)),
		"scale=%s" % slime.animated_sprite_2d.scale)
	slime.queue_free()
	plain.queue_free()
	await get_tree().process_frame

## 2.3：击杀精英与 BOSS——die 完整播放、死亡音效触发（FRAME_SFX 按动画名）、离场切曲回调
func _scenario_die_and_sfx(mock_gm: MockGameManager) -> void:
	for key in [["elite", "slime_small_yellow", "精英"], ["boss", "slime_small_blue", "BOSS"]]:
		var tier: String = key[0]
		var scene_name: String = key[1]
		var label: String = key[2]
		var slime: Slime = SceneManager.create_scene(scene_name)
		add_child(slime)
		if tier == "elite":
			slime.is_elite = true
		else:
			slime.is_boss = true
		await get_tree().process_frame
		## GDScript lambda 按值捕获基本类型，用 Dictionary 承载完成标志
		var die_state := {"finished": false}
		slime.animated_sprite_2d.animation_finished.connect(
			func(): die_state["finished"] = true, CONNECT_ONE_SHOT)
		## 直接播 die 演击杀命中后的死亡动画管线（击杀判定本身在攻击管线，冒烟聚焦演出）
		slime.animated_sprite_2d.play("die")
		var waited := 0.0
		while not die_state["finished"] and waited < DIE_WAIT_LIMIT_SEC:
			await get_tree().create_timer(0.1).timeout
			waited += 0.1
		_check("%s die 动画完整播放" % label, die_state["finished"], "waited=%.1fs" % waited)
		## FRAME_SFX：die 帧号=用户标定帧1 → slime_die 音效（dedup 时间戳有记录即触发）
		var sfx_ms: Variant = AudioManager._sfx_last_played_ms.get("slime_die")
		_check("%s 死亡音效 slime_die 触发" % label, sfx_ms != null and AudioManager.SOUNDS.has("slime_die"), "")
		_check("%s 击杀离场切曲回调" % label, mock_gm.leaving_calls > 0,
			"calls=%d" % mock_gm.leaving_calls)
		await get_tree().process_frame
		await get_tree().process_frame
		_check("%s 击杀后实体释放" % label, not is_instance_valid(slime), "")
