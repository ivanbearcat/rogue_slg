extends Node
## 音频管理:BGM 一首；音效并发随便发

var _bgm_player: AudioStreamPlayer
## 环境音专用播放器（Music 总线）：主菜单风声等环境层，与 BGM 主旋律同总线叠放，
## 音量随 music_volume 滑条联调（add-scene-bgm：风声环境层）
var _ambient_player: AudioStreamPlayer
## 环境音淡化动画（重复启停先 kill 旧动画防叠加）
var _ambient_tween: Tween
## 淡出中标记：play_ambient 以此区分"稳定在播（幂等早退）"与"淡出中（可重新拉起）"
var _ambient_fading_out := false
var _sfx_pool: Array[AudioStreamPlayer] = []
## 循环音效专用播放器（Effect 总线）：独立于一次性音效池，
## 池满抢槽不中断循环音（platform-meta「池满不抢循环」）
var _loop_sfx_player: AudioStreamPlayer
## 循环音效当前键（"" = 无在播）：play_loop_sfx 幂等与 stop_loop_sfx 反查依据
var _loop_sfx_key := ""
## 与 _sfx_pool 一一对应：记录每个播放器当前载入的音效键（stop_sfx 反查用）
var _sfx_playing_key: Array[String] = []
## 各音效键最近一次实际播放的时间戳(ms),配合 play_sfx 的去重窗口使用
var _sfx_last_played_ms: Dictionary = {}
const SFX_POOL_SIZE := 24         # 最多 24 个音效同时响（过关 coin 按数值可叠 20 声）
const SFX_DIR := "res://audio/sfx/"
const SOUNDS := {
	"attack": preload("res://audio/sfx/sword_attack.ogg"),
	"slime_die": preload("res://audio/sfx/slime_die.ogg"),
	"footstep": preload("res://audio/sfx/footstep_grass_002.ogg"),
	"button_hover": preload("res://audio/sfx/button_hover.ogg"),
	"dice_shake": preload("res://audio/sfx/dice-shake-1.ogg"),
	"change_scene": preload("res://audio/sfx/change_scene.ogg"),
	"change_scene_reverse": preload("res://audio/sfx/change_scene_reverse.ogg"),
	"click2_press": preload("res://audio/sfx/click2_press.ogg"),
	"click2_release": preload("res://audio/sfx/click2_release.ogg"),
	"coin": preload("res://audio/sfx/coin.tres"),
	"error": preload("res://audio/sfx/error_001.ogg"),
	## 进度奖励音效（progression-sfx）：升级 / 过关 / 攻击得分木琴音阶
	## match_1 ~ match_10 = 木琴第 1 ~ 10 阶（match_10 对应 _10_MAX 文件，正分封顶阶）
	"level_up": preload("res://audio/sfx/level_up.ogg"),
	"stage_clear": preload("res://audio/sfx/stage_clear.ogg"),
	"match_1": preload("res://audio/sfx/match_xylophone_1.ogg"),
	"match_2": preload("res://audio/sfx/match_xylophone_2.ogg"),
	"match_3": preload("res://audio/sfx/match_xylophone_3.ogg"),
	"match_4": preload("res://audio/sfx/match_xylophone_4.ogg"),
	"match_5": preload("res://audio/sfx/match_xylophone_5.ogg"),
	"match_6": preload("res://audio/sfx/match_xylophone_6.ogg"),
	"match_7": preload("res://audio/sfx/match_xylophone_7.ogg"),
	"match_8": preload("res://audio/sfx/match_xylophone_8.ogg"),
	"match_9": preload("res://audio/sfx/match_xylophone_9.ogg"),
	"match_10": preload("res://audio/sfx/match_xylophone_10_MAX.ogg"),
	## 战局反馈音效家族（sfx-feedback-hookup）：格式统一全部 .ogg（源 wav/mp3 已删）
	## 语义键与文件名对照：potion_gain=bubble、potion_use=human_gulp_2,其余同名
	"damage_taken": preload("res://audio/sfx/damage_taken.ogg"),
	"potion_gain": preload("res://audio/sfx/bubble.ogg"),
	"potion_use": preload("res://audio/sfx/human_gulp_2.ogg"),
	"torch_loop": preload("res://audio/sfx/torch_loop.ogg"),
	"gameover": preload("res://audio/sfx/gameover.ogg"),
	"victory": preload("res://audio/sfx/victory.ogg"),
	"keypress": preload("res://audio/sfx/keypress.ogg"),
}
## 骰子波回声常量（试听后可调，不改规格语义）
const DICE_WAVE_ECHO_DELAYS: Array[float] = [0.06, 0.12]
const DICE_WAVE_ECHO_VOLUME_DB := -12.0
const DICE_WAVE_ECHO_PITCH_JITTER := 0.04
## 环境音目标音量与淡化时长（task 2.2 试听校准入口；2026-12-15 实机试听通过，定稿值回写于此）
const AMBIENT_VOLUME_DB := -8.0
const AMBIENT_FADE_IN_SEC := 1.5
const AMBIENT_FADE_OUT_SEC := 1.0
const AMBIENT_FADE_FLOOR_DB := -60.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # 暂停界面时也能响(按需)
	# BGM 专用播放器,走 Music 总线
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = &"Music"
	add_child(_bgm_player)
	# 环境音专用播放器,走 Music 总线（风声与 BGM 主旋律叠放,同一音量滑条联调）
	_ambient_player = AudioStreamPlayer.new()
	_ambient_player.bus = &"Music"
	add_child(_ambient_player)
	# 音效播放器池,走 Effect 总线
	for i in SFX_POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = &"Effect"
		add_child(p)
		_sfx_pool.append(p)
		_sfx_playing_key.append("")
	# 循环音效专用播放器,走 Effect 总线（同键幂等、跨键替换,不入一次性音效池）
	_loop_sfx_player = AudioStreamPlayer.new()
	_loop_sfx_player.bus = &"Effect"
	add_child(_loop_sfx_player)
	## 按钮音效中央挂钩：场景静态按钮与代码动态生成的按钮同样覆盖
	get_tree().node_added.connect(_on_node_added)
	## 兜底：启动时已在树内的按钮（主场景可能先于本 autoload 的 _ready 装配）
	for node in get_tree().root.find_children("*", "BaseButton", true, false):
		_hook_button(node as BaseButton)

