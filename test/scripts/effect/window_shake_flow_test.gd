extends Node

## 窗口抖动回归（window-shake 定稿口径：击杀 + 爆档驻留两处接线，其余时刻不抖）
## 用法: godot --headless --path . res://test/scripts/effect/window_shake_flow_test.tscn
##
## 直进战局（跳过 splash/英雄选择 UI）：
##  1. 负向——初版接线经观感试听定稿移除的九类时刻（被扣血、掷骰波、精英/BOSS
##     落位、升级、过关、灼烧之地扣血、BOSS 出现、绝境免死、游戏结束）逐一触发，
##     断言零位移（spec「既有时刻明确不抖」）；
##  2. 负向——血瓶获得/使用零位移（spec 同上）+ 获得特效三重信号（potion-gain-fx）；
##  3. 正向——得分爆档驻留抖动全生命周期：进入 1000+ 起持续、预览收起/离开爆档止、
##     复位零漂移、非爆档不起（spec「得分爆档持续抖动」）；
##  4. 源码扫描——击杀挂点时序、点击攻击即停位置、接线面恰好两处无散落。
##  5. 血瓶获得特效（potion-gain-fx）——得分发放恰一次三重信号（图标弹跳 D2 /
##     进度条白闪 D3 / "+N" 飘字 D4，放大以中心为基点）、单波多瓶合并一次演出、
##     非发放路径（满瓶/读档直写/开局赠瓶）零触发、战场补给 N=1 触发一次。
##
## ⚠️ GDScript 协程陷阱三条：
##   1) 异步 helper 调用一律 await（不 await 的异步调用会挂起后立刻返回，
##      调用方提前继续——曾致测试静默早退）；
##   2) 协程返回值不能 `var x := coro()` 取用（解析期报错），并发采样用
##      fire-and-forget 探针（_start_probe 裸调用）+ 成员状态（_join_probe 取结果）。
##   3) 测试场景作为主场景启动时会被 change_scene 释放（current_scene 陷阱），
##      _ready 先摘除 current_scene 登记自保。

var _gm: Node2D
var _cam: Camera2D
var _passed := 0
var _failed := 0
var _errors: Array = []
var _probe_moved := false
var _probe_done := true

func _ready() -> void:
	## 自保：SceneManager.change_scene 会释放 get_tree().current_scene（= 本测试节点）。
	## 先摘除 current_scene 登记（其回退查 SceneManager.current_scene 亦为空 → 不释放），
	## 本节点作为 root 普通子节点存活，驱动整个测试流程。
	get_tree().current_scene = null
	await _boot_battle()
	await _run_all_tests()
	_wrap_up()

func _wrap_up() -> void:
	print("\n==================================================")
	print("  Total: %d | Passed: %d | Failed: %d" % [_passed + _failed, _passed, _failed])
	if _errors.size() > 0:
		print("  --- Failed ---")
		for err in _errors:
			print("  %s" % err)
	print("==================================================")
	get_tree().quit(1 if _failed > 0 else 0)

## 直进战局并等待首回合铺场完成（掷骰波 + 首回合结束回到 hero_turn）
func _boot_battle() -> void:
	Current.selected_hero = "soldier"
	await SceneTransition.transition_to(&"main", &"stage_start")
	_gm = Current.game_manager
	_cam = get_viewport().get_camera_2d()
	if _gm == null or _cam == null:
		print("[FLOW] ❌ 战局启动失败：game_manager=%s camera=%s" % [_gm, _cam])
		get_tree().quit(1)
		return
	var waited := 0.0
	while (Current.all_enemy_array.size() == 0 or Current.turn != "hero_turn") and waited < 25.0:
		await _wait(0.25)
		waited += 0.25
	await _await_settle()
	print("[FLOW] 战局就绪：场上史莱姆 %d 只，回合=%s" % [Current.all_enemy_array.size(), Current.turn])

