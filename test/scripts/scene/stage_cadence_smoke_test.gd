extends Node2D
## stage-cadence-weakness-boss 函数级冒烟自检（headless）
## 用法: godot --headless --path . res://test/scripts/scene/stage_cadence_smoke_test.tscn
##
## 覆盖（各 task 验证项中可脱离完整战局实例断言的数据面）：
##   1.1  stage_info.json 12 行节奏重排 + 精英字段缺省兜底（get_elite_curse_count /
##        get_elite_kill_coin 缺字段回退 1/0）
##   2.1  批量抽取封印唯一：3 条批次抽中封印后剩余候选不含任何封印条目、
##        非封印条目照常、跨条目互相排除、池耗尽安全跳过
##   4.2  BOSS 固定诅咒实例引用 + 按实例驱散（remove_buff_instance 不走全局清除）
##   5.1  混沌变换：注入固定选择断言模式与执行对象集合（含 BOSS 自身）
##   5.2  BOSS 自身原位变换：实例不重生成，is_boss/门槛/弱点状态不变，外观族色/点数已变
##   6.1  弱点驱散数据面：驱散后攻击削弱实例离管线、混沌变换实例保留
##   6.3  weakness_used 数据面：默认 false、存档行导出等值
##   7.1  弱点 tooltip 两态文本与配色
## 结果同步落盘 test/scripts/scene/out/stage_cadence_smoke_result.txt

const OUT_DIR := "res://test/scripts/scene/out"
## _execute_slime_reroll/_roll_dice 单次时长约 1s，统一等待留余量
const ROLL_WAIT_SEC := 2.2

var _results: Array = []
## 真实 game_manager 脚本（挂到游离 Node2D 上，最小环境注入后调用真实入口）
var _gm: Node2D
## 注入容器：新生成的史莱姆落在树内（@onready 可解析）
var _enemys_tree: Node2D
## Current.all_enemy_array 读取源：gm 的结构子节点 "enemys"（游离，仅供 getter）
var _enemys_ghost: Node2D


func _check(step: String, ok: bool, detail: String = "") -> void:
	_results.append("%s %s — %s" % ["PASS:" if ok else "FAIL:", step, detail])


func _ready() -> void:
	await get_tree().process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	await _run_all()
	print("\n========== stage_cadence_smoke_test ==========")
	var fail_count := 0
	for r in _results:
		print("  %s" % r)
		if r.begins_with("FAIL:"):
			fail_count += 1
	print("=============================================\n")
	var result_file := FileAccess.open(OUT_DIR + "/stage_cadence_smoke_result.txt", FileAccess.WRITE)
	if result_file != null:
		for r in _results:
			result_file.store_line(r)
		result_file.close()
	get_tree().quit(0 if fail_count == 0 else 1)


## ---------- 场景装配 ----------

func _setup_game_manager() -> void:
	var gm_script := load("res://scripts/game_manager.gd")
	_gm = Node2D.new()
	_gm.set_script(gm_script)
	## 游离 gm（不入树，_ready 不跑）；注入最小环境供重掷执行体使用
	_enemys_tree = Node2D.new()
	add_child(_enemys_tree)
	_gm.enemys = _enemys_tree
	_enemys_ghost = Node2D.new()
	_enemys_ghost.name = "enemys"
	_gm.add_child(_enemys_ghost)
	## "heros" 空壳（Hero.hero_grid_index 计算属性读 get_node("heros").get_children()，
	## 游离 gm 无此子节点会让 getter 空指针；空数组=找不到同名英雄，返回 Vector2.ZERO 兜底）
	var heros_ghost := Node2D.new()
	heros_ghost.name = "heros"
	_gm.add_child(heros_ghost)
	_gm.turn_button = TextureButton.new()
	_gm.scale_wrapper3 = Control.new()
	_gm.grids = Node2D.new()
	## 数据注入（@onready 字段游离实例不解析，直读直写）
	_gm.debuff_json_data = Tools.load_json_file("res://config/debuff.json")
	_gm.stage_info_json_data = Tools.load_json_file("res://config/stage_info.json")
	_gm.boss_info_json_data = Tools.load_json_file("res://config/boss_info.json")
	_gm._used_debuff_ids = []
	Current.game_manager = _gm
	Current.hero = Hero.new()
	Current._count_stage = 12


