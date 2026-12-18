extends Node2D
## 精英/BOSS 重掷豁免冒烟自检（headless）：new-elite-boss-slime-appearance tasks 4.1/4.2/4.3
## 用法: godot --headless --path . res://test/scripts/scene/reroll_exempt_smoke_test.tscn
##
## 覆盖（design D3 + specs 场景）：
##   4.1  slime_reroll 入口拒绝精英/BOSS：返回"未执行"，颜色（场景）、点数、形象不变
##   4.2a 重掷点数/重掷颜色作用于精英/BOSS：不进 _clicked_public_action（技能不消耗、按钮可用）
##   4.2b 重掷所有：精英/BOSS 被跳过（实体保持），其余史莱姆照常重掷、整体消耗一次
##   4.2c 史莱姆混沌：精英/BOSS 排除在重掷对象外（等待计数与实际执行数一致，不挂死）
##   4.3  重掷单体模式悬停分派：精英/BOSS 格无红框；普通史莱姆格有红框；swap 模式不豁免
## 结果同步落盘 test/scripts/scene/out/reroll_exempt_smoke_result.txt

const OUT_DIR := "res://test/scripts/scene/out"
## _roll_dice 单次时长约 1s，统一等待留余量
const ROLL_WAIT_SEC := 1.6

var _results: Array = []
## 真实 game_manager 脚本（挂到游离 Node2D 上，最小环境注入后调用真实入口）
var _gm: Node2D
## 注入容器：新生成的史莱姆落在树内（@onready 可解析）
var _enemys_tree: Node2D
## Current.all_enemy_array 读取源：gm 的结构子节点 "enemys"（游离，仅供 getter）
var _enemys_ghost: Node2D
## slime_reroll_finished 计数
var _reroll_finished_count := 0

func _check(step: String, ok: bool, detail: String = "") -> void:
	_results.append("%s %s — %s" % ["PASS:" if ok else "FAIL:", step, detail])

## 金币技能调用桥：挂 coin_skill_system 的假父级，slime_reroll 转发真实入口
class MockGameManagerBridge extends Node2D:
	var real_gm: Node2D
	var coin_skill_1: TextureButton
	var coin_skill_2: TextureButton
	var coin_skill_3: TextureButton
	var coin_skill_1_icon: TextureRect
	var coin_skill_2_icon: TextureRect
	var coin_skill_3_icon: TextureRect
	func slime_reroll(slime, only_roll_dice=0, only_roll_color=0):
		return real_gm.slime_reroll(slime, only_roll_dice, only_roll_color)

## 悬停 mock 格子（hover_tracker 按脚本成员访问 cursor/attack/target，与真实 grid 场景同构）
class MockGrid extends Node2D:
	var cursor: Sprite2D
	var attack: Sprite2D
	var target: Sprite2D

## 悬停 mock 父级（hover_tracker 依赖面：all_grid_dict / start_pos / grid_size / _removable_map_vec）
class MockHoverGameManager extends Node2D:
	var all_grid_dict: Dictionary = {}
	var start_pos := Vector2(-8, -8)
	var grid_size := Vector2(16, 16)
	var _removable_map_vec := Vector2(7, 7)

func _ready() -> void:
	await get_tree().process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	await _run_all()
	print("\n========== reroll_exempt_smoke_test ==========")
	var fail_count := 0
	for r in _results:
		print("  %s" % r)
		if r.begins_with("FAIL:"):
			fail_count += 1
	print("=============================================\n")
	var result_file := FileAccess.open(OUT_DIR + "/reroll_exempt_smoke_result.txt", FileAccess.WRITE)
	if result_file != null:
		for r in _results:
			result_file.store_line(r)
		result_file.close()
	get_tree().quit(0 if fail_count == 0 else 1)

## ---------- 环境装配 ----------

func _setup_game_manager() -> void:
	var gm_script := load("res://scripts/game_manager.gd")
	_gm = Node2D.new()
	_gm.set_script(gm_script)
	## 游离 gm（不入树，_ready 不跑）；注入最小环境供重掷执行体使用
	_enemys_tree = Node2D.new()  ## 树内容器：新史莱姆生成地
	add_child(_enemys_tree)
	_gm.enemys = _enemys_tree
	_enemys_ghost = Node2D.new()  ## gm 结构子节点：Current.all_enemy_array 读取源
	_enemys_ghost.name = "enemys"
	_gm.add_child(_enemys_ghost)
	_gm.turn_button = TextureButton.new()
	_gm.scale_wrapper3 = Control.new()
	_gm.grids = Node2D.new()  ## CursorManager._reset_grid 遍历面（测试内无格）
	Current.game_manager = _gm
	Current.hero = Hero.new()
	_gm.slime_reroll_finished.connect(func(): _reroll_finished_count += 1)

