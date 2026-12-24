extends Node

## ============================================================
## 重置回合回归（headless，reset-turn-restore task 5.1 + 2.1/2.2 验证）
## 用法: godot --headless --path . res://test/scripts/scene/reset_turn_test.tscn
##
## 覆盖：
##   门控三分支：玩家回合未攻击可用 / 已攻击禁用 / 敌人回合禁用（task 2.2）
##   锁内按下无状态变化：action_lock / public_lock_array（task 2.1）
##   能量与赋能恢复：能量数值、赋能复位、史莱姆位移恢复（task 2.1 场景）
##   金币/金币技能/骰面恢复、血瓶与血量恢复
##   总分与毛收入累计器及血瓶进度回滚（零二次累计）
##   位移技能后重置不重叠：英雄回原格、史莱姆回快照格
##   恢复后停在我方回合可操作：clicked_hero/idle/锁空/按钮可用
##   灌入无演出副作用：无 hp_changed 事件、无飘字节点、无窗口抖动触发
##   快照锚定：重置不补拍，连续两次重置结果一致（无变化无操作）
## ============================================================

const FLOAT_NUMBER_SCRIPT := preload("res://scripts/ui/float_number.gd")

var failures: Array[String] = []
var _hp_events := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _run()
	if failures.is_empty():
		print("RESET_TURN_TEST_ALL_PASS")
	else:
		for f in failures:
			print("RESET_TURN_TEST_FAIL: " + f)
	get_tree().quit(0 if failures.is_empty() else 1)


func _check(cond: bool, msg: String) -> void:
	if cond:
		print("  [PASS] ", msg)
	else:
		failures.append(msg)
		print("  [FAIL] ", msg)


func _wait_until(predicate: Callable, timeout_s := 40.0, poll_s := 0.05) -> bool:
	var deadline := Time.get_ticks_msec() + int(timeout_s * 1000)
	while Time.get_ticks_msec() < deadline:
		if predicate.call():
			return true
		await get_tree().create_timer(poll_s).timeout
	return false


func _on_hp_changed(_param: Array) -> void:
	_hp_events += 1


func _count_float_nodes(root: Node) -> int:
	var count := 0
	if root.get_script() == FLOAT_NUMBER_SCRIPT:
		count += 1
	for child in root.get_children():
		count += _count_float_nodes(child)
	return count


## 数值宽容深度比较（int/float 视为相等）：快照锚定断言专用。
## 背景：JSON 解析数字为 float，恢复路径的 buff_price int 归一化会把
## 5.0 → 5 的类型漂移原地写进快照行（值相等、行为无感）；Dictionary ==
## 对 int/float 严格区分，直接比较会误报。宽容比较仍能抓真回归：
## 补拍快照（meta/round 变化）与内容漂移（值变化）均不放过。
func _snap_equal(a: Variant, b: Variant) -> bool:
	if typeof(a) != typeof(b):
		var a_num := typeof(a) == TYPE_INT or typeof(a) == TYPE_FLOAT
		var b_num := typeof(b) == TYPE_INT or typeof(b) == TYPE_FLOAT
		return a_num and b_num and float(a) == float(b)
	match typeof(a):
		TYPE_DICTIONARY:
			if (a as Dictionary).size() != (b as Dictionary).size():
				return false
			for k in (a as Dictionary):
				if not (b as Dictionary).has(k) or not _snap_equal(a[k], b[k]):
					return false
			return true
		TYPE_ARRAY:
			if (a as Array).size() != (b as Array).size():
				return false
			for i in (a as Array).size():
				if not _snap_equal(a[i], b[i]):
					return false
			return true
		_:
			return a == b


func _reset_button_of(gm: Node) -> TextureButton:
	return gm.get_node("coin_skill_trun_button/HBoxContainer/reset_turn_button")


## 按快照行收集战场实体指纹（grid/point/elite/boss/hp），供恢复等价断言
func _board_fingerprint() -> Array:
	var rows: Array = []
	for slime in Current.all_enemy_array:
		if is_instance_valid(slime):
			rows.append({
				"grid": [int(slime.enemy_grid_index.x), int(slime.enemy_grid_index.y)],
				"point": int(slime.dice_point),
				"hp": int(slime.enemy_hp),
				"elite": slime.is_elite,
				"boss": slime.is_boss,
			})
	rows.sort_custom(func(a, b): return str(a) < str(b))
	return rows