func play_bgm(path: String) -> void:
	var stream := load(path) as AudioStream
	if stream == null or _bgm_player.stream == stream:
		return
	_set_stream_loop(stream)
	_bgm_player.stream = stream
	_bgm_player.play()

func stop_bgm() -> void:
	_bgm_player.stop()
	## 同步清空 stream 引用：play_bgm 的"同 stream"早退判据只拦截重入同一首在播 BGM,
	## 保留 stream 会让"停止后同路径再启动"被误判早退 → 结算停 BGM 后新战局全程无声
	_bgm_player.stream = null

## 环境音层：淡入插入（-60dB → AMBIENT_VOLUME_DB，约 1.5s），自然过渡不硬切。
## 同 stream 稳定在播幂等早退（不重播不叠声）；淡出中同路径再调则重新拉起（恢复语义）。
func play_ambient(path: String) -> void:
	var stream := load(path) as AudioStream
	if stream == null:
		return
	if _ambient_player.stream == stream and _ambient_player.playing and not _ambient_fading_out:
		return
	_kill_ambient_tween()
	_set_stream_loop(stream)
	if _ambient_player.stream != stream or not _ambient_player.playing:
		if not _ambient_player.playing:
			_ambient_player.volume_db = AMBIENT_FADE_FLOOR_DB
		_ambient_player.stream = stream
		_ambient_player.play()
	_ambient_fading_out = false
	_ambient_tween = create_tween()
	_ambient_tween.tween_property(_ambient_player, "volume_db", AMBIENT_VOLUME_DB, AMBIENT_FADE_IN_SEC)