func _run_all_tests() -> void:
	print("\n==================================================")
	print("  WindowShake Wiring Flow Test (Headless)")
	print("==================================================")

	## ---- 负向：九类移除时刻逐一断言零位移 ----
	await _neg_dice_wave()
	await _neg_hp_damage()
	await _neg_potion()
	await _neg_scorched_earth()
	await _neg_elite_move()
	await _neg_death_immunity()
	await _neg_level_up()
	await _neg_stage_clear()
	await _neg_boss_announce()

	## ---- 正向：得分爆档驻留抖动全生命周期 ----
	await _pos_sustained_score_zone()

	## ---- 正向：血瓶获得特效（potion-gain-fx）：单波多瓶合并 + 非发放路径零触发 ----
	await _fx_potion_gain()

	## ---- 负向：游戏结束（最后执行：置 paused + 弹结算）----
	await _neg_game_over()

	## ---- 源码扫描：击杀挂点 / 点击即停位置 / 接线面审计 ----
	_source_scan_hooks()
	_source_scan_negatives()

## 负向：掷骰波（史莱姆批量生成）不抖
func _neg_dice_wave() -> void:
	_gm._pre_create_slime()
	_start_probe(1.6)
	await _gm._create_slime()
	var observed: Dictionary = await _join_probe()
	_check("掷骰波不抖：批量生成时刻零位移（试听定稿移除）", not observed["moved"] and await _await_settle())

## 负向：被扣血（damage>0 与 damage=0）不抖
func _neg_hp_damage() -> void:
	var saved_defense: int = Current.player_defense
	var saved_hp: int = Current.player_hp
	## damage=0（防御拉满）
	Current.player_defense = 999
	_start_probe(0.4)
	_gm._apply_hp_damage()
	var still: Dictionary = await _join_probe()
	## damage>0（防御归零，场上史莱姆 ≥3）
	Current.player_defense = 0
	_start_probe(0.8)
	_gm._apply_hp_damage()
	var damaged: Dictionary = await _join_probe()
	_check("被扣血不抖：damage>0 与零伤害均零位移（HP 条局部反馈保留）",
		not still["moved"] and not damaged["moved"] and Current.player_hp < saved_hp
		and await _await_settle())
	Current.player_defense = saved_defense

## 负向：血瓶获得 / 使用不抖 + 获得特效三重信号（potion-gain-fx task 3.2）
func _neg_potion() -> void:
	Current.potion_count = 0
	Current.potion_max = maxi(Current.potion_max, 3)
	Current.score_heal_accumulated = 0
	Current.once_total_score = Current.score_heal_threshold
	_start_probe(0.6)
	## 特效观察前置：白闪基准色 + 弹跳基点基准 + 飘字快照（diff 口径防跨用例残留计数污染）
	var progress: TextureProgressBar = _gm.get_node("round_process_bar/blood_bottle_progress")
	var progress_orig: Color = progress.modulate
	var icon_rect: TextureRect = _gm.get_node("round_process_bar/scale_wrapper/TextureRect2")
	var pivot_before: Vector2 = icon_rect.pivot_offset
	var floats_before := _floats_snapshot()
	_gm._apply_score_heal()
	## 得分发放触发获得特效恰一次（发放同帧恰新增 1 个数量飘字）
	var new_floats := _floats_new_since(floats_before)
	_check("得分发放：获得特效恰一次（同帧恰新增 1 个数量飘字）",
		Current.potion_count == 1 and new_floats.size() == 1)
	## 数量飘字参数（D4，创建后立即断言——飘字 0.6s 生涯自毁，不可在探针窗后读取）：
	## +1 文本 / 血瓶图标注入 / 淡出自毁 / 固定垂直上飘
	if new_floats.size() == 1:
		var fx: Node = new_floats[0]
		var fx_label: Label = fx.get_node_or_null("Label")
		_check("数量飘字：+1 文本带血瓶图标注入且淡出自毁",
			fx_label != null and fx_label.text == "+1"
			and fx.get("icon_texture") != null and fx.get("auto_free") == true)
		_check("数量飘字：固定垂直上飘（无随机横漂、零重力）",
			fx.get("velocity") is Vector2 and fx.velocity.x == 0 and fx.velocity.y < 0
			and fx.get("gravity") == Vector2.ZERO)
	## 采样窗内抓弹跳峰值/白闪峰值/中心漂移/进度落定时刻（与位移探针并发；
	## 0.35s 覆盖 pop 0.12s / 白闪 0.25s / 冻结落定点）
	var peak: Dictionary = await _sample_potion_fx(icon_rect, progress, 0.35)
	_check("图标弹跳（D2）：内层 TextureRect 弹起后归 1 复原",
		peak["icon_max_scale"] > 1.4 and icon_rect.scale == Vector2.ONE)
	_check("图标弹跳以中心为基点：放大期间视觉中心不动、基点复原",
		peak["center_max_drift"] < 1.0 and icon_rect.pivot_offset == pivot_before)
	_check("进度满值冻结：发放填满后保持满值（value=max）到白闪结束（≈0.25s）",
		peak["frozen_value"] > 0 and peak["frozen_value"] == peak["frozen_max"]
		and peak["settle_at"] >= 0.2)
	_check("进度冻结落定：闪后落定真实值（0/新阈值）",
		absf(progress.value - 0.0) < 0.001 and absf(progress.max_value - Current.score_heal_threshold) < 0.001)
	_check("进度条白闪（D3）：亮白后复原", peak["flash_max_r"] > 1.5 and progress.modulate == progress_orig)
	var granted: Dictionary = await _join_probe()
	_check("血瓶获得不抖（得分回血达阈值）",
		Current.potion_count == 1 and not granted["moved"] and await _await_settle())
	Current.player_hp = maxi(Current.player_hp - 1, 0)
	var hp_before: int = Current.player_hp
	_start_probe(0.6)
	_gm._on_potion_button_pressed()
	var used: Dictionary = await _join_probe()
	_check("血瓶使用不抖（恢复 HP）",
		Current.potion_count == 0 and Current.player_hp == hp_before + 1
		and not used["moved"] and await _await_settle())
	## 等首个飘字淡出自毁（0.6s 生涯 + 余量），防后续用例快照计数污染
	await _wait(0.9)