## in_ghost=true：挂到 Current.all_enemy_array 读取源（游离树，@onready 不解析，
## 注入 dice 桩供 dice_point getter 读取）；false：挂树内容器（完整实体）
func _spawn_slime(scene_name: String, grid_pos: Vector2, in_ghost: bool) -> Slime:
	var slime: Slime = SceneManager.create_scene(scene_name)
	slime.position = grid_pos
	if in_ghost:
		_enemys_ghost.add_child(slime)
		var dice_stub := AnimatedSprite2D.new()
		dice_stub.frame = 2
		slime.dice = dice_stub
	else:
		_enemys_tree.add_child(slime)
	return slime

func _setup_coin_skills() -> MockGameManagerBridge:
	var bridge := MockGameManagerBridge.new()
	bridge.real_gm = _gm
	for i in [1, 2, 3]:
		var btn := TextureButton.new()
		btn.name = "coin_skill_%d" % i
		var icon := TextureRect.new()
		bridge.add_child(btn)
		bridge.add_child(icon)
		bridge.set("coin_skill_%d" % i, btn)
		bridge.set("coin_skill_%d_icon" % i, icon)
	Current.coin_skill_array_dict = [
		{"coin_skill_id": "reroll_dice"},
		{"coin_skill_id": "reroll_color"},
		{"coin_skill_id": "reroll_all"},
	]
	Current.coin_skill_used = [false, false, false]
	add_child(bridge)
	var coin_system = load("res://scripts/coin_skill_system.gd").new()
	coin_system.name = "coin_skill_system"
	bridge.add_child(coin_system)
	return bridge

func _setup_hover() -> MockHoverGameManager:
	var hover_gm := MockHoverGameManager.new()
	add_child(hover_gm)
	## 悬停用格取第 6 行（cells (0..2, 6)），避开其他场景占用的 (0..2, 0) 幽灵格
	for cell in [Vector2(0, 6), Vector2(1, 6), Vector2(2, 6)]:
		var grid := MockGrid.new()
		var cursor := Sprite2D.new()
		grid.cursor = cursor
		grid.add_child(cursor)
		var attack := Sprite2D.new()
		attack.visible = false  ## 真实 grid 红框初始隐藏
		grid.attack = attack
		grid.add_child(attack)
		var target := Sprite2D.new()
		target.visible = false
		grid.target = target
		grid.add_child(target)
		hover_gm.all_grid_dict[cell] = grid
	var tracker = load("res://scripts/hover_tracker.gd").new()
	tracker.name = "hover_tracker"
	hover_gm.add_child(tracker)
	return hover_gm

## ---------- 场景 ----------

func _run_all() -> void:
	var prev_gm = Current.game_manager
	var prev_hero = Current.hero
	_setup_game_manager()
	var bridge := _setup_coin_skills()
	var hover_gm := _setup_hover()
	await _scenario_gate_rejects_tier()
	await _scenario_single_reroll_no_consume(bridge)
	await _scenario_reroll_all_skips_tier(bridge)
	await _scenario_chaos_skips_tier()
	await _scenario_hover_red_frame(hover_gm)
	Current.game_manager = prev_gm
	Current.hero = prev_hero
	Current.coin_skill_array_dict = []
	Current.coin_skill_used = []
	Current.within_grid_area = false
	Current.slime = null
	Current.mouse_status = "default"

