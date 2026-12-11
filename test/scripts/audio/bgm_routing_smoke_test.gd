extends Node

## ============================================================
## 场景 BGM 调度冒烟（add-scene-bgm task 3.5，headless 驱动真实入场路径）
## 用法: godot --headless --path . res://test/scripts/audio/bgm_routing_smoke_test.tscn
##
## 冒烟矩阵（三条入场路径 × 关卡类型 + 在场动态切曲，流经真实场景与锁流程）：
##   A 新开局第 1 关            → 常规曲
##   A2 普通关战斗中出生精英     → 精英曲；死亡收口 → 常规曲
##   E 精英关（第 3 关）         → 开场精英曲；击杀 → 常规曲；留档后读档回精英在场局面 → 精英曲
##   D 过关 11 → 12（商店关闭后）→ 最终BOSS曲（商店打开时切商店曲；BOSS 在场守卫不动）
##   B 主菜单"继续"读档第 12 关  → 最终BOSS曲（按存档关卡选曲）
##   C 结算"再玩一次"重开        → 第 1 关常规曲（非上局最终曲；选人直入补播首页曲）
## 顺带覆盖：主菜单双声（首页+风声淡入）/ 选人延续 / 风声仅主菜单（战局停风）/
## BGM 运行时置循环。
##
## 无头环境听不到声音，用 _bgm_player.stream 与预期资源同实例比对判定选曲。
## save.bin 备份/还原：本测试落盘与清档均走真实存档槽，前后夹层保护用户既有存档。
## ============================================================

const PATH_HOME := "res://audio/bgm/首页.ogg" # NO_TRANSLATE 资源路径
const PATH_WIND := "res://audio/bgm/风.ogg" # NO_TRANSLATE 资源路径
const PATH_NORMAL := "res://audio/bgm/常规.ogg" # NO_TRANSLATE 资源路径
const PATH_BOSS := "res://audio/bgm/精英或小BOSS.ogg" # NO_TRANSLATE 资源路径
const PATH_SHOP := "res://audio/bgm/商店.ogg" # NO_TRANSLATE 资源路径
const PATH_FINAL := "res://audio/bgm/最终BOSS.ogg" # NO_TRANSLATE 资源路径

## 备份档路径（与 SAVE_PATH 同目录，测试后还原并删除）
const BACKUP_PATH := "user://save.bin.bgmsmoke_backup"


func _ready() -> void:
	## 挂具自保（bgm_restore_flow_test 同款）：change_scene 会释放原 current_scene
	get_tree().current_scene = null
	_run_smoke()