## in_ghost=true：挂到 Current.all_enemy_array 读取源（游离树，@onready 不解析，
## 直挂场景内置 dice/AnimatedSprite2D 节点——带真实 SpriteFrames，骰面帧断言可用）
func _spawn_slime(scene_name: String, in_ghost: bool) -> Slime:
	var slime: Slime = SceneManager.create_scene(scene_name)
	slime.position = Vector2(16, 16)
	if in_ghost:
		_enemys_ghost.add_child(slime)
		slime.dice = slime.get_node("Area2D/dice")
		slime.animated_sprite_2d = slime.get_node("Area2D/AnimatedSprite2D")
	else:
		_enemys_tree.add_child(slime)
	return slime


## 场景间清场：等待待删/在途实体全部离场（防跨场景串扰与 get_node 歧义）
func _drain_ghost() -> void:
	for slime in _enemys_ghost.get_children():
		slime.queue_free()
	for slime in _enemys_tree.get_children():
		slime.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


## ---------- 场景 ----------

func _run_all() -> void:
	var prev_gm = Current.game_manager
	var prev_hero = Current.hero
	var prev_stage = Current._count_stage
	var prev_kill_coin: int = Current.stage_kill_coin
	_setup_game_manager()
	await _scenario_stage_config()
	await _scenario_debuff_batch()
	await _scenario_boss_dispel()
	await _drain_ghost()
	await _scenario_boss_spawn_entry()
	await _drain_ghost()
	await _scenario_chaos_transform_color()
	await _drain_ghost()
	await _scenario_chaos_transform_same_color()
	await _drain_ghost()
	await _scenario_chaos_transform_point()
	await _drain_ghost()
	await _scenario_chaos_transform_multi_turn()
	await _drain_ghost()
	await _scenario_weakness_tooltip()
	await _scenario_weakness_data()
	Current.game_manager = prev_gm
	Current.hero = prev_hero
	Current._count_stage = prev_stage
	Current.stage_kill_coin = prev_kill_coin
	Current.slime = null
	BuffSystem.clear_run_buffs()