## 停止环境音：淡出至底（约 1.0s）后停止并清 stream（与 stop_bgm 同构，保留恢复能力）。
## 无在播且无 stream 时无影响。
func stop_ambient() -> void:
	_kill_ambient_tween()
	if not _ambient_player.playing and _ambient_player.stream == null:
		return
	_ambient_fading_out = true
	_ambient_tween = create_tween()
	_ambient_tween.tween_property(_ambient_player, "volume_db", AMBIENT_FADE_FLOOR_DB, AMBIENT_FADE_OUT_SEC)
	_ambient_tween.tween_callback(_finish_ambient_stop)

## 淡出动画收口：静默 + 清 stream 引用（与 stop_bgm 同理：保留 stream 会让
## "停止后同路径再启动"被 play_ambient 幂等判据误判早退 → 回主菜单风声不响）
func _finish_ambient_stop() -> void:
	_ambient_player.stop()
	_ambient_player.stream = null
	_ambient_fading_out = false

## kill 旧淡化动画防叠加（重复启停/反向重入时旧 Tween 必须先终止）
func _kill_ambient_tween() -> void:
	if _ambient_tween != null:
		_ambient_tween.kill()
		_ambient_tween = null

## 运行时置循环（design 决策 2）：不依赖导入参数——新增 ogg 的 .import 默认 loop=false,
## 播前对加载出的流置 loop=true，重复转换/重导入不丢循环。
## 仅对带 loop 属性的流类型生效（ogg/mp3）；wav 走 loop_mode 体系，此处不适用。
func _set_stream_loop(stream: AudioStream) -> void:
	if "loop" in stream:
		stream.loop = true

## 用法:AudioManager.play_sfx("attack")
## 可选参数:pitch_jitter 音高随机抖动幅度(默认0=不抖,标准音高播放);dedup_window 同键去重窗口秒数(默认0=不去重)
## volume_db 本次播放音量(默认0dB);base_pitch 固定基准音高(默认1.0,抖动围绕基准值计算)
func play_sfx(key: String, pitch_jitter := 0.0, dedup_window := 0.0, volume_db := 0.0, base_pitch := 1.0) -> void:
	var stream: AudioStream = SOUNDS.get(key)
	if stream == null:
		push_warning("音效 key 不存在: %s" % key)
		return
	## 去重窗口:窗口内同键重复触发直接丢弃,保证一波多杀只响一层(窗口外正常播放)
	if dedup_window > 0.0:
		var now_ms := Time.get_ticks_msec()
		var last_ms: Variant = _sfx_last_played_ms.get(key)
		if last_ms != null and now_ms - last_ms < int(dedup_window * 1000.0):
			return
		_sfx_last_played_ms[key] = now_ms
	## 从池里挑一个空闲的,没有就抢第一个(最旧的)
	for i in _sfx_pool.size():
		if not _sfx_pool[i].playing:
			_start_sfx_player(i, key, stream, pitch_jitter, volume_db, base_pitch)
			return
	_start_sfx_player(0, key, stream, pitch_jitter, volume_db, base_pitch)

## 在池内指定槽位启动一次播放，并记录该槽位当前音效键
func _start_sfx_player(index: int, key: String, stream: AudioStream, pitch_jitter: float, volume_db: float, base_pitch: float) -> void:
	var p := _sfx_pool[index]
	p.stream = stream
	p.volume_db = volume_db
	_apply_pitch(p, pitch_jitter, base_pitch)
	_sfx_playing_key[index] = key
	p.play()

## 中止某音效键正在播放的所有实例；没有该键在响时无影响
func stop_sfx(key: String) -> void:
	for i in _sfx_pool.size():
		if _sfx_playing_key[i] == key and _sfx_pool[i].playing:
			_sfx_pool[i].stop()
			_sfx_playing_key[i] = ""