## 负向：灼烧之地 pre_hero_turn 扣血不抖
func _neg_scorched_earth() -> void:
	var buff_rows: Array = _load_json("res://config/buff.json")
	var row: Dictionary = {}
	for r in buff_rows:
		if r.get("buff_id", "") == "scorched_earth":
			row = r
			break
	if row.is_empty():
		_check("灼烧之地 buff 元数据可加载", false)
		return
	var buff: Node2D = load(str(row["buff_res"])).new(row, _gm)
	buff.set_buff()
	Current.player_hp = 5
	_start_probe(0.8)
	buff._do_pre_hero_turn()
	var observed: Dictionary = await _join_probe()
	_check("灼烧之地扣血不抖：扣 1 HP 时刻零位移（试听定稿移除）",
		Current.player_hp == 4 and not observed["moved"] and await _await_settle())
	buff.clear_buff()
	buff.queue_free()

## 负向：精英/BOSS 移动落位不抖
func _neg_elite_move() -> void:
	var slimes: Array = Current.all_enemy_array
	if slimes.is_empty():
		_check("精英落位测试前置：场上存在史莱姆", false)
		return
	var promoted = slimes[0]
	promoted.is_elite = true
	Current.elite_slime_array.append(promoted)
	_start_probe(2.5)
	await _gm._move_elite_boss_slimes()
	var observed: Dictionary = await _join_probe()
	Current.elite_slime_array.erase(promoted)
	promoted.is_elite = false
	_check("精英/BOSS 落位不抖：移动落位完成时刻零位移（试听定稿移除）",
		not observed["moved"] and await _await_settle())

## 负向：绝境免死生效不抖
func _neg_death_immunity() -> void:
	Current.has_death_immunity = true
	Current.death_immunity_used = false
	Current.player_hp = 0
	_start_probe(0.8)
	_gm._pre_hero_turn_begin()
	var observed: Dictionary = await _join_probe()
	_check("绝境免死不抖：HP 恢复 1 的救场时刻零位移（试听定稿移除）",
		Current.player_hp == 1 and not observed["moved"]
		and not get_tree().paused and await _await_settle())