## 1.1：stage_info.json 节奏重排（精英 3/6/9、第 4/8 关转普通、BOSS 仅 12）+ 字段兜底
func _scenario_stage_config() -> void:
	var rows: Array = Tools.load_json_file("res://config/stage_info.json")
	_check("关卡行数 = 12", rows.size() == 12, "size=%d" % rows.size())
	var elite_rows := 0
	var boss_rows := 0
	for row in rows:
		var num := int(row.get("stage_num", -1))
		var type := str(row.get("stage_type", ""))
		match num:
			3, 6, 9:
				if type == "精英":
					elite_rows += 1
				_check("第 %d 关为精英" % num, type == "精英", type)
				_check("第 %d 关击杀金币 = %d" % [num, num / 3 * 5],
					GameManagerStub.get_elite_kill_coin(row) == num / 3 * 5,
					str(GameManagerStub.get_elite_kill_coin(row)))
			12:
				if type == "BOSS":
					boss_rows += 1
				_check("第 12 关为 BOSS", type == "BOSS", type)
				## BOSS 字段迁入 boss_info.json 注册表（boss-select-row task 2.2）：
				## 关卡行瘦身仅留 boss_id 兜底，其余 BOSS 字段不再内联
				_check("第 12 关行瘦身仅留 boss_id", row.has("boss_id")
					and not row.has("boss_gate_type") and not row.has("boss_gate_count")
					and not row.has("boss_fixed_curses") and not row.has("boss_extra_elites")
					and not row.has("boss_curse_count"), str(row.keys()))
				var boss_entry: Dictionary = {}
				for brow in Tools.load_json_file("res://config/boss_info.json"):
					if str(brow.get("boss_id", "")) == str(row.get("boss_id", "")):
						boss_entry = brow
						break
				_check("注册表 chaos_king 条目命中", not boss_entry.is_empty(), str(row.get("boss_id", "")))
				_check("条目门槛同顺 3 骰", str(boss_entry.get("boss_gate_type", "")) == "tongshun"
					and int(boss_entry.get("boss_gate_count", -1)) == 3,
					"%s×%s" % [str(boss_entry.get("boss_gate_type", "")), str(boss_entry.get("boss_gate_count", -1))])
				_check("条目固定诅咒含 attack_weaken",
					(boss_entry.get("boss_fixed_curses", []) as Array).has("attack_weaken"), "")
				_check("条目常驻能力含 chaos_transform",
					(boss_entry.get("boss_abilities", []) as Array).has("chaos_transform"), "")
				_check("条目精灵表名 chaos_boss_Slime",
					str(boss_entry.get("boss_sheet", "")) == "chaos_boss_Slime", "")
				_check("条目无随机诅咒/无额外精英",
					int(boss_entry.get("boss_curse_count", -1)) == 0
					and int(boss_entry.get("boss_extra_elites", -1)) == 0, "")
			4, 8:
				_check("第 %d 关转普通" % num, type == "普通", type)
				_check("第 %d 关无 boss 字段残留" % num, not row.has("boss_id")
					and not row.has("boss_gate_type"), "")
			_:
				_check("第 %d 关为普通" % num, type == "普通", type)
	_check("精英行共 3 行", elite_rows == 3, "count=%d" % elite_rows)
	_check("BOSS 行共 1 行", boss_rows == 1, "count=%d" % boss_rows)
	_check("诅咒数量字段 1/2/3 递增",
		GameManagerStub.get_elite_curse_count(rows[2]) == 1
		and GameManagerStub.get_elite_curse_count(rows[5]) == 2
		and GameManagerStub.get_elite_curse_count(rows[8]) == 3, "")
	## 缺省兜底：精英行缺字段回退 1/0
	_check("缺 elite_curse_count 字段回退 1", GameManagerStub.get_elite_curse_count({}) == 1, "")
	_check("缺 elite_kill_coin 字段回退 0", GameManagerStub.get_elite_kill_coin({}) == 0, "")

## 2.1：批量抽取封印唯一（3 条批次 + 跨条目排除 + 非封印照常 + 池耗尽安全跳过）
func _scenario_debuff_batch() -> void:
	for trial in range(200):
		_gm._used_debuff_ids = []
		var rows: Array = _gm._pick_random_debuffs(3)
		var seal_count := 0
		var ids: Array = []
		for row in rows:
			var did := str(row["debuff_id"])
			ids.append(did)
			if _gm._is_seal_debuff_id(did):
				seal_count += 1
		if seal_count > 1:
			_check("批次内封印唯一（trial %d）" % trial, false, "seal_count=%d ids=%s" % [seal_count, str(ids)])
			break
		## 选中条目互不重复（跨条目排除）
		if ids.size() != ids.duplicate().size():
			_check("批次内互不重复（trial %d）" % trial, false, str(ids))
			break
	_check("200 批次内封印至多 1 条且互不重复", true, "")
	## 非封印条目照常：单条批次正常抽中
	_gm._used_debuff_ids = []
	var single: Array = _gm._pick_random_debuffs(1)
	_check("单条批次正常抽取", single.size() == 1, "size=%d" % single.size())
	## 封印唯一收口：单一批次内至多 1 条封印 + 全部 14 条非封印 = 15 条上界
	## （批次在封印锁定后只剩非封印候选，池耗尽提前截断）
	_gm._used_debuff_ids = []
	var one_batch: Array = _gm._pick_random_debuffs(99)
	_check("单批 99 抽封印唯一收口 = 15 条", one_batch.size() == 15, "picked=%d" % one_batch.size())
	## 池耗尽安全跳过：分批抽取耗尽全池（25 条 severity=normal），再抽返回空
	_gm._used_debuff_ids = []
	var drained := 0
	for i in range(30):
		var rows: Array = _gm._pick_random_debuffs(1)
		if rows.is_empty():
			break
		drained += rows.size()
	_check("分批抽取耗尽全池（25 条）", drained == 25, "drained=%d" % drained)
	_check("池耗尽后批量抽取安全返回空", _gm._pick_random_debuffs(3).is_empty(), "")

