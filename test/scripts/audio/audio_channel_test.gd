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
	## 路径修复：原引用 hauntedcastle.mp3 从未入库（PC 迁移后遗失的本地文件），
	## load 必空导致本步恒失败；改用已入库 BGM 资产，断言语义不变
	var bgm_path := "res://audio/bgm/商店.ogg"
	AudioManager.play_bgm(bgm_path)
	var bgm_player: AudioStreamPlayer = AudioManager._bgm_player
	if bgm_player.stream == null or not bgm_player.playing:
		print("[AUDIO-TEST] FAIL 5a: BGM 启动异常")
		get_tree().quit(1)
		return
	## 运行时置循环（add-scene-bgm task 2.3）：播前对加载出的流置 loop=true，不依赖导入参数
	if not bgm_player.stream.loop:
		print("[AUDIO-TEST] FAIL 5d: BGM 播前未运行时置循环 loop=true")
		get_tree().quit(1)
		return
	print("[AUDIO-TEST] OK 5d: BGM 运行时置循环")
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
	## 第 6 步：环境音通道（add-scene-bgm task 2.1/2.2/2.3）：Music 总线 / 淡入至 -8dB /
	## 同路径幂等不重播 / 停止清 stream 保留恢复 / 播前运行时置循环
	## 无头环境听不到声音，用音量曲线鉴别淡入淡出（Tween 随引擎时间推进）
	var ambient_path := "res://audio/bgm/首页.ogg"
	AudioManager.play_ambient(ambient_path)
	var ambient: AudioStreamPlayer = AudioManager._ambient_player
	if ambient.bus != &"Music" or ambient.stream == null or not ambient.playing:
		print("[AUDIO-TEST] FAIL 6a: 环境音启动异常 bus=", ambient.bus)
		get_tree().quit(1)
		return
	if not ambient.stream.loop:
		print("[AUDIO-TEST] FAIL 6a: 环境音播前未运行时置循环 loop=true")
		get_tree().quit(1)
		return
	if not is_equal_approx(AudioManager.AMBIENT_VOLUME_DB, -8.0):
		print("[AUDIO-TEST] FAIL 6a: 环境音目标音量常量异常 =",
			AudioManager.AMBIENT_VOLUME_DB)
		get_tree().quit(1)
		return
	print("[AUDIO-TEST] OK 6a: 环境音启动（Music 总线/运行时循环/目标 -8dB）")
	## 淡入进行中：音量自底部爬升（高于底部、未达目标）
	await get_tree().create_timer(0.3).timeout
	var v1: float = ambient.volume_db
	if v1 <= AudioManager.AMBIENT_FADE_FLOOR_DB or v1 >= AudioManager.AMBIENT_VOLUME_DB:
		print("[AUDIO-TEST] FAIL 6b: 淡入未渐进 v=", v1)
		get_tree().quit(1)
		return
	## 同路径重复启动幂等：早退不重播 → 音量继续爬升而非回底重启
	AudioManager.play_ambient(ambient_path)
	await get_tree().create_timer(0.3).timeout
	if ambient.volume_db <= v1:
		print("[AUDIO-TEST] FAIL 6c: 同路径重复 play_ambient 被重播（v=", v1,
			"→", ambient.volume_db, "）")
		get_tree().quit(1)
		return
	print("[AUDIO-TEST] OK 6b: 淡入渐进 + 同路径幂等不重播")
	## 淡入完成：稳态音量 = 目标音量
	await get_tree().create_timer(1.5).timeout
	if not is_equal_approx(ambient.volume_db, AudioManager.AMBIENT_VOLUME_DB):
		print("[AUDIO-TEST] FAIL 6d: 淡入未达目标音量 v=", ambient.volume_db)
		get_tree().quit(1)
		return
	print("[AUDIO-TEST] OK 6c: 淡入至目标音量 -8dB")
	## 停止：淡出至底后静默并清 stream（保留恢复能力，与 stop_bgm 同构）
	AudioManager.stop_ambient()
	await get_tree().create_timer(AudioManager.AMBIENT_FADE_OUT_SEC + 0.3).timeout
	if ambient.playing or ambient.stream != null:
		print("[AUDIO-TEST] FAIL 6e: stop_ambient 淡出后未静默/未清 stream")
		get_tree().quit(1)
		return
	## 停止后同路径再启动（恢复语义，不被幂等早退误判）
	AudioManager.play_ambient(ambient_path)
	if ambient.stream == null or not ambient.playing:
		print("[AUDIO-TEST] FAIL 6f: 停止后同路径再启动被早退误判（恢复能力缺失）")
		get_tree().quit(1)
		return
	AudioManager.stop_ambient()
	## 等淡出收尾，避免残留动画影响后续（保持测试无副作用收口）
	await get_tree().create_timer(AudioManager.AMBIENT_FADE_OUT_SEC + 0.3).timeout
	print("[AUDIO-TEST] OK 6: 环境音启停/幂等/淡入淡出/停止恢复")
	print("[AUDIO-TEST] === 音频通道测试全部通过 ===")
	get_tree().quit(0)