## 负向：升级不抖
func _neg_level_up() -> void:
	Current.hero_exp = Current.require_exp
	_start_probe(1.8)
	await _gm._check_and_level_up()
	var observed: Dictionary = await _join_probe()
	get_tree().paused = false
	_gm.level_up_ui.hide()
	Current.public_lock_array.erase("level_up_ui")
	_check("升级不抖：升级瞬间零位移（试听定稿移除）",
		not observed["moved"] and await _await_settle())

## 负向：过关结算弹出不抖
func _neg_stage_clear() -> void:
	_start_probe(6.5)
	await _gm._do_stage_clear_effect(1, 2, 3)
	var observed: Dictionary = await _join_probe()
	var was_paused: bool = get_tree().paused
	get_tree().paused = false
	_gm._hide_all_clear_stage_ui()
	_check("过关不抖：结算弹出全程零位移（试听定稿移除）",
		not observed["moved"] and was_paused and await _await_settle())

## 负向：BOSS 出现公告不抖
func _neg_boss_announce() -> void:
	_start_probe(2.2)
	await _gm._spawn_boss_slime()
	var observed: Dictionary = await _join_probe()
	_check("BOSS 出现不抖：公告装配时刻零位移（试听定稿移除）",
		not observed["moved"] and await _await_settle())

## 负向：游戏结束不抖（最后执行：置 paused + 弹结算）
func _neg_game_over() -> void:
	Current.has_death_immunity = false
	Current.player_hp = 0
	_start_probe(0.9)
	_gm._pre_hero_turn_begin()
	var observed: Dictionary = await _join_probe()
	var was_paused: bool = get_tree().paused
	_check("游戏结束不抖：结算入口零位移（试听定稿移除）",
		not observed["moved"] and was_paused and await _await_settle())
	get_tree().paused = false

## 正向：得分爆档驻留抖动全生命周期
func _pos_sustained_score_zone() -> void:
	var skill_sys: Node = _gm.skill_system
	## 进入爆档：驻留起（两窗持续位移 = 驻留证明，一次性脉冲不可能覆盖两窗）
	skill_sys._reset_dice_panel()
	skill_sys._apply_score_visual(1200)
	var first: Dictionary = await _sample_shake(0.5)
	var second: Dictionary = await _sample_shake(0.5)
	_check("得分爆档驻留：进入 1000+ 燃烧区段起持续轻抖（两窗均见位移）",
		first["moved"] and second["moved"])
	## 停止路径一：预览面板收起（点击攻击后状态退出 / 离开棋盘均经此处兜底）
	skill_sys._reset_dice_panel()
	_check("爆档驻留停止（预览收起）：复位零漂移", await _await_settle())
	## 重进爆档后，停止路径二：预览离开爆档（zone<3 重渲染，无面板收起）
	skill_sys._apply_score_visual(1200)
	await _wait(0.2)
	skill_sys._apply_score_visual(500)
	_check("爆档驻留停止（预览离开爆档）：复位零漂移", await _await_settle())
	## 负向：非爆档分数不起抖
	skill_sys._reset_dice_panel()
	_start_probe(0.5)
	skill_sys._apply_score_visual(500)
	var low: Dictionary = await _join_probe()
	_check("非爆档分数（500）不抖", not low["moved"] and await _await_settle())

