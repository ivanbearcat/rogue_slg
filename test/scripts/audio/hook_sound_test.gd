extends Node

## 战局反馈挂点观察（sfx-feedback-hookup task 7.3 自查素材,命令行无头运行）
## 用法: godot --headless --path . res://test/scripts/audio/hook_sound_test.tscn
##
## 观察：阶梯扣血（有/无扣血两态）、debuff 直写扣血、读档式直写灌入无声、
## 赋能火把循环全生命周期（开启/施放复位停止/取消赋能停止）。
## 时序：进战局 → 发 run_end(fail) 弹结算（战局管线随暂停停滞）→
## 观察块全程同步无 await（GDScript 单线程,并发回合管线无法在块内插入,
## 各断言紧邻其观测调用做快照,天然免竞态）。
## 无声断言 = 扫描一次性音效池内 damage_taken/potion_gain 占用槽计数；
## 循环断言 = AudioManager 专用循环播放器状态。

var _gm: Node2D


func _ready() -> void:
	get_tree().current_scene = null  ## 挂具自保：change_scene 释放原生 current_scene 会挂死协程
	_run_hook_test()


## 池内某音效键的占用槽计数（启动过且未被抢槽的实例）
func _pool_hits(key: String) -> int:
	var count := 0
	for p in AudioManager._sfx_pool:
		if p.stream == AudioManager.SOUNDS[key]:
			count += 1
	return count


func _fail(step: String, detail: String) -> void:
	print("[HOOK-TEST] FAIL ", step, ": ", detail)
	get_tree().quit(1)


