extends Node2D
class_name Slime

@onready var warning: Sprite2D = $Area2D/warning
@onready var dice: AnimatedSprite2D = $Area2D/dice
@onready var animated_sprite_2d: AnimatedSprite2D = $Area2D/AnimatedSprite2D
@onready var selected_marker: Sprite2D = $Area2D/selected_marker
## game_manager引用（跟随 Current 注册状态，场景切换后自动指向新战局）
var game_manager: Node2D:
	get:
		return Current.game_manager

var enemy_grid_index: Vector2:
	get:
		return Tools.position_to_grid_index(position)
var enemy_hp: int = 1
## 移动速度(px/s)
const MOVE_SPEED: float = 25.0
## 当前移动插值Tween(到达时触发到达处理;移动中被重定向时kill旧Tween并从当前位置重启)
var _move_tween: Tween
## 移动目标格:赋值即启动/重启移动Tween(置零仅清空目标,不触发移动)
var target_position: Vector2:
	set(value):
		# Godot 4属性setter不会自动赋值,需显式存回backing字段
		target_position = value
		if value != Vector2.ZERO:
			_start_move_tween(value)
var enemy_type: int = 1
## 是否为精英史莱姆（design D1）：setter 触发换装——节点已就绪（在树）时即时换装，
## 未入树（读档重建/预生成路径"先赋标志后入树"）时只存标志，由 _ready() 按标志兜底刷一次
var is_elite: bool = false:
	set(value):
		## Godot 4 属性 setter 内同名赋值即写回 backing 字段，不会递归
		is_elite = value
		if is_node_ready():
			_apply_tier_visual()
## 是否为BOSS史莱姆（同 is_elite 时序守卫；tier 解析优先级 BOSS > 精英）
var is_boss: bool = false:
	set(value):
		is_boss = value
		if is_node_ready():
			_apply_tier_visual()
## 已判死标记（slime-death-hit-frame）：死亡判定在攻击点击瞬间完成，die 动画在
## 命中帧门闸后才起播、播完晚于 post_attack 管线——判死后节点释放前的窗口内，
## 场口径（Current.all_enemy_array）不再计入本实体（过滤见 current.gd getter），
## 防止 dying 实体被场数量类 buff/扣血/重掷/再攻击目标重复计入
var is_dying: bool = false
## 骰型门槛类型: "duizi", "shunzi", "tongse", "tongdui", "tongshun"
var gate_type: String = ""
## 骰型门槛所需骰数
var gate_count: int = 0
## 弱点已触发标记（BOSS 一次性弱点，task 6.1——stage-cadence-weakness-boss）：
## 门槛达成并结算后置真，此后再达成无得分翻倍与诅咒驱散；
## 随存档 boss 行持久化，旧版存档缺字段按未触发（false）处理
var weakness_used: bool = false
var dice_real_point: Dictionary = {
	0: 2,
	2: 1,
	4: 6,
	6: 4,
	8: 5,
	10: 3
}
var dice_point: int:
	get:
		return dice_real_point[self.dice.frame]

var dice_to_frame_dice: Dictionary = {
	1: 2,
	2: 0,
	3: 10,
	4: 6,
	5: 8,
	6: 4
}

## 动画帧音效注册表:动画名 → {帧下标: 音效键}
## "die" 一个键覆盖四色史莱姆(共用本脚本与同一动画名);die 帧号=用户标定帧1
const FRAME_SFX := {
	"die": {1: "slime_die"},
}

## ============================================================
## tier（精英/BOSS）独立形象（design D1/D2）：不新增场景，运行时按
## (tier, 颜色) 键构建 SpriteFrames 并懒建缓存；动画名保持 idle/die
## ============================================================

## tier 精灵表文件名前缀（文件名约定：{prefix}_{color}.png，绿色为无后缀主表）。
## boss 值为回退字面量：注册表缺失时防崩溃（task 2.3，正常路径按注册表条目解析）
const TIER_SHEET_PREFIX := {
	"elite": "elite_Slime",
	"boss": "chaos_boss_Slime",
}
## tier 级体型缩放常量（design D5 预留：新表仍 32×32 帧，四族色同屏视觉校验后再定值）
const TIER_VISUAL_SCALE := {
	"elite": 0.7,
	"boss": 0.8,
}
## 切帧矩形（与 .tscn 逐帧对齐）：32×32/帧，idle 六帧 x=0..160、die 五帧 x=288..416
const SHEET_FRAME_SIZE := 32
const IDLE_FRAME_COUNT := 6
const DIE_FRAME_START_X := 288
const DIE_FRAME_COUNT := 5

## (tier, 颜色) → SpriteFrames 运行时构建缓存（跨实例静态共享，懒建）
static var _tier_frames_cache: Dictionary = {}

## BOSS 注册表懒加载缓存（task 2.3：boss 表名解析按 boss 身份查 boss_info.json）
static var _boss_info_cache: Array = []
static var _boss_info_loaded := false