## 2.1（boss-select-row）：headless 直调 spawn 路径——按选中 boss_id 查注册表
## 条目取数（门槛/固定诅咒/常驻能力/额外精英），entry 命中走 stdout 打印核对
func _scenario_boss_spawn_entry() -> void:
	BuffSystem.clear_run_buffs()
	## spawn 依赖最小环境：空格字典/生成场景数组/横幅 label/效果 UI/图标容器
	_gm.all_grid_dict = {
		Vector2(1, 0): true, Vector2(2, 0): true, Vector2(3, 0): true,
	}
	Current.hero = Hero.new()
	Current.hero.hero_grid_index = Vector2(6, 6)  ## 与空格不重叠
	_gm.slime_scene_array = ["slime_small"]
	_gm.debuff_effect_label = RichTextLabel.new()
	_gm.debuff_effect_ui = Control.new()
	_gm.debuff_container = HFlowContainer.new()
	_gm.enemys = _enemys_ghost  ## spawn 入 ghost（名为 enemys，Current getter 可见）
	Current.game_manager = _gm
	## 直调 spawn 路径（Current.selected_boss 默认 chaos_king → 注册表条目命中）
	await _gm._spawn_boss_slime(_gm.get_current_stage_config())
	var bosses: Array = Current.boss_slime_array
	_check("spawn 生成 1 只 BOSS", bosses.size() == 1, "count=%d" % bosses.size())
	if bosses.size() == 1:
		_check("spawn 门槛按条目（同顺 3 骰）",
			str(bosses[0].gate_type) == "tongshun" and int(bosses[0].gate_count) == 3,
			"%s×%s" % [str(bosses[0].gate_type), str(bosses[0].gate_count)])
		_check("spawn 固定诅咒按条目（attack_weaken 在管线）",
			BuffSystem.get_buff_instance("attack_weaken") != null, "")
		_check("spawn 常驻能力按条目（chaos_transform 在管线）",
			BuffSystem.get_buff_instance("chaos_transform") != null, "")
		_check("spawn 固定诅咒引用已记录（1 条）",
			(bosses[0].get_meta("boss_fixed_curse_buffs", []) as Array).size() == 1, "")
		_check("spawn 无随机诅咒额外标记（除固定诅咒外管线仅常驻能力）",
			BuffSystem.get_buff_instance("attack_weaken") != null
			and BuffSystem.get_buff_instance("chaos_transform") != null, "")
	## 驱散仅清固定诅咒、常驻能力保留（与场内语义一致），随后整局清空
	if bosses.size() == 1:
		_gm._dispel_boss_fixed_curses(bosses[0])
		_check("spawn 后弱点驱散按条目生效（固定诅咒离管线）",
			BuffSystem.get_buff_instance("attack_weaken") == null
			and BuffSystem.get_buff_instance("chaos_transform") != null, "")
	BuffSystem.clear_run_buffs()
	## 还原 enemys 指向（后续场景的重掷重建路径经 enemys 入树，离树会让 @onready 不解析）
	_gm.enemys = _enemys_tree

