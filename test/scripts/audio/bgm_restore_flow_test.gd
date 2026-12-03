extends Node

## BGM 停止→恢复 E2E 回归（sfx-feedback-hookup task 5.2，命令行无头运行）
## 用法: godot --headless --path . res://test/scripts/audio/bgm_restore_flow_test.tscn
##
## 流程：splash → hero_select → 新战局（_ready 起 BGM）→ 发 run_end(fail) 弹结算
## （结算收口 stop_bgm）→ 结算层"再玩一次"→ hero_select → 新战局 → 断言 BGM 恢复播放。

func _ready() -> void:
	## 挂具自保（scene_flow_test 同款）：change_scene 会 queue_free 原生 current_scene,
	## 以本测试场景作主场景启动时 runner 协程会在首个 await 后挂死——
	## 摘掉 current_scene 职责让 runner 由 root 直接持有
	get_tree().current_scene = null
	_run_bgm_restore_test()

func _run_bgm_restore_test() -> void:
	print("[BGM-TEST] === BGM 停止恢复 E2E 开始 ===")
	## 第 1 步：进入战局（scene_flow 同款序列）
	SceneManager.change_scene(&"hero_select")
	await get_tree().create_timer(1.0).timeout
	var hs := SceneManager.current_scene
	if hs == null or hs.name != &"HeroSelect":
		print("[BGM-TEST] FAIL 1: 期望 HeroSelect")
		get_tree().quit(1)
		return
	hs._on_confirm_pressed()
	await get_tree().create_timer(12.0).timeout
	var battle := SceneManager.current_scene
	if battle == null or battle.name != &"game_manager":
		print("[BGM-TEST] FAIL 1: 期望战局场景,实际 ", battle.name if battle else "null")
		get_tree().quit(1)
		return
	if not AudioManager._bgm_player.playing or AudioManager._bgm_player.stream == null:
		print("[BGM-TEST] FAIL 1: 新战局未起 BGM")
		get_tree().quit(1)
		return
	print("[BGM-TEST] OK 1: 新战局起 BGM")
	## 第 2 步：发 run_end(fail) 弹结算 → 结算收口同刻停 BGM
	EventBus.event_emit("run_end", ["fail"])
	await get_tree().create_timer(1.0).timeout
	if AudioManager._bgm_player.playing or AudioManager._bgm_player.stream != null:
		print("[BGM-TEST] FAIL 2: 结算弹出后 BGM 未停（stop_bgm 收口缺失）")
		get_tree().quit(1)
		return
	print("[BGM-TEST] OK 2: 结算第一时刻停 BGM")
	## 第 3 步：结算层"再玩一次"按钮 → 新战局 BGM 恢复
	var settlement: CanvasLayer = battle.get_node("end_settlement_ui")
	if settlement == null:
		print("[BGM-TEST] FAIL 3: 找不到 end_settlement_ui 节点")
		get_tree().quit(1)
		return
	settlement._on_again_pressed()
	await get_tree().create_timer(1.0).timeout
	var hs2 := SceneManager.current_scene
	if hs2 == null or hs2.name != &"HeroSelect":
		print("[BGM-TEST] FAIL 3: 再玩一次后期望 HeroSelect,实际 ", hs2.name if hs2 else "null")
		get_tree().quit(1)
		return
	hs2._on_confirm_pressed()
	await get_tree().create_timer(12.0).timeout
	var battle2 := SceneManager.current_scene
	if battle2 == null or battle2.name != &"game_manager":
		print("[BGM-TEST] FAIL 3: 新战局未进入,实际 ", battle2.name if battle2 else "null")
		get_tree().quit(1)
		return
	if not AudioManager._bgm_player.playing or AudioManager._bgm_player.stream == null:
		print("[BGM-TEST] FAIL 3: 停 BGM 后新战局 BGM 未恢复（回归 task 2.2）")
		get_tree().quit(1)
		return
	print("[BGM-TEST] OK 3: 新战局 BGM 正常恢复")
	print("[BGM-TEST] === BGM 停止恢复 E2E 全部通过 ===")
	get_tree().quit(0)