func _run_smoke() -> void:
	print("[BGM-SMOKE] === 场景 BGM 调度冒烟开始 ===")
	_backup_save()
	## ---------- 1. 主菜单双声：首页曲 + 风声淡入 ----------
	SceneManager.change_scene(&"splash")
	await get_tree().create_timer(0.8).timeout
	if not _expect_bgm(PATH_HOME, "1a 主菜单首页曲"):
		return
	var ambient: AudioStreamPlayer = AudioManager._ambient_player
	if ambient.stream == null or not ambient.playing:
		print("[BGM-SMOKE] FAIL 1b: 主菜单风声未在播")
		_quit(1)
		return
	if ambient.stream != load(PATH_WIND):
		print("[BGM-SMOKE] FAIL 1b: 主菜单风声流不符")
		_quit(1)
		return
	var v := ambient.volume_db
	if v <= AudioManager.AMBIENT_FADE_FLOOR_DB or v >= AudioManager.AMBIENT_VOLUME_DB:
		print("[BGM-SMOKE] FAIL 1b: 风声非淡入插入（硬切/无渐强）v=", v)
		_quit(1)
		return
	print("[BGM-SMOKE] OK 1: 主菜单双声（首页曲 + 风声淡入 v=", v, "）")
	## ---------- 2. 选人延续：旋律不中断，风声淡出停止 ----------
	SceneManager.change_scene(&"hero_select")
	await get_tree().create_timer(0.5).timeout
	if not _expect_bgm(PATH_HOME, "2a 选人旋律延续"):
		return
	await get_tree().create_timer(1.2).timeout
	if ambient.playing or ambient.stream != null:
		print("[BGM-SMOKE] FAIL 2b: 离开主菜单后风声未淡出停止")
		_quit(1)
		return
	print("[BGM-SMOKE] OK 2: 选人延续 + 风声淡出停止")
	## ---------- 3. 新开局第 1 关 → 常规曲 ----------
	var hs: Node = SceneManager.current_scene
	hs._on_confirm_pressed()
	if not await _wait_battle_ready("3"):
		return
	if not _expect_bgm(PATH_NORMAL, "3a 新开局第 1 关常规曲"):
		return
	if not AudioManager._bgm_player.stream.loop:
		print("[BGM-SMOKE] FAIL 3b: BGM 播前未运行时置循环")
		_quit(1)
		return
	if ambient.playing or ambient.stream != null:
		print("[BGM-SMOKE] FAIL 3c: 进战局后风声未停止（风仅主菜单）")
		_quit(1)
		return
	print("[BGM-SMOKE] OK 3: 新开局第 1 关常规曲 + 停风声 + 运行时循环")
	## ---------- 3b. 普通关战斗中出生精英 → 切精英曲 ----------
	var gm: Node = Current.game_manager
	await gm._spawn_elite_slime()
	if not _expect_bgm(PATH_BOSS, "3b 普通关出生精英即切精英曲"):
		return
	print("[BGM-SMOKE] OK 3b: 普通关在场精英切精英曲")
	## ---------- 3c. 精英死亡收口 → 回常规曲（真实死亡路径：die 动画播完 → 离场回调）----------
	var elite: Node = Current.elite_slime_array[0]
	elite.animated_sprite_2d.play("die")
	var gone := await _wait_until(func() -> bool:
		return Current.elite_slime_array.is_empty(), 6.0)
	if not gone:
		print("[BGM-SMOKE] FAIL 3c: 精英死亡动画后未离场")
		_quit(1)
		return
	if not _expect_bgm(PATH_NORMAL, "3c 精英被击杀回常规曲"):
		return
	print("[BGM-SMOKE] OK 3c: 击杀后回常规曲")
	## ---------- 3.1 精英关（第 3 关）：开场精英曲 + 在场复核读档 ----------
	Current._count_stage = 2
	gm._on_stage_clear_button_pressed()
	var shop3 := await _wait_until(func() -> bool:
		return get_tree().paused and gm.shop_ui.visible, 6.0)
	if not shop3:
		print("[BGM-SMOKE] FAIL 3.1a: 商店未打开")
		_quit(1)
		return
	gm._on_shop_next_level_button_pressed()
	var cleared3 := await _wait_until(func() -> bool:
		return not ("stage_transition" in Current.public_lock_array), 20.0)
	if not cleared3 or Current.count_stage != 3:
		print("[BGM-SMOKE] FAIL 3.1a: 进第 3 关未完成 stage=", Current.count_stage)
		_quit(1)
		return
	if not _expect_bgm(PATH_BOSS, "3.1b 精英关开场精英曲"):
		return
	if Current.elite_slime_array.is_empty():
		print("[BGM-SMOKE] FAIL 3.1b: 精英关精英未在场")
		_quit(1)
		return
	print("[BGM-SMOKE] OK 3.1: 精英关开场精英曲（精英在场）")
	## 留档：第 3 关精英在场的回合边界快照（供 3.3 在场复核读档）
	gm._capture_turn_boundary()
	if not SaveManager.flush_to_disk():
		print("[BGM-SMOKE] FAIL 3.2: 落盘失败")
		_quit(1)
		return
	var stage3_data := SaveManager.read_save_data()
	if stage3_data.is_empty() or int(stage3_data.meta.stage) != 3:
		print("[BGM-SMOKE] FAIL 3.2: 存档关卡非 3")
		_quit(1)
		return
	## 击杀精英 → 回常规曲
	var elite3: Node = Current.elite_slime_array[0]
	elite3.animated_sprite_2d.play("die")
	var gone3 := await _wait_until(func() -> bool:
		return Current.elite_slime_array.is_empty(), 6.0)
	if not gone3:
		print("[BGM-SMOKE] FAIL 3.2b: 精英关精英未离场")
		_quit(1)
		return
	if not _expect_bgm(PATH_NORMAL, "3.2c 精英关精英被击杀回常规曲"):
		return
	print("[BGM-SMOKE] OK 3.2: 精英关击杀后回常规曲")
	## ---------- 3.3 读档到精英在场的战局 → 恢复后复核切精英曲 ----------
	SaveManager.begin_restore(stage3_data)
	SceneManager.preload_scene(&"main")
	await SceneTransition.transition_to(&"main", &"stage_start")
	if not await _wait_battle_ready("3.3"):
		return
	if Current.count_stage != 3:
		print("[BGM-SMOKE] FAIL 3.3a: 读档关卡非 3 stage=", Current.count_stage)
		_quit(1)
		return
	if Current.elite_slime_array.is_empty():
		print("[BGM-SMOKE] FAIL 3.3b: 读档后精英未在场恢复")
		_quit(1)
		return
	if not _expect_bgm(PATH_BOSS, "3.3c 读档到精英在场播精英曲"):
		return
	print("[BGM-SMOKE] OK 3.3: 读档按恢复后在场情况选曲")
	gm = Current.game_manager
	## ---------- 4. 过关 11 → 12：商店打开切商店曲，关闭后进最终曲 ----------
	Current._count_stage = 11
	gm._on_stage_clear_button_pressed()
	var shop_shown := await _wait_until(func() -> bool:
		return get_tree().paused and gm.shop_ui.visible, 6.0)
	if not shop_shown:
		print("[BGM-SMOKE] FAIL 4a: 商店未打开")
		_quit(1)
		return
	if not _expect_bgm(PATH_SHOP, "4a 商店打开切商店曲"):
		return
	gm._on_shop_next_level_button_pressed()
	var cleared := await _wait_until(func() -> bool:
		return not ("stage_transition" in Current.public_lock_array), 20.0)
	if not cleared or Current.count_stage != 12:
		print("[BGM-SMOKE] FAIL 4b: 过关切换未完成 stage=", Current.count_stage)
		_quit(1)
		return
	if Current.boss_slime_array.is_empty():
		print("[BGM-SMOKE] FAIL 4c: 最终关 BOSS 未在场（守卫断言失去意义）")
		_quit(1)
		return
	if not _expect_bgm(PATH_FINAL, "4d 过关 11→12 商店关闭后最终BOSS曲（BOSS 在场守卫不动）"):
		return
	print("[BGM-SMOKE] OK 4: 商店开关切换 + 过关进下一关选曲 + 最终关不随在场切换")
	## ---------- 5. 读档第 12 关 → 最终BOSS曲（按存档关卡选曲）----------
	gm._capture_turn_boundary()
	if not SaveManager.flush_to_disk():
		print("[BGM-SMOKE] FAIL 5a: 落盘失败")
		_quit(1)
		return
	var data := SaveManager.read_save_data()
	if data.is_empty() or int(data.meta.stage) != 12:
		print("[BGM-SMOKE] FAIL 5a: 存档关卡非 12 stage=", data.get("meta", {}).get("stage"))
		_quit(1)
		return
	SaveManager.begin_restore(data)
	SceneManager.preload_scene(&"main")
	await SceneTransition.transition_to(&"main", &"stage_start")
	if not await _wait_battle_ready("5"):
		return
	if Current.count_stage != 12:
		print("[BGM-SMOKE] FAIL 5b: 读档关卡非 12 stage=", Current.count_stage)
		_quit(1)
		return
	if not _expect_bgm(PATH_FINAL, "5c 读档第 12 关最终BOSS曲"):
		return
	print("[BGM-SMOKE] OK 5: 读档恢复按存档关卡选曲")
	## ---------- 6. 结算"再玩一次"重开 → 第 1 关常规曲（非上局最终曲）----------
	EventBus.event_emit("run_end", ["fail"])
	await get_tree().create_timer(1.0).timeout
	if AudioManager._bgm_player.playing or AudioManager._bgm_player.stream != null:
		print("[BGM-SMOKE] FAIL 6a: 结算弹出后 BGM 未停")
		_quit(1)
		return
	var battle: Node = SceneManager.current_scene
	var settlement: Node = battle.get_node("end_settlement_ui")
	settlement._on_again_pressed()
	var back := await _wait_until(func() -> bool:
		return SceneManager.current_scene != null \
			and SceneManager.current_scene.name == &"HeroSelect", 6.0)
	if not back:
		print("[BGM-SMOKE] FAIL 6b: 再玩一次未回选人画面")
		_quit(1)
		return
	## deferred 挂载后 _ready 才会补播，等挂载完成再断言
	await get_tree().create_timer(0.5).timeout
	if not _expect_bgm(PATH_HOME, "6c 选人直入补播首页曲"):
		return
	SceneManager.current_scene._on_confirm_pressed()
	if not await _wait_battle_ready("6"):
		return
	if not _expect_bgm(PATH_NORMAL, "6d 再玩一次重开第 1 关常规曲（非上局最终曲）"):
		return
	print("[BGM-SMOKE] OK 6: 结算再玩一次 → 重开常规曲 + 选人补播")
	print("[BGM-SMOKE] === 场景 BGM 调度冒烟全部通过 ===")
	_quit(0)