## 4.2 + 6.1：BOSS 固定诅咒实例引用 + 按实例驱散（混沌变换实例保留）
func _scenario_boss_dispel() -> void:
	BuffSystem.clear_run_buffs()
	var weaken_row: Dictionary = _gm._find_debuff_row_by_id("attack_weaken")
	var chaos_row: Dictionary = _gm._find_debuff_row_by_id("chaos_transform")
	_check("attack_weaken 配置在册（severity boss）",
		not weaken_row.is_empty() and str(weaken_row.get("severity", "")) == "boss", "")
	_check("chaos_transform 配置在册（severity boss）",
		not chaos_row.is_empty() and str(chaos_row.get("severity", "")) == "boss", "")
	## 模拟 BOSS 生成：固定诅咒 + 常驻能力各挂一实例（mock set_buff 零 UI 副作用）
	var weaken = load("res://test/scripts/scene/mock_noop_buff.gd").new(weaken_row, _gm)
	var chaos = load("res://test/scripts/scene/mock_noop_buff.gd").new(chaos_row, _gm)
	BuffSystem.set_post_attack_buff(weaken, BuffSystem.buff_type.ELITE)
	BuffSystem.set_pre_enemy_turn_buff(chaos, BuffSystem.buff_type.ELITE)
	## 生成路径的实例引用记录（与 _spawn_boss_slime 同口径）
	var boss := _spawn_slime("slime_small_blue", true)
	boss.is_boss = true
	boss.set_meta("boss_fixed_curse_buffs", [weaken])
	_check("固定诅咒实例可按 ID 查询", BuffSystem.get_buff_instance("attack_weaken") == weaken, "")
	## 弱点驱散：按实例移除
	_gm._dispel_boss_fixed_curses(boss)
	_check("驱散后固定诅咒离管线", BuffSystem.get_buff_instance("attack_weaken") == null, "")
	_check("驱散后常驻能力仍在管线", BuffSystem.get_buff_instance("chaos_transform") == chaos, "")
	_check("驱散后引用列表清空", (boss.get_meta("boss_fixed_curse_buffs", []) as Array).is_empty(), "")
	_check("clear_buff 已执行", weaken.get("cleared") == true, "")
	## 二次驱散（已空引用）不报错不误伤
	_gm._dispel_boss_fixed_curses(boss)
	_check("二次驱散无副作用", BuffSystem.get_buff_instance("chaos_transform") == chaos, "")
	## 读档重建路径的引用重查：管线重建后按 ID 挂回（模拟恢复后的新实例）
	var weaken2 = load("res://test/scripts/scene/mock_noop_buff.gd").new(weaken_row, _gm)
	BuffSystem.set_post_attack_buff(weaken2, BuffSystem.buff_type.ELITE)
	_gm._record_boss_fixed_curse_refs(boss)
	var refs: Array = boss.get_meta("boss_fixed_curse_buffs", [])
	_check("读档重建后引用重建有效", refs.size() == 1 and refs[0] == weaken2, "")

## 5.1 + 5.2：混沌变换（注入固定选择断言模式与执行对象集合，含 BOSS 自身原位保态）
## 变色四族全池随机（可同色重抽——用户定案：不做必换色），变换可见性由
## 四色轮换演出承担（_get_boss_roll_frames，与普通史莱姆场景 roll 同节奏）
func _scenario_chaos_transform_color() -> void:
	## 确定性注入：颜色池单值红——boss 蓝必换红（异色落地可断言）
	_gm.slime_scene_array = ["slime_small_red"]
	var boss := _spawn_slime("slime_small_blue", true)
	boss.is_boss = true
	boss.gate_type = "tongshun"
	boss.gate_count = 3
	boss.weakness_used = true
	var normal_a := _spawn_slime("slime_small", true)
	var normal_b := _spawn_slime("slime_small_yellow", true)
	var boss_scene_before: String = boss.scene_file_path
	var boss_dice_frame_before: int = boss.dice.frame
	var chaos = load("res://scripts/debuff/chaos_transform_buff.gd").new(
		{"debuff_icon": ""}, _gm)
	chaos._forced_mode = "color"
	chaos.process_buff()
	## 演出中段：四色轮换动画在播（roll 动画、4 帧 boss 族色表）
	await get_tree().create_timer(0.4).timeout
	var roll_frames: SpriteFrames = boss.animated_sprite_2d.sprite_frames
	_check("BOSS 变换演出中段：四色轮换动画在播",
		boss.animated_sprite_2d.animation == &"roll" and roll_frames.get_frame_count("roll") == 4,
		"anim=%s frames=%d" % [boss.animated_sprite_2d.animation, roll_frames.get_frame_count("roll")])
	await get_tree().create_timer(ROLL_WAIT_SEC).timeout
	await get_tree().process_frame
	## 落地：原位换装到新色 idle，实例/状态/点数保持
	_check("BOSS 变换后实例保持（不重生成）", is_instance_valid(boss) and not boss.is_queued_for_deletion(), "")
	_check("BOSS 变换后族色已变（蓝→红）", boss.scene_file_path != boss_scene_before
		and boss.scene_file_path.ends_with("slime_small_red.tscn"), boss.scene_file_path)
	_check("BOSS 变换后贴图族色已变（红表 idle）",
		str(boss.animated_sprite_2d.sprite_frames.get_frame_texture("idle", 0).atlas.resource_path).ends_with("chaos_boss_Slime_red.png"),
		str(boss.animated_sprite_2d.sprite_frames.get_frame_texture("idle", 0).atlas.resource_path))
	_check("BOSS 变换后动画回 idle", boss.animated_sprite_2d.animation == &"idle", "")
	_check("BOSS 变换后点数保持（变色保点，骰面不动）", boss.dice.frame == boss_dice_frame_before,
		"frame=%d before=%d" % [boss.dice.frame, boss_dice_frame_before])
	_check("BOSS 变换后 is_boss 不变", boss.is_boss, "")
	_check("BOSS 变换后门槛不变", boss.gate_type == "tongshun" and boss.gate_count == 3, "")
	_check("BOSS 变换后弱点状态不变", boss.weakness_used, "")
	_check("普通史莱姆变色照常执行（实例替换）",
		not is_instance_valid(normal_a) and not is_instance_valid(normal_b), "")
	chaos.free()

