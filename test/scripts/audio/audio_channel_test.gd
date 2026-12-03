extends Node

## 音频通道回归测试：循环通道启停/幂等/池满不抢 + BGM 停后恢复 + 新 SOUNDS 键（命令行无头运行）
## 用法: godot --headless --path . res://test/scripts/audio/audio_channel_test.tscn
##
## 幂等判据（无头环境听不到声音,用音量鉴别）：同键重复启动若误走重启,
## volume_db 会被新参数覆盖;正确幂等（早退）则保留首次启动的 -6.0dB。

const NEW_SFX_KEYS := [
	"damage_taken", "potion_gain", "potion_use", "torch_loop",
	"gameover", "victory", "keypress",
]


func _ready() -> void:
	_run_audio_test()


func _run_audio_test() -> void:
	print("[AUDIO-TEST] === 音频通道测试开始 ===")
	## 第 1 步：torch_loop 导入循环标记（torch loop 导入参数）
	var torch: AudioStream = load("res://audio/sfx/torch_loop.ogg")
	if torch == null or not torch.loop:
		print("[AUDIO-TEST] FAIL 1: torch_loop.ogg 导入 loop != true")
		get_tree().quit(1)
		return
	print("[AUDIO-TEST] OK 1: torch_loop 导入循环标记 loop=true")
	## 第 2 步：SOUNDS 新增 7 键（preload 缺失会在加载时报错,此处显式查表兜底）
	for key in NEW_SFX_KEYS:
		if AudioManager.SOUNDS.get(key) == null:
			print("[AUDIO-TEST] FAIL 2: SOUNDS 缺键 ", key)
			get_tree().quit(1)
			return
	print("[AUDIO-TEST] OK 2: SOUNDS 7 个新键全部就绪")
	## 第 3 步：循环通道启停/幂等/跨键替换
	## 开：带辨识音量 -6dB
	AudioManager.play_loop_sfx("torch_loop", -6.0)
	var loop_player: AudioStreamPlayer = AudioManager._loop_sfx_player
	if AudioManager._loop_sfx_key != "torch_loop" or not loop_player.playing:
		print("[AUDIO-TEST] FAIL 3a: 循环启动异常 key=", AudioManager._loop_sfx_key)
		get_tree().quit(1)
		return
	## 同键在播幂等：不重启（volume 保持 -6 = 早退分支生效,未叠加实例）
	AudioManager.play_loop_sfx("torch_loop", 0.0)
	if not is_equal_approx(loop_player.volume_db, -6.0):
		print("[AUDIO-TEST] FAIL 3b: 同键重复启动被重启（volume=",
			loop_player.volume_db, "）→ 叠加实例")
		get_tree().quit(1)
		return
	print("[AUDIO-TEST] OK 3a: 同键幂等不叠加")
	## 跨键替换：新启动直接替换（volume 被新启动覆盖 = 确实重启为新键）
	AudioManager.play_loop_sfx("keypress", 0.0)
	if AudioManager._loop_sfx_key != "keypress" or loop_player.stream != AudioManager.SOUNDS["keypress"] \
			or not is_equal_approx(loop_player.volume_db, 0.0) or not loop_player.playing:
		print("[AUDIO-TEST] FAIL 3c: 跨键替换异常 key=", AudioManager._loop_sfx_key)
		get_tree().quit(1)
		return
	print("[AUDIO-TEST] OK 3b: 跨键替换")
	## 错键停：无影响
	AudioManager.stop_loop_sfx("torch_loop")
	if not loop_player.playing or AudioManager._loop_sfx_key != "keypress":
		print("[AUDIO-TEST] FAIL 3d: 错键 stop 误停")
		get_tree().quit(1)
		return
	## 显式停：静默 + 记账清空
	AudioManager.stop_loop_sfx("keypress")
	if loop_player.playing or AudioManager._loop_sfx_key != "" or loop_player.stream != null:
		print("[AUDIO-TEST] FAIL 3e: 显式停止未静默 key=", AudioManager._loop_sfx_key)
		get_tree().quit(1)
		return
	print("[AUDIO-TEST] OK 3c: 显式停止")
	## 无在播时 stop 幂等（空键/错键均无影响）
	AudioManager.stop_loop_sfx()
	AudioManager.stop_loop_sfx("torch_loop")
	if AudioManager._loop_sfx_key != "" or loop_player.stream != null:
		print("[AUDIO-TEST] FAIL 3f: 无在播 stop 误动作")
		get_tree().quit(1)
		return
	## 空键全停：停当前任意循环
	AudioManager.play_loop_sfx("torch_loop")
	AudioManager.stop_loop_sfx()
	if loop_player.playing or AudioManager._loop_sfx_key != "" or loop_player.stream != null:
		print("[AUDIO-TEST] FAIL 3g: 空键全停异常")
		get_tree().quit(1)
		return
	## 缺键警告路径不受影响：不炸、不启动
	AudioManager.play_loop_sfx("不存在的键")
	if AudioManager._loop_sfx_key != "" or loop_player.playing:
		print("[AUDIO-TEST] FAIL 3h: 缺键 play_loop_sfx 误启动")
		get_tree().quit(1)
		return
	print("[AUDIO-TEST] OK 3d: 幂等停止/空键全停/缺键路径")
	## 第 4 步：池满不抢循环（一次性音效连发 40 次挤占池,循环专用播放器不受影响）
	AudioManager.play_loop_sfx("torch_loop")
	for i in 40:
		AudioManager.play_sfx("keypress")
	if not loop_player.playing or AudioManager._loop_sfx_key != "torch_loop":
		print("[AUDIO-TEST] FAIL 4: 池满抢槽中断循环 playing=", loop_player.playing)
		get_tree().quit(1)
		return
	AudioManager.stop_loop_sfx()
	print("[AUDIO-TEST] OK 4: 池满不抢循环")
	## 第 5 步：BGM 停止保留恢复能力（stop 清 stream,同路径再启动不被早退误判）
	var bgm_path := "res://audio/bgm/hauntedcastle.mp3"
	AudioManager.play_bgm(bgm_path)
	var bgm_player: AudioStreamPlayer = AudioManager._bgm_player
	if bgm_player.stream == null or not bgm_player.playing:
		print("[AUDIO-TEST] FAIL 5a: BGM 启动异常")
		get_tree().quit(1)
		return
	AudioManager.stop_bgm()
	if bgm_player.stream != null or bgm_player.playing:
		print("[AUDIO-TEST] FAIL 5b: stop_bgm 未清空 stream/未停止")
		get_tree().quit(1)
		return
	AudioManager.play_bgm(bgm_path)
	if bgm_player.stream == null or not bgm_player.playing:
		print("[AUDIO-TEST] FAIL 5c: 停 BGM 后同路径再启动被早退误判（回归）")
		get_tree().quit(1)
		return
	AudioManager.stop_bgm()
	print("[AUDIO-TEST] OK 5: 停 BGM 后新战局恢复")
	print("[AUDIO-TEST] === 音频通道测试全部通过 ===")
	get_tree().quit(0)