## boss_info.json 全量行（懒加载一次；文件缺失返回空数组）
static func _get_boss_registry() -> Array:
	if not _boss_info_loaded:
		_boss_info_cache = Tools.load_json_file("res://config/boss_info.json")
		_boss_info_loaded = true
	return _boss_info_cache

## 按 boss_id 查注册表条目（未命中返回空 Dictionary）
static func _find_boss_entry(boss_id: String) -> Dictionary:
	if boss_id.is_empty():
		return {}
	for row in _get_boss_registry():
		if str(row.get("boss_id", "")) == boss_id:
			return row
	return {}

## BOSS 精灵表名解析（task 2.3，注册表驱动）：读 Current.selected_boss 查条目
## boss_sheet 字段；选中值/条目/字段缺失回退 chaos_boss_Slime 字面量（防崩溃）
static func _get_boss_sheet_name() -> String:
	var entry := _find_boss_entry(Current.selected_boss)
	return str(entry.get("boss_sheet", TIER_SHEET_PREFIX["boss"]))

## (tier, 颜色) → 精灵表文件名：elite 走 tier 前缀常量；boss 注册表驱动后同族构名
static func _get_sheet_name(tier: String, color: String) -> String:
	var sheet_name: String = TIER_SHEET_PREFIX[tier] if tier != "boss" else _get_boss_sheet_name()
	return sheet_name + ("" if color == "green" else "_" + color)

func _ready() -> void:
	## 兜底刷一次：读档重建路径"先赋标志、后入树"，setter 时未就绪只存了标志
	_apply_tier_visual()

## tier 键：boss > elite > ""（普通史莱姆保持场景自带贴图）
func _tier_key() -> String:
	if is_boss:
		return "boss"
	if is_elite:
		return "elite"
	return ""

## 应用 tier 视觉：按 (tier, 颜色) 换 SpriteFrames 与体型缩放
func _apply_tier_visual() -> void:
	var tier := _tier_key()
	if tier.is_empty():
		return
	var color: String = Tools.SLIME_COLOR_DICT.get(Tools.fetch_slime_scene(self), "green")
	var frames := _get_tier_frames(tier, color)
	if frames == null:
		return  ## 精灵表缺失：安全降级保持默认形象（不阻断流程）
	var was_playing := animated_sprite_2d.is_playing()
	var current_anim: StringName = animated_sprite_2d.animation
	animated_sprite_2d.sprite_frames = frames
	animated_sprite_2d.scale = Vector2.ONE * TIER_VISUAL_SCALE[tier]
	## 动画名契约（idle/die）不变：原动画仍在新表中则续播，否则回 idle
	if frames.has_animation(current_anim):
		if was_playing:
			animated_sprite_2d.play(current_anim)
	else:
		animated_sprite_2d.play("idle")

## (tier, 颜色) 键懒建 SpriteFrames：AtlasTexture 切帧矩形与 .tscn 完全一致
## （FRAME_SFX 死亡音效、击杀结算、动画信号连接均按动画名工作，不受换表影响）
static func _get_tier_frames(tier: String, color: String) -> SpriteFrames:
	var sheet_name := _get_sheet_name(tier, color)
	## 缓存键按表名族构建：boss 表名注册表驱动后，不同 BOSS 同 (tier,颜色) 不串缓存
	var cache_key := sheet_name + "_" + color
	if _tier_frames_cache.has(cache_key):
		return _tier_frames_cache[cache_key]
	var sheet_path := "res://images/character/%s.png" % sheet_name
	if not ResourceLoader.exists(sheet_path):
		push_warning("[slime-tier] 缺少 tier 精灵表: %s（保持默认形象）" % sheet_path)
		_tier_frames_cache[cache_key] = null
		return null
	var sheet: Texture2D = load(sheet_path)
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("idle")
	frames.set_animation_speed("idle", 5.0)
	frames.set_animation_loop("idle", true)
	for i in IDLE_FRAME_COUNT:
		frames.add_frame("idle", _make_sheet_frame(sheet, i * SHEET_FRAME_SIZE))
	frames.add_animation("die")
	frames.set_animation_speed("die", 5.0)
	frames.set_animation_loop("die", false)
	for i in DIE_FRAME_COUNT:
		frames.add_frame("die", _make_sheet_frame(sheet, DIE_FRAME_START_X + i * SHEET_FRAME_SIZE))
	_tier_frames_cache[cache_key] = frames
	return frames

static func _make_sheet_frame(sheet: Texture2D, x: int) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(x, 0, SHEET_FRAME_SIZE, SHEET_FRAME_SIZE)
	return atlas

## BOSS 原位变色的轮换演出帧（stage-cadence-weakness-boss）：BOSS tier 表只有
## idle/die，没有普通史莱姆场景的四色 roll 动画——原位变色按同构口径懒建轮换帧：
## 四族 chaos_boss_Slime 表首帧各取一帧（绿→蓝→红→黄，5fps 循环，与普通场景 roll 同节奏），
## 演出 1s 后由 _apply_tier_visual 落到新色 idle。静态缓存跨实例共享（先例 _tier_frames_cache）。
static var _boss_roll_frames_cache: SpriteFrames = null