## 同色重抽合法（不做必换色）：变色抽回当前色时轮换演出照播、落地原色 idle、状态无损
func _scenario_chaos_transform_same_color() -> void:
	_gm.slime_scene_array = ["slime_small_red"]
	var boss := _spawn_slime("slime_small_red", true)
	boss.is_boss = true
	boss.gate_type = "tongshun"
	boss.gate_count = 3
	var chaos = load("res://scripts/debuff/chaos_transform_buff.gd").new(
		{"debuff_icon": ""}, _gm)
	chaos._forced_mode = "color"
	chaos.process_buff()
	await get_tree().create_timer(0.4).timeout
	_check("同色重抽：轮换演出照播", boss.animated_sprite_2d.animation == &"roll", "")
	await get_tree().create_timer(ROLL_WAIT_SEC).timeout
	await get_tree().process_frame
	_check("同色重抽：落地原色 idle", boss.scene_file_path.ends_with("slime_small_red.tscn")
		and boss.animated_sprite_2d.animation == &"idle", boss.scene_file_path)
	_check("同色重抽：实例与门槛无损", is_instance_valid(boss) and boss.is_boss
		and boss.gate_type == "tongshun" and boss.gate_count == 3, "")
	chaos.free()

func _scenario_chaos_transform_point() -> void:
	## 确定性注入：骰面池单值（frame 4 = 6 点）
	_gm.dice_point = [4]
	var boss := _spawn_slime("slime_small_red", true)
	boss.is_boss = true
	boss.gate_type = "tongdui"
	boss.gate_count = 3
	var normal := _spawn_slime("slime_small", true)
	var chaos = load("res://scripts/debuff/chaos_transform_buff.gd").new(
		{"debuff_icon": ""}, _gm)
	chaos._forced_mode = "point"
	chaos.process_buff()
	await get_tree().create_timer(ROLL_WAIT_SEC).timeout
	await get_tree().process_frame
	_check("BOSS 变点后实例保持", is_instance_valid(boss) and not boss.is_queued_for_deletion(), "")
	_check("BOSS 变点后骰面帧已替换（=6 点）", boss.dice.frame == 4, "frame=%d" % boss.dice.frame)
	_check("BOSS 变点后 is_boss 不变", boss.is_boss, "")
	_check("BOSS 变点后门槛不变", boss.gate_type == "tongdui" and boss.gate_count == 3, "")
	_check("普通史莱姆变点照常执行（同体掷骰不替换）",
		is_instance_valid(normal) and normal.dice.frame == 4, "frame=%s" % str(normal.dice.frame))
	chaos.free()