## ============================================================
## 源码扫描断言（击杀挂点时序 + 点击即停位置 + 接线面审计 + 负向零接线）
## ============================================================
func _source_scan_hooks() -> void:
	var ss_src := _read_file("res://scripts/skill_system.gd")

	## 击杀挂点（死亡+抖动同刻锚定 0.6s 节拍，slime-death-hit-frame design D4/D5）：
	## 门闸须同时含命中帧条件与 0.6s 节拍下限；die 起播位于门闸后；
	## 抖动位于 die 起播后（同刻）；击杀链不再有独立的 0.6s 手调等待
	var gate_idx := ss_src.find("not Current.attack_hit_frame_reached or")
	var beat_idx := ss_src.find("- gate_start_ms < 600")
	var die_play_idx := ss_src.find('animated_sprite_2d.play("die")')
	var kill_call_idx := ss_src.find('window_shake("heavy" if kill_shake_heavy else "medium")')
	_check("击杀挂点：0.6s 节拍门闸（含命中帧下限）后 die 起播、抖动与起播同刻",
		gate_idx >= 0 and beat_idx > gate_idx and die_play_idx > gate_idx
		and kill_call_idx > die_play_idx and ss_src.find("time_sleep(0.6)") < 0)

	## 命中帧门闸时序（slime-death-hit-frame）：play("die") 起播必须位于命中帧门闸
	## while 之后 → 结算点击瞬间不播死亡、命中帧不早死（spec「死亡动画起播于点击后0.6s节拍」）
	_check("命中帧门闸：die 起播位于门闸 while 之后（点击瞬间不早死）",
		gate_idx >= 0 and die_play_idx > gate_idx)

	## 命中帧信号置位（slime-death-hit-frame）：hero.gd 帧回调必须存在
	## attack 音效帧 → 命中标志的置位（门闸的信号源，漏配则门闸退到兜底放行）
	var hero_src := _read_file("res://scripts/hero.gd")
	var hero_frame_body := _extract_func_body(hero_src, "_on_animated_sprite_2d_frame_changed")
	_check("命中帧信号：hero.gd 帧回调存在 attack 音效帧置位命中标志",
		hero_frame_body.contains("Current.attack_hit_frame_reached = true"))

	## 点击攻击即停：驻留停止调用位于 skill_attack 入口（action_lock 之前 = 点击同帧）
	var attack_fn := ss_src.find("func skill_attack():")
	var stop_idx := ss_src.find("EffectManager.window_shake_sustained_stop()", attack_fn)
	var lock_idx := ss_src.find("Current.action_lock = true", attack_fn)
	_check("点击攻击即停：驻留停止调用位于 skill_attack 入口（action_lock 之前）",
		attack_fn >= 0 and stop_idx > attack_fn and lock_idx > stop_idx)

	## 接线面审计：定稿口径恰好两处接线（击杀一次性 + 爆档驻留起止），无散落
	var expected := {
		"res://scripts/skill_system.gd": {"one_shot": 1, "sustained": 1, "stop": 3},
		"res://scripts/game_manager.gd": {"one_shot": 0, "sustained": 0, "stop": 0},
		"res://scripts/buff/scorched_earth_buff.gd": {"one_shot": 0, "sustained": 0, "stop": 0},
	}
	var audit_ok := true
	for path in expected:
		var src := _read_file(path)
		var one_shot := src.count("EffectManager.window_shake(")
		var sustained := src.count("EffectManager.window_shake_sustained(")
		var stop := src.count("EffectManager.window_shake_sustained_stop()")
		var exp: Dictionary = expected[path]
		if one_shot != exp["one_shot"] or sustained != exp["sustained"] or stop != exp["stop"]:
			audit_ok = false
			_errors.append("接线数不符 %s：期望 %s 实际 one_shot=%d sustained=%d stop=%d"
				% [path, exp, one_shot, sustained, stop])
	_check("接线面审计：定稿恰好击杀一次性 + 爆档驻留起止，其余文件零接线", audit_ok)

	## 收口审计：scripts/ 下抖动家族引用仅存在于 skill_system 与入口定义处
	var allowed := {
		"scripts/skill_system.gd": true,
		"scripts/autoload/effect_manager.gd": true,
	}
	var stray: Array = []
	_scan_dir_for_shake("res://scripts", allowed, stray)
	_check("收口审计：scripts/ 无其他文件引用 window_shake 家族", stray.is_empty())