## 4.1：入口拒绝精英/BOSS——返回 false，颜色/点数/形象不变
func _scenario_gate_rejects_tier() -> void:
	var elite := _spawn_slime("slime_small_red", Vector2(16, 16), false)
	elite.is_elite = true
	await get_tree().process_frame
	var elite_frames = elite.animated_sprite_2d.sprite_frames
	var elite_dice_frame: int = elite.dice.frame
	var executed: bool = _gm.slime_reroll(elite)
	_check("对精英调用 slime_reroll 返回未执行", executed == false, "return=%s" % executed)
	_check("精英颜色（场景）不变", elite.scene_file_path.ends_with("slime_small_red.tscn"), elite.scene_file_path)
	_check("精英点数不变", elite.dice.frame == elite_dice_frame, "frame=%d" % elite.dice.frame)
	_check("精英形象不变（tier 贴图未被动过）", elite.animated_sprite_2d.sprite_frames == elite_frames, "")
	_check("精英未被替换销毁", is_instance_valid(elite) and not elite.is_queued_for_deletion(), "")

	var boss := _spawn_slime("slime_small_blue", Vector2(48, 16), false)
	boss.is_boss = true
	await get_tree().process_frame
	var boss_frames = boss.animated_sprite_2d.sprite_frames
	var boss_dice_frame: int = boss.dice.frame
	executed = _gm.slime_reroll(boss)
	_check("对BOSS调用 slime_reroll 返回未执行", executed == false, "return=%s" % executed)
	_check("BOSS 颜色（场景）不变", boss.scene_file_path.ends_with("slime_small_blue.tscn"), boss.scene_file_path)
	_check("BOSS 点数不变", boss.dice.frame == boss_dice_frame, "frame=%d" % boss.dice.frame)
	_check("BOSS 形象不变", boss.animated_sprite_2d.sprite_frames == boss_frames, "")
	_check("BOSS 未被替换销毁", is_instance_valid(boss) and not boss.is_queued_for_deletion(), "")

## 4.2a：重掷点数/重掷颜色作用于精英/BOSS——技能不消耗、按钮仍可用
func _scenario_single_reroll_no_consume(bridge: MockGameManagerBridge) -> void:
	var elite := _spawn_slime("slime_small_yellow", Vector2(16, 48), false)
	elite.is_elite = true
	Current.slime = elite
	var system = bridge.get_node("coin_skill_system")
	system.reroll_dice_clicked()
	_check("重掷点数点击精英：技能不消耗（本关使用状态不变）",
		Current.coin_skill_used[0] == false, "used=%s" % str(Current.coin_skill_used))
	_check("重掷点数点击精英：按钮仍可用",
		bridge.coin_skill_1.disabled == false, "disabled=%s" % bridge.coin_skill_1.disabled)
	system.reroll_color_clicked()
	_check("重掷颜色点击精英：技能不消耗",
		Current.coin_skill_used[1] == false, "used=%s" % str(Current.coin_skill_used))
	_check("重掷颜色点击精英：按钮仍可用",
		bridge.coin_skill_2.disabled == false, "disabled=%s" % bridge.coin_skill_2.disabled)
	_check("精英重掷点击后仍存活", is_instance_valid(elite) and not elite.is_queued_for_deletion(), "")

	## 对照：普通史莱姆走同样入口——执行且消耗（重掷点数为同体掷骰，不替换实体）
	var normal := _spawn_slime("slime_small", Vector2(48, 48), false)
	Current.slime = normal
	var finished_before := _reroll_finished_count
	system.reroll_dice_clicked()
	_check("重掷点数点击普通史莱姆：技能消耗",
		Current.coin_skill_used[0] == true, "used=%s" % str(Current.coin_skill_used))
	_check("重掷点数点击普通史莱姆：按钮禁用",
		bridge.coin_skill_1.disabled == true, "disabled=%s" % bridge.coin_skill_1.disabled)
	await _wait_rerolls_done()
	_check("重掷点数执行：同体掷骰不替换实体", is_instance_valid(normal) and not normal.is_queued_for_deletion(), "")
	_check("重掷点数执行：掷骰完成（dice 已停）", normal.dice.is_playing() == false, "")
	_check("重掷点数执行：完成信号一次", _reroll_finished_count - finished_before == 1,
		"delta=%d" % (_reroll_finished_count - finished_before))

## 4.2b：重掷所有——精英/BOSS 跳过（保持原样），其余照常重掷，整体消耗一次
func _scenario_reroll_all_skips_tier(bridge: MockGameManagerBridge) -> void:
	var elite := _spawn_slime("slime_small_red", Vector2(16, 16), true)
	elite.is_elite = true
	var boss := _spawn_slime("slime_small_blue", Vector2(32, 16), true)
	boss.is_boss = true
	var normal := _spawn_slime("slime_small", Vector2(48, 16), true)
	var finished_before := _reroll_finished_count
	Current.within_grid_area = true
	var system = bridge.get_node("coin_skill_system")
	system.reroll_all_clicked()
	## 消耗与执行体异步解耦：整体消耗一次即时生效
	_check("重掷所有照常消耗一次", Current.coin_skill_used[2] == true, "used=%s" % str(Current.coin_skill_used))
	await _wait_rerolls_done()
	_check("重掷所有跳过精英（精英保持）", is_instance_valid(elite) and not elite.is_queued_for_deletion(), "")
	_check("重掷所有跳过BOSS（BOSS 保持）", is_instance_valid(boss) and not boss.is_queued_for_deletion(), "")
	_check("重掷所有对普通史莱姆照常执行", not is_instance_valid(normal), "")
	_check("重掷所有只发起一次重掷（信号计数 +1）", _reroll_finished_count - finished_before == 1,
		"delta=%d" % (_reroll_finished_count - finished_before))