## 循环音效专用通道（不入一次性音效池,池满抢槽不中断循环）：
## 启动后持续循环至显式停止/场景更替/终局结算弹出；
## 同键在播幂等（不叠加实例）,跨键新启动直接替换；
## volume_db 本次启动音量（默认 0dB,循环音量常量由调用方传入）
func play_loop_sfx(key: String, volume_db := 0.0) -> void:
	var stream: AudioStream = SOUNDS.get(key)
	if stream == null:
		push_warning("音效 key 不存在: %s" % key)
		return
	if _loop_sfx_key == key and _loop_sfx_player.playing:
		return
	_loop_sfx_player.stream = stream
	_loop_sfx_player.volume_db = volume_db
	_loop_sfx_player.play()
	_loop_sfx_key = key

## 停止循环音效：key 与在播键一致时停止；key 传 "" 时停当前在播的任意循环
## （场景更替/结算收口的全停保险用）；无循环在播时无影响
func stop_loop_sfx(key: String = "") -> void:
	if _loop_sfx_key == "" or (key != "" and _loop_sfx_key != key):
		return
	_loop_sfx_player.stop()
	_loop_sfx_player.stream = null
	_loop_sfx_key = ""

## 延迟触发：delay_sec 秒后走常规 play_sfx（回声层用）
func play_sfx_delayed(key: String, delay_sec: float, pitch_jitter := 0.0, dedup_window := 0.0, volume_db := 0.0, base_pitch := 1.0) -> void:
	if delay_sec <= 0.0:
		play_sfx(key, pitch_jitter, dedup_window, volume_db, base_pitch)
		return
	get_tree().create_timer(delay_sec).timeout.connect(
		play_sfx.bind(key, pitch_jitter, dedup_window, volume_db, base_pitch),
		CONNECT_ONE_SHOT
	)

## 骰子波组声：主声 + 固定 2 层轻叠回声，播放层数与波内史莱姆数量无关
func play_dice_shake_wave() -> void:
	play_sfx("dice_shake")
	for delay_sec in DICE_WAVE_ECHO_DELAYS:
		play_sfx_delayed("dice_shake", delay_sec, DICE_WAVE_ECHO_PITCH_JITTER, 0.0, DICE_WAVE_ECHO_VOLUME_DB)

## 按钮中央挂钩：node_added 后连接一次，is_connected 防重复
func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		_hook_button(node as BaseButton)

func _hook_button(button: BaseButton) -> void:
	var on_mouse_entered := _on_button_mouse_entered.bind(button)
	if not button.mouse_entered.is_connected(on_mouse_entered):
		button.mouse_entered.connect(on_mouse_entered)
	var on_button_down := _on_button_down.bind(button)
	if not button.button_down.is_connected(on_button_down):
		button.button_down.connect(on_button_down)
	var on_button_up := _on_button_up.bind(button)
	if not button.button_up.is_connected(on_button_up):
		button.button_up.connect(on_button_up)

func _on_button_mouse_entered(button: BaseButton) -> void:
	if button.disabled:
		return
	play_sfx("button_hover", 0.0, 0.1)

func _on_button_down(button: BaseButton) -> void:
	if button.disabled:
		return
	play_sfx("click2_press")

func _on_button_up(button: BaseButton) -> void:
	if button.disabled:
		return
	play_sfx("click2_release")

## 设置播放器音高:有抖动取围绕 base_pitch 的随机值;无抖动直接用 base_pitch
## 默认 base_pitch=1.0 时与旧行为逐比特一致（无抖动时强制复位 1.0）
func _apply_pitch(p: AudioStreamPlayer, pitch_jitter: float, base_pitch := 1.0) -> void:
	if pitch_jitter > 0.0:
		p.pitch_scale = base_pitch * randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
	else:
		p.pitch_scale = base_pitch