## 负向源码扫描：九类移除时刻 + 血瓶/商店/技能替换的函数体无抖动接线
func _source_scan_negatives() -> void:
	var gm_src := _read_file("res://scripts/game_manager.gd")
	var forbidden := [
		["_apply_hp_damage", "被扣血（试听定稿移除）"],
		["_create_slime", "掷骰波·批量生成（试听定稿移除）"],
		["_move_elite_boss_slimes", "精英/BOSS 落位（试听定稿移除）"],
		["_check_and_level_up", "升级（试听定稿移除）"],
		["_do_stage_clear_effect", "过关结算（试听定稿移除）"],
		["_spawn_boss_slime", "BOSS 出现公告（试听定稿移除）"],
		["_pre_hero_turn_begin", "绝境免死/游戏结束（试听定稿移除）"],
		["_apply_score_heal", "血瓶获得（得分回血）"],
		["_on_potion_button_pressed", "血瓶使用"],
		["_on_buff_shop_button_1_pressed", "商店购买·BUFF栏1"],
		["_on_buff_shop_button_2_pressed", "商店购买·BUFF栏2"],
		["_on_buff_shop_button_3_pressed", "商店购买·BUFF栏3"],
		["_on_shop_coin_skill_button_pressed", "商店购买·金币技能"],
		["_on_replace_skill_1_pressed", "技能替换·槽位1"],
		["_on_replace_skill_2_pressed", "技能替换·槽位2"],
		["_on_replace_skill_3_pressed", "技能替换·槽位3"],
		["_replace_coin_skill", "技能替换·落账"],
	]
	var all_clean := true
	for entry in forbidden:
		var body := _extract_func_body(gm_src, entry[0])
		if body == "" or body.contains("window_shake"):
			all_clean = false
			_errors.append("负向时刻含抖动接线或函数缺失: %s(%s)" % [entry[0], entry[1]])
	_check("game_manager 负向源码扫描：移除时刻与血瓶/商店/技能替换零接线", all_clean)
	## 灼烧之地（独立文件）函数体扫描
	var se_src := _read_file("res://scripts/buff/scorched_earth_buff.gd")
	var se_body := _extract_func_body(se_src, "_do_pre_hero_turn")
	_check("scorched_earth 负向源码扫描：pre_hero_turn 扣血零接线",
		se_body != "" and not se_body.contains("window_shake"))

## ============================================================
## 血瓶获得特效（potion-gain-fx）：单波多瓶合并 + 非发放路径零触发
## ============================================================
func _fx_potion_gain() -> void:
	## ---- 单波多瓶合并演出（task 3.2）：一次跨 2 阈值 → 恰一次特效、"+2" ----
	## 无溢出保留 buff 时溢出丢弃、单波只发 1 瓶——多瓶合并的前提是
	## 嗜血战意（blood_fury）在册，按真实 buff 行注册（set_pre_hero... 产线路径）
	var threshold_before: int = Current.score_heal_threshold
	var fury_buff: Node2D = _register_buff("blood_fury")
	Current.potion_count = 0
	Current.potion_max = maxi(Current.potion_max, 3)
	Current.score_heal_accumulated = 0
	var floats_before := _floats_snapshot()
	Current.once_total_score = threshold_before * 2 + Current.score_heal_threshold_increase
	_gm._apply_score_heal()
	var new_floats := _floats_new_since(floats_before)
	_check("单波多瓶：一次跨 2 阈值获得 2 瓶、阈值 +30",
		Current.potion_count == 2
		and Current.score_heal_threshold == threshold_before + 2 * Current.score_heal_threshold_increase)
	_check("单波多瓶合并：获得特效恰触发一次且数量飘字 +2",
		new_floats.size() == 1 and new_floats[0].get_node("Label").text == "+2")
	var icon_rect: TextureRect = _gm.get_node("round_process_bar/scale_wrapper/TextureRect2")
	_check("单波多瓶合并：图标弹跳归 1 复原（D2）",
		await _await_icon_settle(icon_rect))
	_cleanup_registered_buff(fury_buff)
	## 飘字生涯 0.6s + 余量，自毁后再进入边界用例（快照口径）
	await _wait(0.9)

	## ---- 血瓶已满不触发（task 3.3）----
	Current.potion_count = Current.potion_max
	Current.score_heal_accumulated = 0
	floats_before = _floats_snapshot()
	Current.once_total_score = Current.score_heal_threshold
	_gm._apply_score_heal()
	_check("血瓶已满不触发：无发放、无获得特效",
		Current.potion_count == Current.potion_max and _floats_new_since(floats_before).is_empty())
	## 满瓶分支会把累计值保留储备在阈值之上，显式清零防跨用例污染
	Current.score_heal_accumulated = 0
	Current.once_total_score = 0

	## ---- 读档恢复（_potion_count 直写）不触发（task 3.3）----
	Current.potion_count = 1
	floats_before = _floats_snapshot()
	Current._potion_count = 2  ## apply_run_state 同款直写恢复
	_check("读档恢复直写不触发：数量生效但无获得特效",
		Current._potion_count == 2 and _floats_new_since(floats_before).is_empty())

	## ---- 开局赠瓶（reset_run_state 内部直写）不触发（task 3.3）----
	floats_before = _floats_snapshot()
	Current.reset_run_state()
	_check("开局赠瓶不触发：_potion_count 直写 1 无获得特效",
		Current._potion_count == 1 and _floats_new_since(floats_before).is_empty())

	## ---- 战场补给触发获得特效一次（N=1，task 3.3）----
	var war_buff: Node2D = _register_buff("war_supply")
	Current.potion_count = 1
	floats_before = _floats_snapshot()
	_gm._apply_war_supply_heal()
	new_floats = _floats_new_since(floats_before)
	_check("战场补给：获得特效恰一次（+1）且发放 1 瓶",
		Current.potion_count == 2 and new_floats.size() == 1
		and new_floats[0].get_node("Label").text == "+1")
	_cleanup_registered_buff(war_buff)
	await _wait(0.9)