func _run_hook_test() -> void:
	print("[HOOK-TEST] === 战局反馈挂点观察开始 ===")
	SceneManager.change_scene(&"hero_select")
	await get_tree().create_timer(1.0).timeout
	var hs := SceneManager.current_scene
	if hs == null or hs.name != &"HeroSelect":
		_fail("0", "期望 HeroSelect")
		return
	hs._on_confirm_pressed()
	await get_tree().create_timer(12.0).timeout
	_gm = Current.game_manager
	if _gm == null or _gm.name != &"game_manager":
		_fail("0", "未进入战局")
		return
	## 弹失败结算：run 收口,回合管线随暂停停滞
	EventBus.event_emit("run_end", ["fail"])
	await get_tree().create_timer(1.0).timeout
	if Current.game_manager == null:
		_fail("0", "结算弹出后 game_manager 引用丢失")
		return
	## ===== 同步观察块开始（块内零 await,免竞态）=====
	var keep_defense: int = Current.player_defense
	var keep_iron: int = Current.iron_stomach_reduction
	var keep_hp: int = Current.player_hp
	var keep_max_hp: int = Current.max_hp
	var keep_once: int = Current.once_total_score
	var keep_power: int = Current.power
	var keep_power_skill: int = Current.power_skill
	## 阶梯扣血（真实盘面史莱姆数）：防御/铁胃清零 → damage = ceil(count/3) ≥ 1
	Current.player_defense = 0
	Current.iron_stomach_reduction = 0
	var expected_damage: int = _gm._get_pending_hp_damage()
	Current.max_hp = 10
	Current.player_hp = 10
	var hits_before := _pool_hits("damage_taken")
	var hp_before := Current.player_hp
	_gm._apply_hp_damage()
	if expected_damage > 0:
		if _pool_hits("damage_taken") != hits_before + 1 \
				or Current.player_hp != maxi(0, hp_before - expected_damage):
			_fail("1", "阶梯扣血掉血音缺失 hp=%s expected=%s" % [Current.player_hp, expected_damage])
			return
		print("[HOOK-TEST] OK 1: 阶梯扣血实际发生（真实盘面 %d 只,damage=%d）→ 一声 damage_taken"
			% [Current.all_enemy_array.size(), expected_damage])
	else:
		## 盘面无史莱姆时本分支天然无扣血：仍必须无声
		if _pool_hits("damage_taken") != hits_before:
			_fail("1", "damage=0 时误发声")
			return
		print("[HOOK-TEST] OK 1: 盘面无史莱姆（damage=0）→ 无声（口径正确）")
	## 无扣血不发声：防御拉满 → damage=0
	Current.player_hp = 10
	Current.player_defense = 999
	var hits_mid := _pool_hits("damage_taken")
	var hp_mid := Current.player_hp
	_gm._apply_hp_damage()
	if _pool_hits("damage_taken") != hits_mid or Current.player_hp != hp_mid:
		_fail("2", "无扣血时误发声")
		return
	print("[HOOK-TEST] OK 2: 无扣血（damage=0）→ 无声")
	## debuff 直写扣血：last_stand 空攻惩罚（once_total_score=0 → hp-1+音）
	Current.player_hp = 10
	Current.once_total_score = 0
	var hits_ls := _pool_hits("damage_taken")
	var hp_ls := Current.player_hp
	var ls_buff := preload("res://scripts/buff/last_stand_buff.gd").new()
	ls_buff.process_buff()
	if _pool_hits("damage_taken") != hits_ls + 1 or Current.player_hp != hp_ls - 1:
		_fail("3", "last_stand 空攻扣血音缺失 hp=%s" % Current.player_hp)
		return
	print("[HOOK-TEST] OK 3: last_stand debuff 直写扣血 → 一声 damage_taken")
	## debuff 直写扣血：scorched_earth pre_hero_turn（hp>2 → hp-1+音）
	Current.player_hp = 10
	var hits_se := _pool_hits("damage_taken")
	var hp_se := Current.player_hp
	var se_buff: Buff = preload("res://scripts/buff/scorched_earth_buff.gd").new()
	se_buff.buff_texture = PanelContainer.new()
	add_child(se_buff.buff_texture)
	BuffSystem._current_timing = "pre_hero_turn"
	se_buff.process_buff()
	if _pool_hits("damage_taken") != hits_se + 1 or Current.player_hp != hp_se - 1:
		_fail("4", "scorched_earth 扣血音缺失 hp=%s" % Current.player_hp)
		return
	print("[HOOK-TEST] OK 4: scorched_earth debuff 直写扣血 → 一声 damage_taken")
	## 读档式直写灌入（不经任何挂点）→ 无声
	Current.player_hp = 5
	Current.potion_count = 3
	if _pool_hits("damage_taken") != hits_se + 1 or _pool_hits("potion_gain") != 0:
		_fail("5", "直写灌入误触发反馈音")
		return
	print("[HOOK-TEST] OK 5: 直写灌入（读档同径）→ 无声")
	## 赋能火把循环全生命周期（真实 skill_1_ui 实例）
	var skill_ui: MarginContainer = null
	for node in get_tree().root.find_children("*", "MarginContainer", true, false):
		var s = node.get_script()
		if s != null and str(s.resource_path).ends_with("skill_1_ui.gd"):
			skill_ui = node
			break
	if skill_ui == null:
		_fail("6", "找不到 skill_1_ui 实例")
		return
	var lp: AudioStreamPlayer = AudioManager._loop_sfx_player
	Current.power = 2
	skill_ui.skill_1_button.button_pressed = true
	skill_ui._skill_power_up(1)
	if Current.power_skill != 1 or not lp.playing or AudioManager._loop_sfx_key != "torch_loop":
		_fail("6", "赋能未开启火把循环 key=" + AudioManager._loop_sfx_key)
		return
	print("[HOOK-TEST] OK 6a: 能量注入瞬间 → 火把循环开启")
	EventBus.event_emit("skill_power_reset")
	if lp.playing or AudioManager._loop_sfx_key != "":
		_fail("6", "施放耗能复位后循环未停")
		return
	print("[HOOK-TEST] OK 6b: 施放耗能复位 → 循环停止")
	Current.power = 2
	skill_ui.skill_1_button.button_pressed = true
	skill_ui._skill_power_up(1)
	skill_ui.skill_1_button.button_pressed = false
	skill_ui._skill_power_up(1)
	if Current.power_skill != 0 or lp.playing or AudioManager._loop_sfx_key != "":
		_fail("7", "取消赋能后循环未停 power_skill=" + str(Current.power_skill))
		return
	print("[HOOK-TEST] OK 7: 再次按压取消赋能 → 循环停止")
	## 还原现场
	Current.player_defense = keep_defense
	Current.iron_stomach_reduction = keep_iron
	Current.player_hp = keep_hp
	Current.max_hp = keep_max_hp
	Current.once_total_score = keep_once
	Current.power = keep_power
	Current.power_skill = keep_power_skill
	BuffSystem._current_timing = ""
	print("[HOOK-TEST] === 战局反馈挂点观察全部通过 ===")
	get_tree().quit(0)