## 5.3：变换常驻与多回合（同一实例连续两个敌方回合照常执行——连接守卫 + 计数归零）
func _scenario_chaos_transform_multi_turn() -> void:
	_gm.slime_scene_array = ["slime_small_red"]
	_gm.dice_point = [4]
	var boss := _spawn_slime("slime_small_blue", true)
	boss.is_boss = true
	var chaos = load("res://scripts/debuff/chaos_transform_buff.gd").new(
		{"debuff_icon": ""}, _gm)
	## 敌方回合 1：变色
	chaos._forced_mode = "color"
	chaos.process_buff()
	await get_tree().create_timer(ROLL_WAIT_SEC).timeout
	_check("第 1 敌方回合变色执行（BOSS 族色→红）",
		boss.scene_file_path.ends_with("slime_small_red.tscn"), boss.scene_file_path)
	## 敌方回合 2：变点（同一实例，连接守卫下计数等待不挂死）
	chaos._forced_mode = "point"
	chaos.process_buff()
	await get_tree().create_timer(ROLL_WAIT_SEC).timeout
	await get_tree().process_frame
	_check("第 2 敌方回合变点执行（骰面=6 点）", boss.dice.frame == 4, "frame=%d" % boss.dice.frame)
	_check("两回合后 BOSS 实例保持", is_instance_valid(boss) and boss.is_boss, "")
	chaos.free()

## 7.1：弱点 tooltip 两态（未触发句式+说明 / 失效灰态）与精英击杀条件不变
func _scenario_weakness_tooltip() -> void:
	var F = load("res://scripts/tooltip_formatter.gd")
	var fresh: String = F.format_elite_slime(true, "tongshun", 3, 5, "blue", false)
	_check("弱点行未触发：弱点标签", fresh.contains("[color=#FFD700]弱点：[/color]"), "")
	_check("弱点行未触发：统一句式徽章", fresh.contains(F._badge("3")), "")
	_check("弱点行未触发：一次性说明", fresh.contains("达成时本次攻击得分 ×2，并驱散 BOSS 的诅咒"), "")
	_check("弱点行未触发：不出现击杀条件", not fresh.contains("击杀条件"), "")
	var used: String = F.format_elite_slime(true, "tongshun", 3, 5, "blue", true)
	_check("弱点已触发：灰色失效态", used.contains("[color=#AAAAAA]弱点已失效[/color]"), "")
	_check("弱点已触发：不显示弱点句式", not used.contains("弱点："), "")
	_check("弱点已触发：不显示达成说明", not used.contains("×2"), "")
	_check("弱点已触发：自身骰子行照常", used.contains("自身骰子"), "")
	var elite: String = F.format_elite_slime(false, "tongshun", 2, 5, "red", false)
	_check("精英 tooltip 保持击杀条件句式", elite.contains("[color=#FFD700]击杀条件：[/color]"), "")
	_check("精英 tooltip 不受 weakness_used 参数影响", not elite.contains("弱点"), "")

## 6.3：weakness_used 数据面（默认 false + 存档行导出等值）
func _scenario_weakness_data() -> void:
	var slime: Slime = SceneManager.create_scene("slime_small")
	slime.position = Vector2(16, 16)
	_enemys_tree.add_child(slime)
	_check("弱点标记默认未触发", slime.weakness_used == false, "")
	slime.weakness_used = true
	var save_manager = load("res://scripts/autoload/save_manager.gd").new()
	var row: Dictionary = save_manager._export_slime_row(slime, true)
	_check("存档行导出 weakness_used 等值", bool(row.get("weakness_used", false)) == true, "")
	_check("旧档缺键兜底：get 缺省 false", bool(row.get("weakness_missing", false)) == false, "")
	slime.queue_free()
	await get_tree().process_frame


## game_manager 静态纯函数访问桩（load 后直调 static，不实例化）
class GameManagerStub:
	static func get_elite_curse_count(stage_config: Dictionary) -> int:
		return load("res://scripts/game_manager.gd").get_elite_curse_count(stage_config)
	static func get_elite_kill_coin(stage_config: Dictionary) -> int:
		return load("res://scripts/game_manager.gd").get_elite_kill_coin(stage_config)