## ============================================================
## 血瓶特效观察工具
## ============================================================
## 按真实 buff 行注册进 BuffSystem 管线（game_manager._set_buff 同款产线路径）
func _register_buff(buff_id: String) -> Node2D:
	var row: Dictionary = {}
	for r in _load_json("res://config/buff.json"):
		if r.get("buff_id", "") == buff_id:
			row = r
			break
	if row.is_empty():
		_check("buff 元数据可加载: " + buff_id, false)
		return null
	var buff: Node2D = load(str(row["buff_res"])).new(row, _gm)
	BuffSystem.callv("set_" + str(row["buff_type"]), [buff, BuffSystem.buff_type.ALWAYS])
	return buff

## 撤销管线注册并回收 buff 实例与其图标（test 隔离清理）
func _cleanup_registered_buff(buff: Node2D) -> void:
	if buff == null:
		return
	for timing in BuffSystem.TIMINGS:
		for key in BuffSystem.LIFECYCLE_KEYS:
			BuffSystem.pipelines[timing][key].erase(buff)
	if buff.buff_texture != null and is_instance_valid(buff.buff_texture):
		buff.buff_texture.queue_free()
	buff.queue_free()

## 飘字实例快照（round_process_bar 下 float_number 脚本实例；auto_free 淡出自毁后消失）
func _floats_snapshot() -> Array:
	var out: Array = []
	for child in _gm.get_node("round_process_bar").get_children():
		var s = child.get_script()
		if s != null and s.resource_path.ends_with("float_number.gd"):
			out.append(child)
	return out

## 快照差分：新增的飘字实例（potion-gain-fx 触发计数口径）
func _floats_new_since(before: Array) -> Array:
	var out: Array = []
	for child in _floats_snapshot():
		if not before.has(child):
			out.append(child)
	return out

## 特效采样窗：采样窗内抓图标弹跳峰值、进度条白闪峰值、图标视觉中心漂移
## 与进度显示落定时刻（试听反馈「满值→白闪→再归零」的回归观测面）：
## - 中心漂移 = 弹跳放大期间图标几何中心的全局位移（以中心为基点时恒为 ~0）
## - 冻结基准 = 首个采样（发放+填条同帧完成，首样即冻结满值态 value=max），
##   此后首次偏离即落定时刻（应 ≈ 白闪结束 0.25s 而非发放同帧）
func _sample_potion_fx(icon_rect: TextureRect, progress: TextureProgressBar, window: float) -> Dictionary:
	var icon_max := icon_rect.scale.x
	var flash_max := progress.modulate.r
	var center0: Vector2 = icon_rect.get_global_transform() * (icon_rect.size / 2)
	var center_max_drift := 0.0
	var frozen_value := progress.value
	var frozen_max := progress.max_value
	var settle_at := -1.0
	var elapsed := 0.0
	const STEP := 0.02
	while elapsed < window:
		await _wait(STEP)
		elapsed += STEP
		icon_max = maxf(icon_max, icon_rect.scale.x)
		flash_max = maxf(flash_max, progress.modulate.r)
		var drift: Vector2 = icon_rect.get_global_transform() * (icon_rect.size / 2) - center0
		center_max_drift = maxf(center_max_drift, drift.length())
		if settle_at < 0 and (progress.value != frozen_value or progress.max_value != frozen_max):
			settle_at = elapsed
	return {
		"icon_max_scale": icon_max, "flash_max_r": flash_max,
		"center_max_drift": center_max_drift,
		"frozen_value": frozen_value, "frozen_max": frozen_max,
		"settle_at": settle_at,
	}