static func _get_boss_roll_frames() -> SpriteFrames:
	if _boss_roll_frames_cache != null:
		return _boss_roll_frames_cache
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("roll")
	frames.set_animation_speed("roll", 5.0)
	frames.set_animation_loop("roll", true)
	## 色序对齐普通史莱姆场景 roll 动画（绿→蓝→红→黄）；表名族按选中 BOSS
	## 注册表条目解析（task 2.3 同口径），缺表色安全跳过
	var sheet_name := _get_boss_sheet_name()
	for color in ["green", "blue", "red", "yellow"]:
		var color_sheet: String = sheet_name + ("" if color == "green" else "_" + color)
		var sheet_path := "res://images/character/%s.png" % color_sheet
		if not ResourceLoader.exists(sheet_path):
			continue
		frames.add_frame("roll", _make_sheet_frame(load(sheet_path), 0))
	_boss_roll_frames_cache = frames
	return frames

func show_selected_marker() -> void:
	animated_sprite_2d.material.set_shader_parameter("is_selected", true)

func hide_selected_marker() -> void:
	animated_sprite_2d.material.set_shader_parameter("is_selected", false)

func _start_move_tween(to: Vector2) -> void:
	if _move_tween and _move_tween.is_valid():
		_move_tween.kill()
	_move_tween = create_tween()
	## 时长按速度实时计算(移动中改道后速度恒定);下限防止"目标即当前位置"时0时长Tween的边界行为
	var duration := maxf(position.distance_to(to) / MOVE_SPEED, 0.001)
	_move_tween.tween_property(self, "position", to, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_move_tween.finished.connect(_on_move_finished)


func _on_move_finished() -> void:
	target_position = Vector2.ZERO
	game_manager.reset_astar_solid()

func _on_animated_sprite_2d_animation_finished() -> void:
	game_manager.add_exp(1)
	if self in Current.transformable_slime_array:
		Current.transformable_slime_array.erase(self)
	## 增加能量（击杀标记 killed_power_slime 已由 skill_attack 在点击瞬间置位：
	## die 动画晚于 post_attack 管线播完，动画结束才置位会漏判能量猎赏）
	if self.animated_sprite_2d.material.get_shader_parameter("is_high_light") and \
	self.animated_sprite_2d.material.get_shader_parameter("outline_color") == Color(0.0, 18.892, 18.892):
		## 等待攻击动作完成后再加能量
		while "skill_attack" in Current.public_lock_array:
			await Tools.time_sleep(0.1)
		Current.power = mini(Current.power + 1, Current.max_power)
	## 精英/BOSS史莱姆击杀反馈（节奏重构后：精英关为 3/6/9，BOSS 仅第 12 关且不可击杀）
	if is_elite or is_boss:
		var float_number = EffectManager.float_number_effect(1, "green")
		if float_number:
			if is_boss:
				float_number.get_node("Label").text = tr("BOSS击杀!")
			else:
				## 精英击杀金币合并飘字（design D3）：金币入账已在点击瞬间完成，
				## 此处合并展示——"+N"并入"精英击杀！"文本，金币图标走 float 自带
				## icon 通道（float_number.icon_texture，与来源图标注入同机制），
				## 避免双 float 叠排队列；无击杀金币（配置 0）保持原文案
				var kill_coin: int = int(get_meta("elite_kill_coin", 0)) if has_meta("elite_kill_coin") else 0
				if kill_coin > 0:
					float_number.get_node("Label").text = tr("精英击杀!") + " +" + str(kill_coin)
					float_number.icon_texture = load("res://images/ui_icon/coin.png")
				else:
					float_number.get_node("Label").text = tr("精英击杀!")
			Current.hero.add_child(float_number)
		print("[elite-slime] %s被击杀: gate=%s count=%d" % ["BOSS" if is_boss else "精英", gate_type, gate_count])
	self.queue_free()
	if is_elite or is_boss:
		## 在场动态切曲（add-scene-bgm）：精英/非最终 BOSS 离场收口——
		## 实体已入待删队列，战局即时复核在场情况（最后一只离场即回常规曲）
		game_manager.on_elite_or_boss_leaving()

func _on_dice_animation_finished() -> void:
	print(dice.frame)

## 帧事件音效:动画名未在表中注册(idle/roll/dice等常驻动画)静默返回;die 高潮帧播爆浆音
## 死亡音效带音高抖动±0.15与0.05s去重窗口(并发档位3):同刻多杀只响一层、错开死亡音高有差异
func _on_animated_sprite_2d_frame_changed() -> void:
	var frame_sfx: Variant = FRAME_SFX.get(animated_sprite_2d.animation)
	if frame_sfx == null:
		return
	var sfx_key: Variant = frame_sfx.get(animated_sprite_2d.frame)
	if sfx_key == null:
		return
	AudioManager.play_sfx(sfx_key, 0.15, 0.05)