func _snapshot_board_fingerprint(snap: Dictionary) -> Array:
	var rows: Array = []
	for row in snap.board.slimes:
		rows.append({
			"grid": [int(row.grid[0]), int(row.grid[1])],
			"point": int(row.point),
			"hp": int(row.hp),
			"elite": bool(row.elite),
			"boss": bool(row.boss),
		})
	rows.sort_custom(func(a, b): return str(a) < str(b))
	return rows


func _run() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var main: Node = packed.instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().process_frame
	await get_tree().process_frame
	var gm: Node = main
	if gm == null:
		_check(false, "game_manager 就位")
		return
	## —— boot 就绪：回合按钮启用点位于回合边界快照之后 ——
	var booted := await _wait_until(func() -> bool:
		return not gm.turn_button.disabled and not SaveManager.get_last_snapshot().is_empty())
	_check(booted, "战局启动（boot 边界快照已生成）")
	if not booted:
		return
	var snap: Dictionary = SaveManager.get_last_snapshot().duplicate(true)
	_check(int(snap.meta.round) == 1, "boot 快照回合为 1")
	_check(Current.turn == "hero_turn" and Current.is_attacked == false, "boot 停在我方回合未攻击")

	## ============ 门控三分支（task 2.2）============
	var reset_button: TextureButton = _reset_button_of(gm)
	_check(reset_button != null, "重置回合按钮节点存在（reset_turn_button）")
	_check(not reset_button.disabled, "门控：玩家回合未攻击 → 可用（未移动也可用）")
	Current.is_attacked = true
	_check(reset_button.disabled, "门控：已攻击 → 禁用（is_attacked setter 自动刷新）")
	Current.is_attacked = false
	Current.turn = "enemy_turn"
	Current._update_reset_turn_button_state()
	_check(reset_button.disabled, "门控：敌人回合 → 禁用")
	Current.turn = "hero_turn"
	Current._update_reset_turn_button_state()
	_check(not reset_button.disabled, "门控：回到玩家回合 → 自动恢复可用")

	## ============ 锁内按下无状态变化（task 2.1）============
	Current.action_lock = true
	Current.total_score += 7
	gm._on_reset_turn_button_pressed()
	_check(Current.total_score == 7, "action_lock 内按下无状态变化")
	Current.action_lock = false
	Current.public_lock_array.append("test_lock")
	gm._on_reset_turn_button_pressed()
	_check(Current.total_score == 7, "public_lock 非空时按下无状态变化")
	Current.public_lock_array.erase("test_lock")
	Current.total_score -= 7  ## 还原（经 setter 负变化不扣毛收入）

	## ============ 回合内消耗灌入（模拟移动+能量嘲讽+金币技能+血瓶）============
	## —— 能量与赋能（嘲讽消耗：能量-1、赋能复位）——
	Current.power = 1
	Current.power_skill = 3
	## —— 金币与金币技能使用标记 ——
	Current.total_coins = 10
	Current.coin_skill_used = [true]
	## —— 血瓶与血量 ——
	Current.potion_count = 0
	Current.player_hp = 3
	## —— 得分/毛收入/血瓶进度 ——
	Current.total_score += 100
	Current.score_heal_accumulated = 80
	## —— 金币技能（模拟本回合购入使用，快照中不存在 → 重置应清空）——
	Current.coin_skill_array_dict = [gm.coin_skill_json_data[0].duplicate(true)]
	Current.refresh_coin_skill_buttons()
	## —— 史莱姆骰面重掷（金币技能口径）——
	var slimes: Array = gm.enemys.get_children()
	_check(slimes.size() > 0, "场上存在史莱姆（消耗灌入前置）")
	if slimes.is_empty():
		return
	var rerolled_slime: Node = slimes[0]
	var old_point: int = rerolled_slime.dice_point
	var new_point: int = 1 if old_point == 6 else 6
	rerolled_slime.dice.set_frame_and_progress(rerolled_slime.dice_to_frame_dice[new_point], 0)
	_check(rerolled_slime.dice_point == new_point, "骰面重掷已生效（%d→%d）" % [old_point, new_point])

	## —— 英雄移动（id_path 行走完成）——
	var hero: Node = Current.hero
	var hero_grid0: Vector2 = hero.hero_grid_index
	var target: Vector2 = hero_grid0 + Vector2(1, 0)
	Current.clicked_hero = hero
	## 与真实点击流一致：点击英雄格进入 move 态（move.update 消费 id_path 行走）
	hero.hero_state_machine.transition_to("move")
	Current.movable_grid_index_array = [target]
	Current.grid_index = target
	gm.hero_move(null)
	_check(Current.id_path.size() > 0, "hero_move 已发起（id_path 非空）")
	var walked := await _wait_until(func() -> bool: return Current.is_moved)
	_check(walked and hero.hero_grid_index == target, "英雄移动完成并到位")
	## —— 位移技能口径：史莱姆被挪到英雄回合开始所在格（占用原位）——
	var displaced: Node = slimes[1] if slimes.size() > 1 else slimes[0]
	var displaced_grid0: Vector2 = displaced.enemy_grid_index
	displaced.position = gm.grid_index_to_position(hero_grid0)
	_check(displaced.enemy_grid_index == hero_grid0, "史莱姆位移到英雄回合开始格（占位）")
	## —— 掉落格骰子（回合内掉落）——
	Current.drop_slot_dice = ["blue", 5]
	await get_tree().process_frame

	## ============ 按下重置回合（恢复完成）============
	EventBus.subscribe("hp_changed", _on_hp_changed)
	var reset_button2: TextureButton = _reset_button_of(gm)
	_check(not reset_button2.disabled, "重置回合按钮可用（全量恢复前）")
	gm._on_reset_turn_button_pressed()
	var settled := await _wait_until(func() -> bool:
		return Current.turn == "hero_turn" and Current.public_lock_array.is_empty())
	_check(settled, "重置完成（停在我方回合且锁空）")
	await get_tree().process_frame
	await get_tree().process_frame

	## —— 能量与赋能恢复 ——
	_check(Current._power == int(snap.run_state.power), "能量恢复（%d == %d）" % [Current._power, int(snap.run_state.power)])
	_check(Current.power_skill == int(snap.run_state.power_skill), "赋能状态恢复")
	_check(gm.power_label.text == str(Current._power) + "/" + str(Current._max_power), "能量 label 与恢复值同步")
	## —— 金币与金币技能恢复 ——
	_check(Current._total_coins == int(snap.run_state.total_coins), "金币余额恢复")
	_check(Current.coin_skill_array_dict.is_empty(), "回合内灌入的金币技能被清空（恢复到快照态）")
	_check(Current.coin_skill_used.all(func(u): return u == false), "金币技能使用标记恢复")
	_check(Current._drop_slot_dice == null, "掉落格骰子恢复（回合内掉落被回滚）")
	## —— 血瓶与血量恢复 ——
	_check(Current._potion_count == int(snap.run_state.potion_count), "血瓶数量恢复")
	_check(Current._player_hp == int(snap.run_state.player_hp), "生命恢复")
	## —— 总分与毛收入累计器及血瓶进度回滚 ——
	_check(Current._total_score == int(snap.run_state.total_score), "总分回滚")
	_check(Current._run_score_earned == int(snap.run_state.run_score_earned), "毛收入得分累计器回滚（+100 不残留）")
	_check(Current._run_coins_earned == int(snap.run_state.run_coins_earned), "毛收入金币累计器回滚（-5 不残留）")
	_check(Current._score_heal_accumulated == int(snap.run_state.score_heal_accumulated), "血瓶进度累计器回滚")
	_check(Current._score_heal_threshold == int(snap.run_state.score_heal_threshold), "血瓶进度阈值恢复")
	## —— 棋盘实体恢复（骰面/位置/阵容）——
	_check(_board_fingerprint() == _snapshot_board_fingerprint(snap), "棋盘实体指纹与快照一致（骰面/位置/阵容）")
	_check(Current.hero.hero_grid_index == Vector2(int(snap.board.hero.hero_grid_index[0]),
		int(snap.board.hero.hero_grid_index[1])), "英雄回到回合开始格（不与位移史莱姆重叠）")
	_check(gm.enemys.get_child_count() == (snap.board.slimes as Array).size(), "史莱姆数量恢复（被重置前无增减）")
	## —— buff 管线与图标恢复 ——
	_check(gm.buff_container.get_child_count() + gm.debuff_container.get_child_count() == (snap.buffs.rows as Array).size(),
		"buff/debuff 图标数量与快照行数一致（无重复图标）")
	## —— 恢复后可操作（热键/技能图标立即可用的前置：选中态）——
	_check(Current.clicked_hero == Current.hero, "恢复后英雄处于选中态（技能 gate 不拦截）")
	_check(Current.hero.hero_state_machine.state.name == "idle", "恢复后英雄状态为 idle")
	_check(Current.action_lock == false and Current.public_lock_array.is_empty(), "恢复后无锁（热键立即可用）")
	_check(not gm.turn_button.disabled and not reset_button2.disabled, "恢复后回合/重置按钮可用")
	## —— 快照锚定（重置不补拍）——
	_check(SaveManager.get_last_snapshot().duplicate(true) == snap, "重置后快照保持锚定原快照（不补拍）")

	## ============ 灌入无演出副作用 ============
	_check(_hp_events == 0, "无 hp_changed 演出事件（无掉血/回血反馈）")
	_check(_count_float_nodes(get_tree().root) == 0, "无飘字节点（无数字滚动演出）")
	var cam: Camera2D = gm.get_viewport().get_camera_2d()
	_check(cam == null or cam.offset.is_equal_approx(Vector2.ZERO), "无窗口抖动（相机 offset 停在基准）")

	## ============ 无变化无操作（连续重置一致）============
	var before_again := _board_fingerprint()
	var score_before := Current._total_score
	gm._on_reset_turn_button_pressed()
	await _wait_until(func() -> bool: return Current.turn == "hero_turn" and Current.public_lock_array.is_empty())
	await get_tree().process_frame
	_check(_board_fingerprint() == before_again and Current._total_score == score_before,
		"无变化时再次重置：状态不变（无可感知变化）")
	_check(SaveManager.get_last_snapshot().duplicate(true) == snap, "二次重置后快照仍锚定原快照")

	## ============ 购入 buff 后重置（buff_json_data 回填回归）============
	## 真实流程：过关商店购买（行移出 buff_json_data 池）→ 下一个回合边界拍快照
	## → 回合内重置。重建管线按 id 查配置，依赖重置分支把已购行回填后再查。
	var bought_row: Dictionary = gm.buff_json_data[0]
	var bought_id: String = str(bought_row["buff_id"])
	gm.shop_buff_1 = bought_row
	gm.shop_buff_bought[0] = true
	BuffSystem.set_buff("pre_hero_turn", load(str(bought_row["buff_res"])).new(bought_row, gm),
		BuffSystem.buff_type.ALWAYS)
	gm.buff_json_data.erase(bought_row)
	_check(not gm.buff_json_data.has(bought_row), "前置：已购 buff 行已移出 buff_json_data（镜像购买）")
	gm._capture_turn_boundary()   ## 模拟购买后的回合边界快照
	var snap_b: Dictionary = SaveManager.get_last_snapshot().duplicate(true)
	_check((snap_b.buffs.rows as Array).size() == 1 and str(snap_b.buffs.rows[0].id) == bought_id,
		"已购 buff 已入边界快照行")
	gm._on_reset_turn_button_pressed()
	await _wait_until(func() -> bool: return Current.turn == "hero_turn" and Current.public_lock_array.is_empty())
	await get_tree().process_frame
	_check(BuffSystem.get_buff_instance(bought_id) != null, "重置后已购 buff 管线重建成功（回填配置可查）")
	_check(gm.buff_container.get_child_count() + gm.debuff_container.get_child_count() \
		== (snap_b.buffs.rows as Array).size(), "重置后 buff 图标数与快照行数一致（无重复图标）")
	_check(not gm.buff_json_data.has(bought_row), "重置后购买镜像一致（已购行不入池）")
	_check(BuffSystem.resonance_ramp == float(snap_b.resonance_ramp), "resonance_ramp 随重置恢复")

	## ============ 跨关购买后重置（rebuild 配置回退查原始文件回归）============
	## 真实流程：旧关商店购买（行移出 buff_json_data 池）→ 过关换货架
	## （_set_shop_buff 换新行且 bought 标记清零）→ 新关回合边界拍快照
	## （货架无任何已购行）→ 回合内重置。此前 rebuild 按 id 查活体池落空 →
	## "跳过无配置" 丢弃 → 已购 buff 消失；修复 = 查池落空时回退原始配置文件。
	var old_row: Dictionary = {}
	for row in gm.buff_json_data:
		if not row.get("auto_activate", false) and str(row.get("buff_id", "")) != bought_id:
			old_row = row
			break
	_check(not old_row.is_empty(), "前置：池中存在第二购买候选行（非霸主、异于同周期用例行）")
	if not old_row.is_empty():
		var old_id: String = str(old_row["buff_id"])
		gm.shop_buff_1 = old_row
		gm.shop_buff_bought[0] = true
		BuffSystem.set_buff("pre_hero_turn", load(str(old_row["buff_res"])).new(old_row, gm),
			BuffSystem.buff_type.ALWAYS)
		gm.buff_json_data.erase(old_row)
		## 模拟过关换货架：货架换成另一行（快照货架不再包含任何已购行）
		var new_row: Dictionary = {}
		for row in gm.buff_json_data:
			if not row.get("auto_activate", false):
				new_row = row
				break
		_check(not new_row.is_empty(), "前置：池中存在换货行")
		if not new_row.is_empty():
			gm.shop_buff_1 = new_row
			gm.shop_buff_bought[0] = false
			_check(not gm.buff_json_data.has(old_row), "前置：旧购行既不在池也不在货架")
			gm._capture_turn_boundary()   ## 模拟换货架后的回合边界快照
			var snap_c: Dictionary = SaveManager.get_last_snapshot().duplicate(true)
			gm._on_reset_turn_button_pressed()
			await _wait_until(func() -> bool: return Current.turn == "hero_turn" and Current.public_lock_array.is_empty())
			await get_tree().process_frame
			_check(BuffSystem.get_buff_instance(old_id) != null, "跨关已购 buff 管线重建成功（回退查原始配置）")
			_check(BuffSystem.get_buff_instance(bought_id) != null, "更早周期已购 buff 同样重建（多次跨关幂等）")
			_check(gm.buff_container.get_child_count() + gm.debuff_container.get_child_count() \
				== (snap_c.buffs.rows as Array).size(), "跨关重置后 buff 图标数与快照行数一致")
			_check(not gm.buff_json_data.has(old_row), "跨关重置后旧购行仍不入池（不重新刷出货架）")
			## 锚定断言用数值宽容比较：恢复路径的 buff_price int 归一化会把
			## 5.0 → 5 的类型漂移原地写进快照行（值相等、行为无感，见
			## _export_shop 存活引用 + restore 原地归一的既有约定），
			## Dictionary == 对 int/float 严格区分会误报；宽容比较仍能抓
			## 真回归（补拍快照/内容漂移）
			_check(_snap_equal(SaveManager.get_last_snapshot(), snap_c), "跨关重置后快照仍锚定不补拍")

	## ============ 封印重建静音回归（重置假性 "-N%" 飘字）============
	## 真实场景：ELITE 封印（type_seal_tongshun）生效，同边界 ALWAYS 掷点穿透
	## 封印使显示值变为 6（掷点值被快照捕获）；重置重建封印实例时 set_buff 的
	## 归零写入经 setter 产生 0-6=-6 非零 delta 弹字。修复 = 恢复全程静音窗口；
	## 本例同时验证显示值按快照写回（6），数值不丢。
	var seal_row: Dictionary = {}
	for row in gm.debuff_json_data:
		if str(row.get("debuff_id", "")) == "type_seal_tongshun":
			seal_row = row
			break
	_check(not seal_row.is_empty(), "前置：debuff 池含 type_seal_tongshun 配置行")
	if not seal_row.is_empty():
		var saved_muted: bool = Current.score_board_float_muted
		Current.score_board_float_muted = true   ## 前置写值/注册走静音窗口，不污染飘字计数
		BuffSystem.set_buff("pre_hero_turn", load(str(seal_row["debuff_res"])).new(seal_row, gm),
			BuffSystem.buff_type.ELITE)          ## 真实精英诅咒注册口径（ELITE + pre_hero_turn）
		Current.tongshun_percent = 6             ## 模拟同边界 ALWAYS 掷点穿透封印后的显示值
		gm._update_multiplier_dict("tongshun_percent", "add", 6)   ## 掷点双写口径：倍率表整列同步 +6
		Current.score_board_float_muted = saved_muted
		gm._capture_turn_boundary()
		var snap_d: Dictionary = SaveManager.get_last_snapshot().duplicate(true)
		gm._on_reset_turn_button_pressed()
		await _wait_until(func() -> bool: return Current.turn == "hero_turn" and Current.public_lock_array.is_empty())
		await get_tree().process_frame
		await get_tree().process_frame
		_check(BuffSystem.get_buff_instance("type_seal_tongshun") != null, "重置后封印实例重建成功")
		_check(Current._tongshun_percent == int(snap_d.run_state.tongshun_percent), "重置后同顺显示值按快照恢复（数值不丢）")
		_check(gm.tongshun_percent.text == str(int(snap_d.run_state.tongshun_percent)) + "%", "同顺 label 与恢复值同步")
		_check(_count_float_nodes(get_tree().root) == 0, "封印重建归零写入无飘字（静音窗口生效）")
		_check(_snap_equal(SaveManager.get_last_snapshot(), snap_d), "封印重置后快照仍锚定不补拍")