## 断言当前 BGM 流与预期路径同实例
func _expect_bgm(expected_path: String, case_id: String) -> bool:
	var player: AudioStreamPlayer = AudioManager._bgm_player
	var expected: AudioStream = load(expected_path)
	if player.stream != expected or not player.playing:
		print("[BGM-SMOKE] FAIL ", case_id, "：BGM=",
			player.stream.resource_path if player.stream != null else "null",
			" playing=", player.playing, "，期望 ", expected_path)
		_quit(1)
		return false
	print("[BGM-SMOKE] OK ", case_id)
	return true


## 等待战局场景就绪（转场/开场演出完成，BGM 已切）
func _wait_battle_ready(case_id: String) -> bool:
	var ready := await _wait_until(func() -> bool:
		return SceneManager.current_scene != null \
			and SceneManager.current_scene.name == &"game_manager", 12.0)
	if not ready:
		print("[BGM-SMOKE] FAIL ", case_id, ": 战局场景未就绪")
		_quit(1)
		return false
	await get_tree().create_timer(1.5).timeout
	return true


func _wait_until(cond: Callable, timeout: float) -> bool:
	var t := 0.0
	while t < timeout:
		if cond.call():
			return true
		await get_tree().create_timer(0.1).timeout
		t += 0.1
	return cond.call()


## ---------- 用户存档夹层保护 ----------

func _backup_save() -> void:
	if FileAccess.file_exists("user://save.bin"):
		var bytes := FileAccess.get_file_as_bytes("user://save.bin")
		var f := FileAccess.open(BACKUP_PATH, FileAccess.WRITE)
		f.store_buffer(bytes)
		f = null


func _restore_save() -> void:
	if FileAccess.file_exists(BACKUP_PATH):
		var bytes := FileAccess.get_file_as_bytes(BACKUP_PATH)
		var f := FileAccess.open("user://save.bin", FileAccess.WRITE)
		f.store_buffer(bytes)
		f = null
		DirAccess.remove_absolute(ProjectSettings.globalize_path(BACKUP_PATH))
	elif FileAccess.file_exists("user://save.bin"):
		## 测试前无档：清掉测试期落盘，还原"无档"状态
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save.bin"))
	if FileAccess.file_exists("user://save.bin.tmp"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save.bin.tmp"))


func _quit(code: int) -> void:
	_restore_save()
	get_tree().quit(code)