## 4.2c：史莱姆混沌 debuff——精英/BOSS 排除在重掷对象外，等待计数与执行数一致
func _scenario_chaos_skips_tier() -> void:
	var elite := _spawn_slime("slime_small_red", Vector2(16, 80), true)
	elite.is_elite = true
	var normal_a := _spawn_slime("slime_small", Vector2(32, 80), true)
	var normal_b := _spawn_slime("slime_small_yellow", Vector2(48, 80), true)
	var finished_before := _reroll_finished_count
	var chaos = load("res://scripts/debuff/slime_chaos_buff.gd").new({"debuff_icon": ""}, _gm)
	chaos.process_buff()
	await _wait_rerolls_done()
	_check("混沌跳过精英（精英保持）", is_instance_valid(elite) and not elite.is_queued_for_deletion(), "")
	_check("混沌对普通史莱姆照常重掷", not is_instance_valid(normal_a) and not is_instance_valid(normal_b), "")
	_check("混沌等待计数与执行数一致（不挂死）", _reroll_finished_count - finished_before == 2,
		"delta=%d" % (_reroll_finished_count - finished_before))
	chaos.free()

## 4.3：重掷单体模式悬停分派——精英/BOSS 格无红框，普通格有红框（swap 模式不豁免）
## 格位换算（_gm 口径 start_pos(16,16)/grid(16,16)）：(16,112)→(0,6)、(32,112)→(1,6)、(48,112)→(2,6)
func _scenario_hover_red_frame(hover_gm: MockHoverGameManager) -> void:
	var elite := _spawn_slime("slime_small_red", Vector2(16, 112), true)
	elite.is_elite = true
	var normal := _spawn_slime("slime_small", Vector2(32, 112), true)
	var boss := _spawn_slime("slime_small_blue", Vector2(48, 112), true)
	boss.is_boss = true
	await get_tree().process_frame
	var tracker = hover_gm.get_node("hover_tracker")
	var grid_elite: Node2D = hover_gm.all_grid_dict[Vector2(0, 6)]
	var grid_normal: Node2D = hover_gm.all_grid_dict[Vector2(1, 6)]
	var grid_boss: Node2D = hover_gm.all_grid_dict[Vector2(2, 6)]

	Current.mouse_status = "reroll_dice"
	tracker._apply_transition(null, Vector2i(0, 6))
	_check("重掷点数模式悬停精英格：无红框", grid_elite.attack.visible == false, "")
	tracker._apply_transition(Vector2i(0, 6), Vector2i(1, 6))
	_check("重掷点数模式悬停普通格：有红框", grid_normal.attack.visible == true, "")
	tracker._apply_transition(Vector2i(1, 6), Vector2i(2, 6))
	_check("重掷点数模式悬停BOSS格：无红框", grid_boss.attack.visible == false, "")

	Current.mouse_status = "reroll_color"
	tracker._apply_transition(Vector2i(2, 6), Vector2i(0, 6))
	_check("重掷颜色模式悬停精英格：无红框", grid_elite.attack.visible == false, "")
	tracker._apply_transition(Vector2i(0, 6), Vector2i(1, 6))
	_check("重掷颜色模式悬停普通格：有红框", grid_normal.attack.visible == true, "")

	Current.mouse_status = "swap"
	tracker._apply_transition(Vector2i(1, 6), Vector2i(0, 6))
	_check("swap 模式悬停精英格：照常有红框（交换不豁免）", grid_elite.attack.visible == true, "")

## 等待在途重掷全部完成（_roll_dice 约 1s）
func _wait_rerolls_done() -> void:
	await get_tree().create_timer(ROLL_WAIT_SEC).timeout
	await get_tree().process_frame