## 等图标弹跳 tween 走完并断言复原（pop 全程 0.12s + 余量）
func _await_icon_settle(icon_rect: TextureRect) -> bool:
	await _wait(0.2)
	return icon_rect.scale == Vector2.ONE

## ============================================================
## 工具函数
## ============================================================
func _check(name: String, ok: bool) -> void:
	if ok:
		_passed += 1
		print("  PASS: ", name)
	else:
		_failed += 1
		_errors.append(name)
		print("  FAIL: ", name)

## 暂停容忍计时（process_always=true：paused 窗口内照常走表）
func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true).timeout

## 抖动观察窗（直取型）：window 秒内采样 offset，返回是否发生位移
func _sample_shake(window: float) -> Dictionary:
	var moved := false
	var elapsed := 0.0
	const STEP := 0.02
	while elapsed < window:
		await _wait(STEP)
		elapsed += STEP
		if _cam.offset != Vector2.ZERO:
			moved = true
	return {"moved": moved, "offset": _cam.offset}

## 后台位移探针（fire-and-forget 协程：裸调用挂起即返回，采样结果存成员，
## 供与异步被测流程并发运行，_join_probe 取结果）
func _start_probe(window: float) -> void:
	_probe_moved = false
	_probe_done = false
	var elapsed := 0.0
	const STEP := 0.02
	while elapsed < window:
		await _wait(STEP)
		elapsed += STEP
		if _cam.offset != Vector2.ZERO:
			_probe_moved = true
	_probe_done = true

## 等后台探针窗口走完并取结果
func _join_probe() -> Dictionary:
	while not _probe_done:
		await _wait(0.02)
	return {"moved": _probe_moved, "offset": _cam.offset}

## 等待相机归位并保持稳定（用例间收尾）
func _await_settle() -> bool:
	var waited := 0.0
	while _cam.offset != Vector2.ZERO and waited < 2.0:
		await _wait(0.02)
		waited += 0.02
	if _cam.offset != Vector2.ZERO:
		return false
	for i in 3:
		await _wait(0.02)
		if _cam.offset != Vector2.ZERO:
			return false
	return true

func _load_json(path: String) -> Array:
	var text := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_ARRAY:
		return []
	return parsed

func _read_file(path: String) -> String:
	return FileAccess.get_file_as_string(path)

## 提取函数体（从 "func <name>" 起到下一个顶级 "func " 或文件尾）
func _extract_func_body(src: String, func_name: String) -> String:
	var header := "func %s(" % func_name
	var start := src.find(header)
	if start < 0:
		return ""
	var next_func := src.find("\nfunc ", start + header.length())
	if next_func < 0:
		next_func = src.length()
	return src.substr(start, next_func - start)

## 递归扫描目录下 .gd 文件是否含抖动家族引用（allowed 之外的即散落）
func _scan_dir_for_shake(dir_path: String, allowed: Dictionary, out: Array) -> void:
	var da := DirAccess.open(dir_path)
	if da == null:
		return
	da.list_dir_begin()
	var name := da.get_next()
	while name != "":
		var full := dir_path + "/" + name
		if da.current_is_dir():
			if not name.begins_with("."):
				_scan_dir_for_shake(full, allowed, out)
		elif name.ends_with(".gd"):
			var rel := full.replace("res://", "")
			if not allowed.has(rel):
				if FileAccess.get_file_as_string(full).contains("window_shake"):
					out.append(rel)
		name = da.get_next()
	da.list_dir_end()
