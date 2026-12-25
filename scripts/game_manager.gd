extends Node2D

signal slime_reroll_finished

const hero_property = {
	"soldier": {"name": "soldier", "movement": 3, "init_vec": Vector2(3, 3), "class_icon": "res://images/ui_icon/soldier_icon.png"},
	"archer": {"name": "archer", "movement": 2, "init_vec": Vector2(3, 2), "class_icon": "res://images/character/Archer-Green.png"},
	"mage": {"name": "mage", "movement": 2, "init_vec": Vector2(2, 2), "class_icon": "res://images/character/Mage-Cyan.png"}
	}

@onready var tile_map_layer: TileMapLayer = $TileMapLayer
@onready var grids: Node2D = $grids
@onready var heros: Node2D = $heros
@onready var buildings: Node2D = $buildings
@onready var enemys: Node2D = $enemys
@onready var turn_button: TextureButton = %turn_button
@onready var stage_label: Label = %stage_label
@onready var turn_label: Label = %turn_label
@onready var hero_skill: Control = $hero_skill
@onready var skill_system: Node2D = $skill_system
@onready var hero_skill_ui: MarginContainer
@onready var target_score: Label = %target_score
@onready var total_score: Label = %total_score
## 骰型板
@onready var one_score: Label = %one_score
@onready var two_score: Label = %two_score
@onready var three_score: Label = %three_score
@onready var four_score: Label = %four_score
@onready var five_score: Label = %five_score
@onready var six_score: Label = %six_score

@onready var duizi_percent: Label = %duizi_percent
@onready var shunzi_percent: Label = %shunzi_percent
@onready var tongse_percent: Label = %tongse_percent
@onready var tongdui_percent: Label = %tongdui_percent
@onready var tongshun_percent: Label = %tongshun_percent
@onready var base_score: Label = %base_score
@onready var percent_score: Label = %percent_score
## 骰型板框线
@onready var one_score_frame: PanelContainer = %one_score_frame
@onready var two_score_frame: PanelContainer = %two_score_frame
@onready var three_score_frame: PanelContainer = %three_score_frame
@onready var four_score_frame: PanelContainer = %four_score_frame
@onready var five_score_frame: PanelContainer = %five_score_frame
@onready var six_score_frame: PanelContainer = %six_score_frame

@onready var duizi_percent_frame: PanelContainer = %duizi_percent_frame
@onready var shunzi_percent_frame: PanelContainer = %shunzi_percent_frame
@onready var tongse_percent_frame: PanelContainer = %tongse_percent_frame
@onready var tongdui_percent_frame: PanelContainer = %tongdui_percent_frame
@onready var tongshun_percent_frame: PanelContainer = %tongshun_percent_frame
@onready var drop_slot_panel_frame: PanelContainer = %drop_slot_panel_frame
@onready var drop_slot_panel_icon: TextureRect = %drop_slot_panel_icon
## 分值
@onready var score_bar_label: Label = %score_bar_label
## 燃烧ShaderMaterial（1000+分区段使用）
@onready var score_burn_material: ShaderMaterial = preload("res://shaders/fire_outline.tres")
#@onready var dice_list: HBoxContainer = %dice_list
## 经验条
@onready var exp_bar: TextureProgressBar = %exp_bar
## 金币总数
@onready var total_coins_label: Label = %total_coins_label
## 经验条
@onready var exp_label: Label = %exp_label
## 升级后卡牌择界面
@onready var level_up_ui: CanvasLayer = %level_up_ui
## 升级后卡牌UI
@onready var card_1: TextureButton = %card1
@onready var card_1_name: Label = %card1_name
@onready var card_1_description: RichTextLabel = %card1_description
@onready var card_2: TextureButton = %card2
@onready var card_2_name: Label = %card2_name
@onready var card_2_description: RichTextLabel = %card2_description
@onready var card_3: TextureButton = %card3
@onready var card_3_name: Label = %card3_name
@onready var card_3_description: RichTextLabel = %card3_description
@onready var card_1_icon: TextureRect = %card1_texture
@onready var card_2_icon: TextureRect = %card2_texture
@onready var card_3_icon: TextureRect = %card3_texture
@onready var hide_level_up_ui_button: TextureButton = %hide_level_up_ui_button
## 升级界面隐藏按钮图标（显示=eye2，隐藏=eye）。preload 常量，引用稳定
const LEVEL_UP_UI_SHOW_ICON: Texture2D = preload("res://images/ui_icon/eye2.png")
const LEVEL_UP_UI_HIDE_ICON: Texture2D = preload("res://images/ui_icon/eye.png")
## 升级界面当前是否处于隐藏状态。判断状态用这个变量，不要比较纹理资源对象
var _level_up_ui_hidden := false
## stage_clear 按次音量（progression-sfx 任务 4.1 试听校准入口：默认 0dB 起步，
## 若长音盖过打字机行则下调；定稿值回写于此，参照编排器目测定稿注释先例）
const STAGE_CLEAR_VOLUME_DB := 0.0
## 掉血按次音量（sfx-feedback-hookup：默认 0dB 起步，试听后回写定稿值）
const DAMAGE_TAKEN_VOLUME_DB := 0.0
## 获得血瓶按次音量（sfx-feedback-hookup：试听后回写定稿值）
const POTION_GAIN_VOLUME_DB := 0.0
## 获得血瓶短去重窗（秒）：单波多瓶/同波补给叠放只响一声
const POTION_GAIN_DEDUP_WINDOW := 0.3
## 吃血瓶按次音量（与按钮 hover/press 音叠放，浑浊时下调；试听后回写定稿值）
const POTION_USE_VOLUME_DB := 0.0
## 过关纸面逐字音按次音量（sfx-feedback-hookup：试听后回写定稿值）
const TYPEWRITER_KEY_VOLUME_DB := 0.0
## —— 场景 BGM 调度（add-scene-bgm）——
## 曲目路径常量（调用侧常量先例）：逐字面量标注 NO_TRANSLATE
const STAGE_BGM_NORMAL_PATH := "res://audio/bgm/常规.ogg" # NO_TRANSLATE 资源路径
const STAGE_BGM_ELITE_PATH := "res://audio/bgm/精英.ogg" # NO_TRANSLATE 资源路径
const STAGE_BGM_FINAL_PATH := "res://audio/bgm/BOSS.ogg" # NO_TRANSLATE 资源路径
const SHOP_BGM_PATH := "res://audio/bgm/商店.ogg" # NO_TRANSLATE 资源路径
## 过关界面
@onready var clear_stage_ui: ClearStageUI = $clear_stage_ui
@onready var clear_stage_label: Label = clear_stage_ui.clear_stage_label
@onready var stage_clear_label_1: Label = clear_stage_ui.stage_clear_label_1
@onready var stage_clear_label_2: Label = clear_stage_ui.stage_clear_label_2
@onready var stage_clear_label_3: Label = clear_stage_ui.stage_clear_label_3
@onready var stage_coin_label_1: Label = clear_stage_ui.stage_coin_label_1
@onready var stage_coin_label_2: Label = clear_stage_ui.stage_coin_label_2
@onready var stage_coin_label_3: Label = clear_stage_ui.stage_coin_label_3
@onready var stage_coin_label_4: Label = clear_stage_ui.stage_coin_label_4
@onready var stage_coin_rlabel_1: RichTextLabel = clear_stage_ui.stage_coin_rlabel_1
@onready var stage_coin_rlabel_2: RichTextLabel = clear_stage_ui.stage_coin_rlabel_2
@onready var stage_coin_rlabel_3: RichTextLabel = clear_stage_ui.stage_coin_rlabel_3
@onready var stage_coin_rlabel_4: RichTextLabel = clear_stage_ui.stage_coin_rlabel_4
@onready var paper_texture: TextureRect = clear_stage_ui.paper_texture
@onready var stage_clear_button: TextureButton = clear_stage_ui.stage_clear_button
## 暂停和帮助按钮
@onready var pause_ui: CanvasLayer = %pause_ui
## 职业图标
@onready var class_icon: TextureRect = %class_icon
## debuff UI
@onready var debuff_container: HFlowContainer = %debuff_container
## buff UI
@onready var buff_container: HFlowContainer = %buff_container
## 商店UI
@onready var shop_ui: CanvasLayer = %shop_ui
@onready var buff_shop_icon_1: TextureRect = %buff_shop_icon_1
@onready var buff_shop_icon_2: TextureRect = %buff_shop_icon_2
@onready var buff_shop_icon_3: TextureRect = %buff_shop_icon_3
@onready var buff_shop_rlabel_1: RichTextLabel = %buff_shop_rlabel_1
@onready var buff_shop_rlabel_2: RichTextLabel = %buff_shop_rlabel_2
@onready var buff_shop_rlabel_3: RichTextLabel = %buff_shop_rlabel_3
@onready var buff_shop_button_1: TextureButton = %buff_shop_button_1
@onready var buff_shop_button_2: TextureButton = %buff_shop_button_2
@onready var buff_shop_button_3: TextureButton = %buff_shop_button_3
@onready var buff_lock_button_1: TextureButton = %buff_lock_button_1
@onready var buff_lock_button_2: TextureButton = %buff_lock_button_2
@onready var buff_lock_button_3: TextureButton = %buff_lock_button_3
@onready var buff_refresh_button: TextureButton = %buff_refresh_button
@onready var buff_refresh_rlabel: RichTextLabel = %buff_refresh_rlabel
@onready var shop_next_level_button: TextureButton = %shop_next_level_button
@onready var shop_label: Label = %shop_label
@onready var shop_texture_ui: TextureRect = %shop_texture_ui
## 商店金币技能相关节点
@onready var shop_coin_skill_icon: TextureRect = %shop_coin_skill_icon
@onready var shop_coin_skill_rlabel: RichTextLabel = %shop_coin_skill_rlabel
@onready var shop_coin_skill_button: TextureButton = %shop_coin_skill_button
## 技能替换UI相关节点
@onready var replace_skill_ui: CanvasLayer = %replace_skill_ui
@onready var replace_skill_1: TextureButton = %replace_skill_1
@onready var replace_skill_2: TextureButton = %replace_skill_2
@onready var replace_skill_3: TextureButton = %replace_skill_3
@onready var replace_skill_1_icon: TextureRect = %replace_skill_1_icon
@onready var replace_skill_2_icon: TextureRect = %replace_skill_2_icon
@onready var replace_skill_3_icon: TextureRect = %replace_skill_3_icon
@onready var cancel_replace_button: Button = %cancel_replace_button
var shop_buff_1: Dictionary
var shop_buff_2: Dictionary
var shop_buff_3: Dictionary
## 商店buff已购买标记（3个槽位）
var shop_buff_bought := [false, false, false]
var _buff_refresh_cost := 1  ## 直写用内部变量（存档恢复路径专用）
var buff_refresh_cost := 1:
	set(v):
		_buff_refresh_cost = v
		_refresh_buff_refresh_label()
	get:
		return _buff_refresh_cost

## 商店刷新按钮价格标签收口（buff_refresh_rlabel 统一格式写入）：
## 判空守卫——属性初始化先于 @onready 装配触发 setter，此时 rlabel 尚未就绪
## （原实现每次进战局报一次空引用错误后跳过，标签落到场景默认文本）
func _refresh_buff_refresh_label() -> void:
	if buff_refresh_rlabel == null:
		return
	if Current.zero_coin_refresh_times > 0:
		buff_refresh_rlabel.text = " [img=24]res://images/ui_icon/refresh.png[/img]   [img=16]res://images/ui_icon/coin.png[/img] %d" % 0
	else:
		buff_refresh_rlabel.text = " [img=24]res://images/ui_icon/refresh.png[/img]   [img=16]res://images/ui_icon/coin.png[/img] %d" % \
		_buff_refresh_cost
## UI
@onready var power_label: Label = %power_label
@onready var level_label: Label = %level_label
@onready var ship: TextureRect = %ship
@onready var scale_wrapper3: Control = %scale_wrapper3
#@onready var potion_button_label: Control = %potion_button_label
#@onready var turn_coin_label: Label = %turn_coin_label
@onready var potion_button: TextureButton = %potion_button
@onready var blood_bottle_label: Label = %blood_bottle_label
@onready var blood_bottle_progress: TextureProgressBar = %blood_bottle_progress
@onready var blood_bottle_progress_label: Label = %blood_bottle_progress_label
## 掉血预告 HUD（slime-count-eat-heart-hud）：场上数量徽章与预告心显式刷新入口
@onready var hud_hp_bar: HBoxContainer = $round_process_bar/hp_bar
@onready var slime_count_badge: TextureRect = $round_process_bar/slime_count_badge
@onready var coin_skill_1: TextureButton = %coin_skill_1
@onready var coin_skill_2: TextureButton = %coin_skill_2
@onready var coin_skill_3: TextureButton = %coin_skill_3
@onready var coin_skill_1_icon: TextureRect = %coin_skill_1_icon
@onready var coin_skill_2_icon: TextureRect = %coin_skill_2_icon
@onready var coin_skill_3_icon: TextureRect = %coin_skill_3_icon
@onready var coin_skill_1_label: RichTextLabel = %coin_skill_1_label
@onready var coin_skill_2_label: RichTextLabel = %coin_skill_2_label
@onready var coin_skill_3_label: RichTextLabel = %coin_skill_3_label
@onready var direction_ui: CanvasLayer = %direction_ui
@onready var cancel_direction_button: Button = %cancel_direction_button
@onready var up_button: TextureButton = %up_button
@onready var left_button: TextureButton = %left_button
@onready var right_button: TextureButton = %right_button
@onready var down_button: TextureButton = %down_button
@onready var dice_adjust_ui: CanvasLayer = %dice_adjust_ui
@onready var coin_skill_system: Node2D = $coin_skill_system
@onready var dice_add_button: Button = %dice_add_button
@onready var dice_sub_button: Button = %dice_sub_button
@onready var cancel_dice_adjust_button: Button = %cancel_dice_adjust_button
@onready var difficulty_icon: TextureRect = %difficulty_icon
## 关卡切换效果
@onready var stage_effect_ui: Control = $stage_effect_ui
@onready var stage_effect_label: RichTextLabel = %stage_effect_label
## BOSS效果切换效果
@onready var debuff_effect_ui: Control = $debuff_effect_ui
@onready var debuff_effect_label: RichTextLabel = %debuff_effect_label
## 升级时的卡牌数据
@onready var card_level_up_json_data :Array = Tools.load_json_file('res://config/card_level_up.json')
## 关卡数据
@onready var stage_info_json_data: Array = Tools.load_json_file('res://config/stage_info.json')
## BOSS 注册表（boss-select-row task 2.1：boss_id → 精灵表名/弱点门槛/诅咒/常驻能力唯一真值源）
@onready var boss_info_json_data: Array = Tools.load_json_file('res://config/boss_info.json')
## 金币能数据
@onready var coin_skill_json_data: Array = Tools.load_json_file('res://config/coin_skill.json')
## debuff数据
@onready var debuff_json_data: Array = Tools.load_json_file('res://config/debuff.json')
## buff数据
@onready var buff_json_data: Array = Tools.load_json_file('res://config/buff.json')
## 骰型倍率
@onready var dice_multiplier_json_data: Array = Tools.load_json_file("res://config/dice_multiplier.json")
## 帮助按钮
@onready var help_ui: Control = %help_ui

## 格子像素大小
var grid_size = Vector2(16, 16)
## 起始格子位置
var start_pos = Vector2(16, 16)
## 格子位置上下左右偏移
const grid_offset = [Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0), Vector2(0, -1)]
## 所有格子字典
var all_grid_dict: Dictionary
## astar寻路
var astar: AStarGrid2D
## 最大可移动的地图块
var _removable_map_vec =  Vector2(7, 7)
## 史莱姆创建数组
var _slime_create_array: Array
## 在随机可用空位生成史莱姆（供buff调用的公开方法）
func spawn_slime_at_random_grid(count: int) -> void:
	## 查找可用空位：未被英雄、已有史莱姆或预生成史莱姆占用的格子
	var available_grid_array: Array[Vector2]
	var slime_create_grid_index_array: Array[Vector2]
	for grid_index in all_grid_dict.keys():
		if grid_index not in Current.all_enemy_grid_index_array and \
		grid_index != Current.hero.hero_grid_index and \
		grid_index not in _margin_grid:
			available_grid_array.append(grid_index)
	if available_grid_array.is_empty():
		return
	## clamp到可用空位数量
	var actual_count = mini(count, available_grid_array.size())
	var spawned_enemies: Array = []
	while slime_create_grid_index_array.size() < actual_count:
		var grid_index = available_grid_array.pick_random()
		if ! grid_index in slime_create_grid_index_array:
			slime_create_grid_index_array.append(grid_index)
	for grid_index in slime_create_grid_index_array:
		var slime_sence = slime_scene_array.pick_random()
		var enemy_instantiate = SceneManager.create_scene(slime_sence)
		enemy_instantiate.position = grid_index_to_position(grid_index)
		enemy_instantiate.enemy_grid_index = grid_index
		enemys.add_child(enemy_instantiate)
		spawned_enemies.append(enemy_instantiate)
	## await process_frame确保注册到Current.all_enemy_array
	await get_tree().process_frame
	## 触发骰子动画（波起点只播一组三层，与波内史莱姆数量无关）
	if not spawned_enemies.is_empty():
		AudioManager.play_dice_shake_wave()
	for enemy in spawned_enemies:
		if not is_instance_valid(enemy):
			continue
		enemy.dice.play("roll")
		enemy.animated_sprite_2d.play("roll")
	## 等待动画
	await Tools.time_sleep(1)
	## 停止动画并设置随机帧
	for enemy in spawned_enemies:
		if not is_instance_valid(enemy):
			continue
		enemy.dice.stop()
		enemy.dice.set_frame_and_progress(dice_point.pick_random(), 0)
		enemy.animated_sprite_2d.play("idle")
## 带有骰子点数的动画图片索引
var dice_point: Array = [0, 2, 4, 6, 8, 10]
## 史莱姆场景数组
var slime_scene_array := ['slime_small', 'slime_small_red', 'slime_small_yellow', 'slime_small_blue']
## 边缘格子数组
var _margin_grid: Array[Vector2]
## 颜色
var color := {
	"alpha0": "cc080800",
	"red": "cc0808",
	"green": "0fff5b",
	"orange": "ff8400",
	"grid_red": "ff0101"
}
## 随机选择出的3张升级时卡牌
var level_up_three_card_array :Array
## 商店当前展示的金币技能数据行
var shop_coin_skill_row: Dictionary = {}
## 商店金币技能是否已购买（防止重复购买，用于按钮状态刷新）
var shop_coin_skill_bought := false
## 待处理的商店技能（购买后等待添加或替换）
var pending_shop_skill: Dictionary = {}
## 本run已随机抽中的debuff_id列表（跨关卡不重复，run开始时清空）
var _used_debuff_ids: Array = []
## 升级待增加的HP值（延迟到扣血之后应用，确保先扣血再加升级血）


## 骰型分数Label映射
var _dice_score_labels: Dictionary
## 骰型倍率Label映射
var _dice_multiplier_labels: Dictionary

func _notification(what: int) -> void:
	## 语言切换后 Q/W/E 金币技能槽位名立即随语言（先例：buff_debug_panel）
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_refresh_coin_skill_slot_labels()

## 金币技能槽位名标签刷新（赋值收口：_replace_coin_skill / _set_coin_skill /
## Current.refresh_all_ui 三处赋值共用；语言切换通知分支同走此函数）
## 槽位1 不写 label（既有约定：装配路径注释掉），槽位2/3 按当前技能行查表
func _refresh_coin_skill_slot_labels() -> void:
	var labels: Array = [coin_skill_1_label, coin_skill_2_label, coin_skill_3_label]
	for i in [1, 2]:
		if i < Current.coin_skill_array_dict.size() and Current.coin_skill_array_dict[i] is Dictionary:
			labels[i].text = tr(Current.coin_skill_array_dict[i]["coin_skill_name"])

## 按关卡类型选曲（add-scene-bgm，static 纯函数，便于脱离战局实例单测）。
## 判定序：最终关（stage_num >= max_stage，配置中最大关卡号）→ 精英 → 缺省普通。
## "非最终 BOSS"分支已随节奏重构（stage-cadence-weakness-boss）合并进精英分支——
## BOSS 仅存在于最终关（第 12 关），由最终关判定优先承担选曲。
## max_stage 由 stage_info_json_data 现查，不引魔法数 12（数据驱动关卡配置口径）。
static func pick_stage_bgm_path(stage_num: int, stage_type: String, max_stage: int) -> String:
	if stage_num >= max_stage:
		return STAGE_BGM_FINAL_PATH
	if stage_type == "精英":
		return STAGE_BGM_ELITE_PATH
	return STAGE_BGM_NORMAL_PATH

## 战局选曲实例包装：按 Current.count_stage 查 stage_info_json_data 行与最大关卡号，
## 经 AudioManager.play_bgm 播放对应曲目。三条 stage_start 发射点（新开局/读档恢复/
## 商店后进下一关）紧邻调用；count_stage 就绪时机各不相同，本函数一律现查真值。
func _apply_stage_bgm() -> void:
	var stage_num := Current.count_stage
	var stage_type := "普通"
	var max_stage := stage_num
	for row in stage_info_json_data:
		var row_num := int(row["stage_num"])
		if row_num > max_stage:
			max_stage = row_num
		if row_num == stage_num:
			stage_type = str(row.get("stage_type", "普通"))
	AudioManager.play_bgm(pick_stage_bgm_path(stage_num, stage_type, max_stage))

## 在场动态切曲（add-scene-bgm 用户补充需求）：非最终关按战场实况在
## 精英曲 ↔ 常规曲间切换——精英在场播精英曲（"非最终 BOSS"概念随节奏重构退场，
## BOSS 仅存在于最终关，由最终关守卫承担），全部离场（死亡收口）回常规曲；
## 最终关全程 BOSS 曲，不参与动态切换。
## 在场口径 = enemys 实树内 is_elite/is_boss 且未进入待删队列的实体
## （死亡动画收口在 queue_free 前发出回调，排除待删即可即时复核）。
## 复用 play_bgm 同流幂等早退：状态未变化的重复调用无副作用。
func _refresh_battle_bgm() -> void:
	var stage_num := Current.count_stage
	var max_stage := stage_num
	for row in stage_info_json_data:
		var row_num := int(row["stage_num"])
		if row_num > max_stage:
			max_stage = row_num
	if stage_num >= max_stage:
		return
	for slime in enemys.get_children():
		var s := slime as Slime
		if s != null and not s.is_queued_for_deletion() and (s.is_elite or s.is_boss):
			AudioManager.play_bgm(STAGE_BGM_ELITE_PATH)
			return
	AudioManager.play_bgm(STAGE_BGM_NORMAL_PATH)

## 精英/BOSS 死亡动画收口回调（slime_small 在 queue_free 之后调用，实体已入待删队列）：
## 即时复核在场情况——最后一只精英/BOSS 离场即切回常规曲
func on_elite_or_boss_leaving() -> void:
	_refresh_battle_bgm()

func _ready() -> void:
	## 自注册：场景切换后 Current.game_manager 引用随新战局自动刷新
	Current.game_manager = self
	## 池摄入归一（seal-absorb-guard 任务 5.1，design D6）：JSON 解析数字为 float，
	## 池全行 buff_price 统一归一 int——货架行是池行活引用，快照锚定要求恢复路径
	## 的 int 归一化写回成为无内容变化的无害写入（严格 == 成立）
	for row in buff_json_data:
		if row is Dictionary and row.has("buff_price"):
			row["buff_price"] = int(row["buff_price"])
	## 进战局停风声环境层（add-scene-bgm）：吃豆人占位 BGM 已摘除，选曲改由
	## 三处 stage_start 发射点紧邻的 _apply_stage_bgm 承担；本处覆盖主菜单
	## "继续"直达战局路径（splash 69 行跳过选人画面）的风声淡出
	AudioManager.stop_ambient()
	## 过关按钮信号：子场景化后原场景内 [connection] 丢失，改为代码连接
	stage_clear_button.pressed.connect(_on_stage_clear_button_pressed)
	## 升级选卡：点击卡牌直接选择，悬浮/移出弹性缩放
	var level_up_cards: Array = [card_1, card_2, card_3]
	for i in level_up_cards.size():
		var card: TextureButton = level_up_cards[i]
		card.pressed.connect(_apply_level_up_card.bind(i))
		card.mouse_entered.connect(_on_level_up_card_mouse_entered.bind(card))
		card.mouse_exited.connect(_on_level_up_card_mouse_exited.bind(card))
	## —— 读档恢复分叉（主菜单"继续"进入，design D4）——
	## 跳过新开 run 初始化链，按存档数据重建棋盘/商店/buff 管线并灌入状态
	if SaveManager.restoring_run and not SaveManager.pending_save_data.is_empty():
		_restore_run_from_save(SaveManager.pending_save_data)
		return
	## （以下为正常新开局路径）
	## 测试

	#_set_shop_buff()
	## 临时测试金币技能
	#for row in coin_skill_json_data:
		#if row["coin_skill_id"] in ["reroll_all","double_score","cloud"]:
			#Current.coin_skill_array_dict.append(row)
	#coin_skill_1_icon.texture = load(Current.coin_skill_array_dict[0]["coin_skill_icon"])
	#coin_skill_2_icon.texture = load(Current.coin_skill_array_dict[1]["coin_skill_icon"])
	#coin_skill_3_icon.texture = load(Current.coin_skill_array_dict[2]["coin_skill_icon"])

	## run_start 重置链：战局场景再次入场（再玩一次 → 选人 → 战局）恢复 boot 默认状态，
	## 防止上一局残留（hp=0/回合数/得分等）导致开局即失败。
	## 必须在倍率/基础分随机化之前清空（其后各行会重新装配），已在前面避免被后续填充覆盖时误清。
	Current.reset_run_state()
	## 清空上一局残留 buff（含 shop/ALWAYS 生命周期，过关清理不覆盖）
	BuffSystem.clear_run_buffs()
	## 计分板飘字静音窗口（set/clear 惯例对齐 float_context_buff）：
	## 重置链经 setter 装配会产生 delta，但不该弹增减飘字（spec「初始化与读档静音」）
	Current.score_board_float_muted = true
	## 设置基础点数分值（随机分配）
	_randomize_base_scores()
	## 设置倍率
	for row in dice_multiplier_json_data:
		Current.dice_multiplier_dict[int(row["dice_sum"])] = row
	Current.duizi_percent = Current.dice_multiplier_dict[2]["duizi"]
	Current.shunzi_percent = Current.dice_multiplier_dict[2]["shunzi"]
	Current.tongse_percent = Current.dice_multiplier_dict[2]["tongse"]
	Current.tongdui_percent = Current.dice_multiplier_dict[2]["tongdui"]
	Current.tongshun_percent = Current.dice_multiplier_dict[2]["tongshun"]
	Current.score_board_float_muted = false
	## 测试倍率
	#var result = ScoringAlgorithm.count_total_score([["red", 3], ["blue", 3], ["blue", 3], ["blue", 2], ["blue", 1], ["blue", 6]])
	#print(result)
	## 初始化金币
	Current.total_coins = 15
	## 设置目标分数
	for row in stage_info_json_data:
		if row["stage_num"] == Current.count_stage:
			Current.target_score = row["target_score"]
	## 初始化得分累计回血
	Current.score_heal_threshold = Current.score_heal_base_threshold
	## 清空本run已用debuff列表（跨关卡不重复机制的重置）
	_used_debuff_ids = []
	## 生成网格
	_build_grids()
	## 生成英雄（按英雄选择画面选中的类型，默认 soldier）
	var hero_instantiate = SceneManager.create_scene("hero")
	_set_hero_properties(hero_instantiate, hero_property[Current.selected_hero])
	heros.add_child(hero_instantiate)
	_set_hero_skill_scripts(hero_instantiate)
	## 配置Astar寻路
	_setup_astar()
	## 计算所有地图边缘地块
	_compute_margin_grids()
	## 首进战局:回链锁——先于开场演出锁定回合按钮（chain 尾 387 行统一解锁）。
	## headless 实测：帘子打开(t0+4.0s)到 _turn_process 禁用(t0+4.4s)之间存在 0.4s 可误操作间隙
	_set_turn_button_disabled(true)
	## 遥测:第 1 关起点（战场结构已就绪、开场演出开始前，与中途换关路径口径一致；
	## 转场层订阅已在 change_scene 前建立，同步段内发出不会丢失）
	## 战局选曲（add-scene-bgm）：新开局按第 1 关类型选曲，紧邻 stage_start 发射点
	_apply_stage_bgm()
	EventBus.event_emit("stage_start")
	## 横幅延迟对齐拉帘窗口（design D3 调优项落地）：0.3s 停顿内帘子不动，若横幅立即弹出，
	## 0.2s 的弹出动画会在帘下播完而不可见；延迟 REVEAL_DELAY 使弹出落在拉帘过程中
	await get_tree().create_timer(SceneTransition.REVEAL_DELAY).timeout
	## 关卡切换效果
	await EffectManager.stage_change_effect()
	## 预生成史莱姆
	_pre_create_slime()
	## 回合处理
	await _turn_process()
	## 回合边界成对时序（b1，design D2）：回合前 buff 执行 → 等待完成 → 拍快照 →
	## 启用回合按钮，使回合边界快照恰为玩家真实可操作那一刻的状态
	## （重置回合与退出保存共用该快照，不会冲掉移动力加成等回合前 buff 效果）
	EventBus.event_emit("do_pre_hero_turn_buff")
	await wait_for_buff_finish()
	_capture_turn_boundary()
	_set_turn_button_disabled(false)
	## 悬停追踪器：渲染帧数学换算鼠标所在格子，替代 Area2D 物理拾取（子节点随战局销毁）
	add_child(preload("res://scripts/hover_tracker.gd").new())

	## 临时测试debuff
	#_set_stage_debuff(1)
	#await EffectManager.debuff_change_effect()

	#for row in debuff_json_data:
		#if row["debuff_id"] == "power_backlash":
			#var buff = load(row["debuff_res"]).new(row, self)
			#BuffSystem.callv("set_" + row["debuff_type"], [buff, BuffSystem.buff_type.STAGE])
	## 临时测试buff
	#for row in buff_json_data:
		#if row["buff_id"] in ["six_point_probability_increase"]:
			#var buff = load(row["buff_res"]).new(row, self)
			#BuffSystem.callv("set_" + row["buff_type"], [buff, BuffSystem.buff_type.ALWAYS])

	## 临时测试BOSS debuff
	#for row in debuff_json_data:
		#if row["debuff_id"] == "attack_weaken":
			#var buff = load(row["debuff_res"]).new(row, self)
			#BuffSystem.callv("set_" + row["debuff_type"], [buff, BuffSystem.buff_type.STAGE])


## ============================================================
## 存档：回合边界快照点（task 3.1）
## ============================================================

## 回合边界统一快照入口：调用点固定在"我方回合前 buff 执行完毕并等待其完成后、
## 回合按钮重新启用之前"（b1 成对时序，design D2；共 5 处：首进战局 _ready、
## 攻击结算路径及过关分支、跳过回合路径及过关分支）。
## 该时刻 Current.action_lock 必为 false 且 public_lock_array 为空
## （headless 回归断言见 test/scripts/save）。
func _capture_turn_boundary() -> void:
	SaveManager.capture()

## ============================================================
## 存档：读档恢复（task 5.2，design D4）
## ============================================================

## 读档恢复主流程：重建棋盘实体 → 重建 buff 管线 → 灌入 run 状态 →
## 商店/关卡派生 UI → 统一刷新 → 停在"我方回合可操作"。
## 灌入纪律（design D4 硬约定）：全程不触发 Current 副作用 setter；
## 次序上 buff 重建先于 apply（set_buff 的 Current 数值副作用被 apply 覆盖中和），
## 商店数据恢复先于 apply（金币批刷读取货架数据）。
## from_reset=true：重置回合复用本链路（design D1——恢复逻辑只有一份，读档=重置共用）。
## 差异：战场已在场，棋盘/英雄/buff 图标做破坏性清理而非新建；快照已含本回合
## pre_hero_turn 时序效果（b1），不再重放该时序（重放会对 slime_tide 等无守卫
## 的累加型 buff 二次生效）；不补拍快照（锚定原快照）、不收口恢复标记/遥测。
func _restore_run_from_save(data: Dictionary, from_reset := false) -> void:
	## 与正常路径一致的回链锁：转场帘子拉开前锁定回合按钮
	_set_turn_button_disabled(true)
	## 计分板飘字静音窗口（restore-no-fx）：恢复全程 SHALL 无演出副作用——
	## 重建管线时 ELITE 封印 set_buff 的归零写入经 setter 产生非零 delta 弹
	## "-N%" 飘字（读档路径 Current 刚被 run_start 链清零天然 0→0 静默，
	## 重置路径 Current 为活体值必弹）。窗口覆盖全函数，出口统一解除；
	## big_flow 标签脉冲沿用初始化静音惯例不额外门控（仅压飘字文本）
	Current.score_board_float_muted = true
	var board: Dictionary = data.get("board", {})
	var hero_row: Dictionary = board.get("hero", {})
	if from_reset:
		## —— 重置回合分支：战场已在场，先做破坏性清理 ——
		## 旧史莱姆全部移除（回合内可能已被击杀/位移，按快照重建才能回到回合开始阵容）
		for slime in enemys.get_children():
			slime.queue_free()
		Current.slime = null
		## 旧 buff/debuff 图标移除（管线重建会重新挂图标，防重复）
		for icon in buff_container.get_children() + debuff_container.get_children():
			icon.queue_free()
		## 购买 buff 时被移出 buff_json_data 的货架行回填：管线重建按 id 查配置需要；
		## 随后 _restore_shop_from_data 的镜像购买逻辑会再次移除，维持池一致性
		for shop_row in (data.get("shop", {}).get("buff_rows", []) as Array):
			if shop_row is Dictionary and not shop_row.is_empty() \
			and not buff_json_data.has(shop_row):
				buff_json_data.append(shop_row)
		## 英雄节点复用：只恢复回合开始位置（不重建，避免 skills_root/hero_cmd
		## 重复装配；位置直写后 hero_grid_index 派生 getter 自动跟随）。
		## 移动力不在此时写入：ELITE debuff 的 set_buff 副作用（腿镣 -1）会在
		## rebuild_from_save 时重复执行，统一在 rebuild 之后按快照回写（见下）
		Current.hero.position = grid_index_to_position(
			_arr_to_vec2(hero_row.get("hero_grid_index", [3, 3])))
		## 收起技能选择态与移动范围（回合边界处二者均为收起态）
		hide_move_range()
		EventBus.event_emit("hide_all_skills")
	else:
		## —— 读档分支：全新场景装配 ——
		## 1) 网格 + 英雄 + AStar + 边缘地块（与正常路径相同的装配）
		_build_grids()
		var hero_instantiate = SceneManager.create_scene("hero")
		_set_hero_properties(hero_instantiate, hero_property[Current.selected_hero])
		heros.add_child(hero_instantiate)
		_set_hero_skill_scripts(hero_instantiate)
		_setup_astar()
		_compute_margin_grids()
		## 英雄位置由快照恢复（hero_grid_index 为 position 的派生 getter，只写 position）
		hero_instantiate.position = grid_index_to_position(
			_arr_to_vec2(hero_row.get("hero_grid_index", [3, 3])))
		## 移动力不在此时写入：ELITE debuff 的 set_buff 副作用（腿镣 -1）会在
		## rebuild_from_save 时重复执行，统一在 rebuild 之后按快照回写（见下）
	## 2) 棋盘实体重建：在场史莱姆 / 预生成史莱姆 / 本回合新生成标记
	var board_slimes: Array = _rebuild_slimes_from_data(board.get("slimes", []), true)
	## 预生成史莱姆恢复为本回合待生成队列：下一回合敌人回合照常掷骰入场；
	## 并按快照位置点亮出生告警（与 _pre_create_slime 的展示口径一致）。
	## 注意不可丢弃返回值——_slime_create_array 同时被 _create_slime（入场）
	## 与 slime_move_ai（出生点占位阻挡）消费，为空会导致读档后本回合不生成史莱姆
	_slime_create_array = _rebuild_slimes_from_data(board.get("pending", []), false)
	for grid in grids.get_children():
		grid.warning.visible = false
	for slime in _slime_create_array:
		if all_grid_dict.has(slime.enemy_grid_index):
			all_grid_dict[slime.enemy_grid_index].warning.visible = true
	Current.last_slime_create_array = []
	var last_created_grids := {}
	for g in board.get("last_created", []):
		last_created_grids[_arr_to_vec2(g)] = true
	for slime in board_slimes:
		if last_created_grids.has(slime.enemy_grid_index):
			Current.last_slime_create_array.append(slime)
	## 重置后棋盘位置整体回滚，按恢复后的阵型重算不可移动地块（读档分支的
	## AStar 为新建实例，无需重算）
	if from_reset:
		reset_astar_solid()
	## 3) buff 管线重建（set_buff 副作用随后被 apply 覆盖中和，见 BuffSystem 审计注释）
	BuffSystem.rebuild_from_save(data.get("buffs", {}).get("rows", []))
	## 移动力按快照回写（leg-shackles-rebuild-leak 修复）：hero_movement 不在
	## SaveManager.apply 的 run_state 清单内，若在 rebuild 之前写入，重建会重新
	## 执行 ELITE debuff 的 set_buff 副作用（腿镣 hero_movement-1）且无人中和，
	## 每次重置回合/读档净漏 -1（累积后英雄无法移动）。次序对齐既有
	## "先 rebuild、后 apply 覆盖中和"架构：rebuild 之后统一按快照回写一次。
	## rush 系加成不受影响：其 +1 已含在快照值内，_move_granted 恢复为 true
	## 后不会重复叠加。
	Current.hero.hero_movement = int(hero_row.get("hero_movement",
		hero_property[Current.selected_hero]["movement"]))
	## 4) 商店数据与货架 UI 恢复（不随机；金币批刷统一在 refresh_all_ui）
	_restore_shop_from_data(data.get("shop", {}))
	## 5) run 状态灌入（零 setter）+ resonance_ramp + 统一 UI 刷新
	SaveManager.apply(data)
	## 5b) BOSS 固定诅咒实例引用重建（task 4.2）：管线实例为新建，生成时记录的
	## 引用已失效——按关卡配置的固定诅咒 ID 从管线重查挂回（已驱散态查不到实例，
	## 记录空引用 = 保持已驱散态）。置于 apply 之后：count_stage 已灌入，
	## get_current_stage_config 才能按存档关卡查到 BOSS 关配置行
	for slime in board_slimes:
		if is_instance_valid(slime) and slime.is_boss:
			_record_boss_fixed_curse_refs(slime)
	## 6) 关卡派生 UI（目标分/难度图标；由 stage 配置按 count_stage 确定）
	_write_stage_derived_ui()
	## 7) （b1 起不再重放 pre_hero_turn 时序）快照时点已移到"回合前 buff 执行完毕
	##    并等待其完成之后"，时序效果随 run_state/board/buff 行整体灌入；
	##    重放会对 slime_tide 等无守卫累加型 buff 与随机型 buff 二次生效
	## 8) 悬停追踪器：读档路径挂新实例（与正常路径一致）；
	##    重置路径复用既有实例（战场已挂载，避免双实例双写悬停状态）
	if not from_reset:
		add_child(preload("res://scripts/hover_tracker.gd").new())
	## 9) 恢复收口：重置鼠标、补英雄自动选中、刷赋能 UI、刷新预告 HUD、停在"我方回合可操作"、清理恢复标记
	CursorManager.reset_cursor()
	## 补英雄自动选中（design D1）：与新开局面板经 _pre_hero_turn_begin 的同款循环同构，
	## 经 idle.exit() 完成 clicked_hero 赋值——读档路径此前缺失该环节，
	## 技能 UI 的输入 gate（clicked_hero == null → return）会静默吞掉技能输入
	for hero in Current.all_hero_array:
		hero.hero_state_machine.transition_to("idle")
	## 赋能 UI 刷新（design D3）：power_skill 随存档持有而按钮按下态/mask4 不入档，
	## 按 Current.power_skill 真相同步一次，消除读档后的三方失步
	hero_skill_ui._sync_power_ui()
	## 读档恢复的 HUD 预告显式刷新（覆盖读档路径：徽章/预告心即时按恢复后的场况显示）
	_refresh_hud_preview()
	## 读档路径补拍回合边界内存快照（b1）：快照时点位于 pre_hero_turn 时序之后，
	## 灌入数据即"玩家可操作那一刻"的完整状态——补拍后退出保存/重置回合立即可用，
	## 无需先完成一个回合；重置路径锚定原快照不补拍（重复重置不放大重建漂移）
	if not from_reset:
		_capture_turn_boundary()
	_set_turn_button_disabled(false)
	## 恢复收口：解除飘字静音窗口（读档/重置两条出口共用此点，早于 from_reset 分流）
	Current.score_board_float_muted = false
	if from_reset:
		return
	SaveManager.finish_restore()
	print("[SaveManager] 战局恢复完成：关卡 %d · 回合 %d" % [Current._count_stage, Current._count_round])
	## 转场层就绪信号（恢复路径不播开场演出链，装配完成即就绪）
	## 战局选曲（add-scene-bgm）：读档恢复收口后按存档关卡类型选曲
	## （_count_stage 已于 SaveManager.apply 灌入，此处为真值；from_reset 分支
	## 已提前 return 不重选曲——战局进行中 BGM 未被打断，本就正确）
	_apply_stage_bgm()
	## 在场动态切曲（add-scene-bgm）：读档收口按恢复后的真实在场情况复核
	## （精英/BOSS 在场 → 精英曲；已清空 → 常规曲；最终关守卫不动）
	_refresh_battle_bgm()
	EventBus.event_emit("stage_start")

## 按数据行重建史莱姆实例（task 5.2）
## in_tree=true：加入 enemys 并恢复骰面/HP/精英/BOSS/能量描边；
## in_tree=false：重建预生成占位（未入树、点数在下次 _create_slime 掷骰时随机决定）
func _rebuild_slimes_from_data(rows: Array, in_tree: bool) -> Array:
	var built: Array = []
	for row in rows:
		if not row is Dictionary:
			continue
		var scene_name := _scene_name_for_color(str(row.get("color", "green")))
		var slime: Slime = SceneManager.create_scene(scene_name)
		slime.position = grid_index_to_position(_arr_to_vec2(row.get("grid", [0, 0])))
		slime.enemy_hp = int(row.get("hp", 1))
		slime.enemy_type = int(row.get("enemy_type", 1))
		slime.is_elite = bool(row.get("elite", false))
		slime.is_boss = bool(row.get("boss", false))
		## 门槛类型/数量随快照恢复（精英/BOSS 击杀门槛；漏恢复会导致
		## tooltip 显示"需要: ×0"且 check_gate 匹配空类型永远判负、无法击杀）
		slime.gate_type = str(row.get("gate_type", ""))
		slime.gate_count = int(row.get("gate_count", 0))
		## BOSS 弱点已触发状态随快照恢复（一次性语义跨存读；旧档缺键按未触发 false）
		slime.weakness_used = bool(row.get("weakness_used", false))
		## 兜底：门槛字段缺失/为空（旧存档或受污染存档）时按生成规则重掷，
		## 否则空门槛令 check_gate 永远判负，该精英/BOSS 无法击杀
		if (slime.is_elite or slime.is_boss) and slime.gate_type.is_empty():
			if slime.is_boss:
				slime.gate_type = Current.BOSS_GATE_TYPES.pick_random()
				slime.gate_count = Current.BOSS_GATE_COUNT
			else:
				slime.gate_type = Current.ELITE_GATE_TYPES.pick_random()
				slime.gate_count = Current.ELITE_GATE_COUNTS[slime.gate_type]
		if in_tree:
			enemys.add_child(slime)
			## 骰面由点数反查帧（dice_to_frame_dice 为实例普通变量，未入树也可用）
			slime.dice.stop()
			slime.dice.set_frame_and_progress(slime.dice_to_frame_dice.get(int(row.get("point", 1)), 2), 0)
			slime.animated_sprite_2d.play("idle")
		## 描边状态按快照恢复：仅能量史莱姆（青色）保留（design D4——
		## 红/紫描边退场，boss/elite 恢复分支删除；tier 形象由 is_elite/is_boss
		## 标志触发 slime_small.gd 换装，无需描边）
		if bool(row.get("power", false)):
			slime.animated_sprite_2d.material.set_shader_parameter("outline_color", Color(0.0, 18.892, 18.892))
			slime.animated_sprite_2d.material.set_shader_parameter("is_high_light", true)
		built.append(slime)
	return built

## 颜色键 → 史莱姆场景名（反向查 Tools.SLIME_COLOR_DICT，单一来源）
func _scene_name_for_color(color: String) -> String:
	for scene_name in Tools.SLIME_COLOR_DICT:
		if Tools.SLIME_COLOR_DICT[scene_name] == color:
			return scene_name
	return "slime_small"

## 商店状态恢复：数据直写 + 货架 UI 装配（不触发 Current setter——金币批刷统一收口）
func _restore_shop_from_data(shop: Dictionary) -> void:
	var rows: Array = shop.get("buff_rows", [{}, {}, {}])
	shop_buff_1 = rows[0] if rows.size() > 0 else {}
	shop_buff_2 = rows[1] if rows.size() > 1 else {}
	shop_buff_3 = rows[2] if rows.size() > 2 else {}
	## 类型归一：JSON 往返把 buff_price 变 float（购买路径 maxi 运算依赖 int）
	for shop_row in [shop_buff_1, shop_buff_2, shop_buff_3]:
		if shop_row is Dictionary and shop_row.has("buff_price"):
			shop_row["buff_price"] = int(shop_row["buff_price"])
	var bought: Array = shop.get("bought", [false, false, false])
	shop_buff_bought = []
	for i in 3:
		shop_buff_bought.append(bool(bought[i]) if i < bought.size() else false)
	## 镜像购买时的池操作：已购行从 buff_json_data 移除（快照行是解析副本，用深度相等匹配）
	for i in 3:
		if shop_buff_bought[i]:
			var bought_row: Dictionary = [shop_buff_1, shop_buff_2, shop_buff_3][i]
			if not bought_row.is_empty() and buff_json_data.has(bought_row):
				buff_json_data.erase(bought_row)
	## 锁定按钮状态
	var locks: Array = shop.get("lock_states", [false, false, false])
	var lock_buttons: Array = [buff_lock_button_1, buff_lock_button_2, buff_lock_button_3]
	for i in 3:
		lock_buttons[i].button_pressed = bool(locks[i]) if i < locks.size() else false
	## 刷新费用（直写背衬变量，价格标签由 refresh_all_ui 统一直写）
	_buff_refresh_cost = int(shop.get("refresh_cost", 1))
	## 商店金币技能
	shop_coin_skill_row = shop.get("coin_skill_row", {})
	if shop_coin_skill_row is Dictionary and not shop_coin_skill_row.is_empty():
		if shop_coin_skill_row.has("coin_skill_shop_cost"):
			shop_coin_skill_row["coin_skill_shop_cost"] = int(shop_coin_skill_row["coin_skill_shop_cost"])
		shop_coin_skill_icon.texture = load(shop_coin_skill_row["coin_skill_icon"])
		TooltipManager.set_dynamic_tooltip(shop_coin_skill_icon, shop_coin_skill_row, TooltipFormatter.format_coin_skill)
		shop_coin_skill_rlabel.text = "[img=13 ]res://images/ui_icon/coin.png[/img] " + \
			str(shop_coin_skill_row["coin_skill_shop_cost"])
		shop_coin_skill_icon.modulate.a = 1
	else:
		shop_coin_skill_row = {}
		shop_coin_skill_icon.texture = null
		shop_coin_skill_rlabel.text = ""
	shop_coin_skill_bought = bool(shop.get("coin_skill_bought", false))
	if shop_coin_skill_bought:
		shop_coin_skill_button.disabled = true
		shop_coin_skill_icon.modulate.a = 0.3
	## 待处理技能 / 已用 debuff 池
	pending_shop_skill = shop.get("pending_shop_skill", {})
	if not pending_shop_skill is Dictionary:
		pending_shop_skill = {}
	_used_debuff_ids = shop.get("used_debuff_ids", [])
	## 货架图标/价格/tooltip（未购槽位正常展示；已购槽位清空展示）
	var shop_icons: Array = [buff_shop_icon_1, buff_shop_icon_2, buff_shop_icon_3]
	var shop_rlabels: Array = [buff_shop_rlabel_1, buff_shop_rlabel_2, buff_shop_rlabel_3]
	var shop_buttons: Array = [buff_shop_button_1, buff_shop_button_2, buff_shop_button_3]
	var shop_rows: Array = [shop_buff_1, shop_buff_2, shop_buff_3]
	for i in 3:
		if shop_buff_bought[i]:
			shop_icons[i].modulate.a = 0
			shop_buttons[i].disabled = true
			lock_buttons[i].disabled = true
			lock_buttons[i].button_pressed = false
		else:
			shop_icons[i].modulate.a = 1
			shop_buttons[i].disabled = false
			lock_buttons[i].disabled = false
			if shop_rows[i] is Dictionary and not shop_rows[i].is_empty():
				shop_icons[i].texture = load(shop_rows[i]["buff_icon"])
				TooltipManager.set_dynamic_tooltip(shop_icons[i], shop_rows[i], TooltipFormatter.format_buff)
				shop_rlabels[i].text = "[img=13 ]res://images/ui_icon/coin.png[/img] " + \
					str(maxi(0, int(shop_rows[i]["buff_price"]) - Current._buff_price_discount))

## 关卡派生 UI 直写（目标分/难度图标；恢复路径不触发 Current.target_score setter）
func _write_stage_derived_ui() -> void:
	var current_stage_info: Dictionary = {}
	for row in stage_info_json_data:
		if row["stage_num"] == Current._count_stage:
			current_stage_info = row
			break
	target_score.text = str(int(current_stage_info.get("target_score", 300)))
	difficulty_icon.texture = load(current_stage_info.get("stage_type_icon", "res://images/enemy_icon/normal.png"))
	## 难度名走 tr()，悬停时刻才查表翻译（语言热切换实时）
	TooltipManager.set_dynamic_tooltip(difficulty_icon, current_stage_info, _format_difficulty_tooltip)

## 难度图标 tooltip 格式化器（D1 闭包形态）：悬停时按当前语言拼 BBCode
func _format_difficulty_tooltip(info: Dictionary) -> String:
	return "[color=#FFD700][font_size=20]" + tr(str(info.get("stage_type", "普通"))) + "[/font_size][/color]"

## 生成网格（正常路径/读档恢复共用装配）
func _build_grids() -> void:
	for x in range(_removable_map_vec.x):
		for y in range(_removable_map_vec.y):
			var grid = SceneManager.create_scene("grid")
			grid.grid_index = Vector2(x, y)
			grid.position = Vector2(x * grid_size.x + start_pos.x, y * grid_size.y + start_pos.y)
			all_grid_dict[Vector2(x, y)] = grid
			grids.add_child(grid)
	Current.all_grids_array = grids.get_children()

## 配置Astar寻路
func _setup_astar() -> void:
	astar = AStarGrid2D.new()
	astar.region = tile_map_layer.get_used_rect()
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar.update()

## 计算所有地图边缘地块
func _compute_margin_grids() -> void:
	for x in range(_removable_map_vec.x):
		for y in range(_removable_map_vec.y):
			if x == 0 or x == range(_removable_map_vec.x).max() or y == 0 or y == range(_removable_map_vec.y).max():
				_margin_grid.append(Vector2(x, y))

## [x, y] 数组 → Vector2（JSON 往返后元素为 float，显式收敛）
func _arr_to_vec2(arr: Variant) -> Vector2:
	if arr is Array and arr.size() >= 2:
		return Vector2(float(arr[0]), float(arr[1]))
	return Vector2.ZERO

## 随机分配基础分值
## 将总共60点基础分随机分配到1-6点数的骰子上，最低5最高15
func _randomize_base_scores():
	var scores = [5, 5, 5, 5, 5, 5]
	var remaining := 60 - 30  # 剩余30点
	while remaining > 0:
		var idx = randi_range(0, 5)
		if scores[idx] < 15:
			scores[idx] += 1
			remaining -= 1
	Current.one_score = scores[0]
	Current.two_score = scores[1]
	Current.three_score = scores[2]
	Current.four_score = scores[3]
	Current.five_score = scores[4]
	Current.six_score = scores[5]

func grid_index_to_position(grid_index: Vector2) -> Vector2:
	return Vector2(grid_index.x * grid_size.x + start_pos.x, grid_index.y * grid_size.y + start_pos.y)

func position_to_grid_index(_position: Vector2) -> Vector2:
	return Vector2((_position.x - start_pos.x) / grid_size.x, (_position.y - start_pos.y) / grid_size.y)

## 清空所有史莱姆（关卡切换时调用）
func _clear_all_slimes() -> void:
	## 清空所有史莱姆节点
	var _slime_count = enemys.get_child_count()
	for enemy in enemys.get_children():
		enemy.queue_free()
	## 清空预生成列表（防止引用已释放的节点）
	_slime_create_array.clear()
	## 重置史莱姆相关追踪状态
	Current.slime_die_sum = 0
	Current.pattern_kill_sum = 0
	Current.last_slime_create_array = []
	Current.killed_power_slime = false
	## 重置鼠标指向的史莱姆（可能指向已释放的节点）
	Current.slime = null
	## 清除所有网格的 warning 标记
	for grid in grids.get_children():
		grid.warning.visible = false
	## 等待 queue_free 在帧末完成
	await get_tree().process_frame
	print("[slime-reset] 清空了 %d 个史莱姆, enemys 子节点数: %d" % [_slime_count, enemys.get_child_count()])

## 预生成史莱姆
func _pre_create_slime():
	var available_grid_array: Array[Vector2]
	var create_slime_grid_index_array: Array[Vector2]
	var slime_create_num: int
	## 计算可以生成史莱姆的空地块
	for grid_index in all_grid_dict.keys():
		## 判断和已有史莱姆距离小于等于3范围的格子
		if Current.all_enemy_grid_index_array != []:
			for slime_grid_index in Current.all_enemy_grid_index_array:
				if grid_index.distance_to(slime_grid_index) <= 3:
					if grid_index not in Current.all_enemy_grid_index_array and grid_index != Current.hero.hero_grid_index:
						available_grid_array.append(grid_index)
						break
		else:
			if grid_index not in Current.all_enemy_grid_index_array and \
			grid_index != Current.hero.hero_grid_index and \
			grid_index not in _margin_grid:
				available_grid_array.append(grid_index)
	if available_grid_array.size() > 0:
		slime_create_num = clamp(available_grid_array.size(), 1, Current.slime_create_num)
		## 计算距离小于等于3的格子数组

		while create_slime_grid_index_array.size() < slime_create_num:
			var grid_index = available_grid_array.pick_random()
			if ! grid_index in create_slime_grid_index_array:
				create_slime_grid_index_array.append(grid_index)
		for grid_index in create_slime_grid_index_array:
			var slime_sence = slime_scene_array.pick_random()
			var enemy_instantiate = SceneManager.create_scene(slime_sence)
			enemy_instantiate.position = grid_index_to_position(grid_index)
			enemy_instantiate.enemy_grid_index = grid_index
			_slime_create_array.append(enemy_instantiate)
			var grids_array = grids.get_children()
			for grid in grids_array:
				if grid.grid_index == grid_index:
					grid.warning.visible = true


## 封印类 debuff 识别（debuffs 域「封印唯一性」）：按 debuff_id 前缀判定，
## 不改 debuff.json 结构（封印条目已参数化，动结构违背"契约化数据目录"纪律）
static func _is_seal_debuff_id(debuff_id: String) -> bool:
	return debuff_id.begins_with("point_seal_") or debuff_id.begins_with("type_seal_")

## 从severity=="normal"的debuff池中排除已用条目后随机选1个
## 选中条目的debuff_id追加到_used_debuff_ids，返回选中的配置行
## exclude_seals=true：候选再排除全部封印类条目（批内封印唯一，见 _pick_random_debuffs）
## 若池为空返回空Dictionary
func _pick_random_debuff(exclude_seals := false) -> Dictionary:
	var available: Array = []
	for debuff_row in debuff_json_data:
		if debuff_row.get("severity", "normal") == "normal" and \
		debuff_row["debuff_id"] not in _used_debuff_ids and \
		not (exclude_seals and _is_seal_debuff_id(str(debuff_row["debuff_id"]))):
			available.append(debuff_row)
	if available.is_empty():
		return {}
	var picked: Dictionary = available.pick_random()
	_used_debuff_ids.append(picked["debuff_id"])
	return picked

## 批量抽取随机诅咒（debuffs 域「封印唯一性」）：循环调用单条入口且互相排除
## （同一实体的多条随机诅咒共用"排除已用 → 随机选 1 → 追加记录"统一入口），
## 批内抽中任一封印类条目后，剩余候选排除全部封印条目（point_seal_* / type_seal_*）
## 返回选中的配置行数组；池耗尽提前截断，调用方按实际数量施加
func _pick_random_debuffs(count: int) -> Array:
	var picked_rows: Array = []
	var seal_locked := false
	for i in range(count):
		var debuff_row := _pick_random_debuff(seal_locked)
		if debuff_row.is_empty():
			break
		picked_rows.append(debuff_row)
		if _is_seal_debuff_id(str(debuff_row["debuff_id"])):
			seal_locked = true
	return picked_rows

## 精英关配置字段访问（static 纯函数，便于脱离战局实例单测——先例 pick_stage_bgm_path）：
## elite_curse_count 缺省 1、elite_kill_coin 缺省 0（缺省兜底见 slimes-and-bosses 域契约）
static func get_elite_curse_count(stage_config: Dictionary) -> int:
	return int(stage_config.get("elite_curse_count", 1))

static func get_elite_kill_coin(stage_config: Dictionary) -> int:
	return int(stage_config.get("elite_kill_coin", 0))

## 当前关卡配置行查找（共享查找结果；未命中返回空 Dictionary）。
## 精英击杀金币/BOSS 弱点驱散等结算路径复用，不重复遍历 stage_info_json_data
func get_current_stage_config() -> Dictionary:
	for row in stage_info_json_data:
		if int(row.get("stage_num", -1)) == Current.count_stage:
			return row
	return {}

## 按 boss_id 查 BOSS 注册表条目（未命中返回空 Dictionary）。
## boss_id 键控唯一真值源：生成（_spawn_boss_slime）、弱点驱散
## （_dispel_boss_fixed_curses）、读档重建（_record_boss_fixed_curse_refs）三处同源取数
func find_boss_entry(boss_id: String) -> Dictionary:
	if boss_id.is_empty():
		return {}
	for row in boss_info_json_data:
		if str(row.get("boss_id", "")) == boss_id:
			return row
	return {}

## 当前战局应取数的 BOSS 条目（task 2.1 回退链）：
## Current.selected_boss → 第 12 关行 boss_id 兜底 → 空 Dictionary（调用方按字段缺省兜底）
func get_active_boss_entry() -> Dictionary:
	var entry := find_boss_entry(Current.selected_boss)
	if entry.is_empty():
		entry = find_boss_entry(str(get_current_stage_config().get("boss_id", "")))
	return entry

## 从全量 debuff 配置按 debuff_id 查找行（BOSS 固定诅咒/常驻能力按 ID 施加，
## 不限 severity；未命中返回空 Dictionary）
func _find_debuff_row_by_id(debuff_id: String) -> Dictionary:
	for debuff_row in debuff_json_data:
		if str(debuff_row.get("debuff_id", "")) == debuff_id:
			return debuff_row
	return {}

## 生成精英史莱姆（节奏重构后精英关为第 3/6/9 关开局生成；诅咒数量与击杀金币按该关配置）
func _spawn_elite_slime(stage_config: Dictionary = {}):
	## 在随机空格生成1个精英史莱姆
	var empty_grids = []
	for grid_index in all_grid_dict:
		if grid_index not in Current.all_enemy_grid_index_array and grid_index != Current.hero.hero_grid_index:
			empty_grids.append(grid_index)
	if empty_grids.is_empty():
		print("[elite-slime] 没有空格可生成精英史莱姆，跳过")
		return
	var spawn_grid = empty_grids.pick_random()
	var slime_sence = slime_scene_array.pick_random()
	var slime_instantiate = SceneManager.create_scene(slime_sence)
	slime_instantiate.position = grid_index_to_position(spawn_grid)
	slime_instantiate.enemy_grid_index = spawn_grid
	enemys.add_child(slime_instantiate)
	## 设置精英属性
	slime_instantiate.is_elite = true
	var gate_type = Current.ELITE_GATE_TYPES.pick_random()
	slime_instantiate.gate_type = gate_type
	slime_instantiate.gate_count = Current.ELITE_GATE_COUNTS[gate_type]
	## 红/紫描边退场（design D4）：精英视觉标识由独立新形象承担，不再设描边 shader 参数
	## 在场动态切曲（add-scene-bgm）：精英入场即复核战局 BGM（普通关亦适用）
	_refresh_battle_bgm()
	## 按关卡配置施加随机诅咒（缺省 1 条；跨关卡不重复 + 批内封印唯一，
	## 批量入口统一走 _pick_random_debuffs）
	var curse_rows := _pick_random_debuffs(get_elite_curse_count(stage_config))
	var applied_icons := ""
	for debuff_row in curse_rows:
		var buff = load(debuff_row["debuff_res"]).new(debuff_row, self)
		BuffSystem.callv("set_" + debuff_row["debuff_type"], [buff, BuffSystem.buff_type.ELITE])
		## 遥测:精英 debuff 获得
		EventBus.event_emit("buff_acquired", [debuff_row["debuff_id"], "elite"])
		applied_icons += " [img=15 ]" + str(debuff_row["debuff_icon"]) + "[/img]"
	if not curse_rows.is_empty():
		debuff_effect_label.text = tr("精英出现！%s") % applied_icons
		await EffectManager.debuff_change_effect()
	print("[elite-slime] 生成了精英史莱姆: gate=%s count=%d curse_count=%d" % [gate_type, Current.ELITE_GATE_COUNTS[gate_type], curse_rows.size()])

## 生成BOSS史莱姆（根据关卡配置生成）
func _spawn_boss_slime(stage_config: Dictionary = {}):
	var empty_grids = []
	for grid_index in all_grid_dict:
		if grid_index not in Current.all_enemy_grid_index_array and grid_index != Current.hero.hero_grid_index:
			empty_grids.append(grid_index)
	if empty_grids.is_empty():
		print("[boss-slime] 没有空格可生成BOSS史莱姆，跳过")
		return
	var spawn_grid = empty_grids.pick_random()
	var slime_sence = slime_scene_array.pick_random()
	var slime_instantiate = SceneManager.create_scene(slime_sence)
	slime_instantiate.position = grid_index_to_position(spawn_grid)
	slime_instantiate.enemy_grid_index = spawn_grid
	enemys.add_child(slime_instantiate)
	## 设置BOSS属性（task 2.1：按选中 boss_id 查注册表条目取数，字段缺失按默认兜底）
	slime_instantiate.is_boss = true
	var boss_entry := get_active_boss_entry()
	var gate_type: String = str(boss_entry.get("boss_gate_type", Current.BOSS_GATE_TYPES.pick_random()))
	slime_instantiate.gate_type = gate_type
	slime_instantiate.gate_count = int(boss_entry.get("boss_gate_count", Current.BOSS_GATE_COUNT))
	## 红/紫描边退场（design D4）：BOSS 视觉标识由独立新形象承担，不再设描边 shader 参数
	## 在场动态切曲（add-scene-bgm）：BOSS 入场即复核战局 BGM
	## （最终关守卫在 _refresh_battle_bgm 内，维持 BOSS 曲不动）
	_refresh_battle_bgm()
	## 施加BOSS效果：先固定诅咒，后随机诅咒（保留通用性——当前配置随机数为 0，
	## 循环自然跳过），按注册表条目取配置
	var fixed_curses: Array = boss_entry.get("boss_fixed_curses", [])
	## 随机诅咒数量缺省 0（节奏重构：BOSS 不再抽取随机诅咒；字段保留通用性）
	var curse_count: int = int(boss_entry.get("boss_curse_count", 0))
	var applied_debuff_ids: Array = []
	var applied_debuff_icons: String = ""
	## 1. 先施加固定BOSS效果（从全量debuff_json_data按debuff_id查找，不限于severity=normal）
	var fixed_buff_instances: Array = []
	for fixed_id in fixed_curses:
		var fixed_row: Dictionary = _find_debuff_row_by_id(str(fixed_id))
		if not fixed_row.is_empty():
			var buff = load(fixed_row["debuff_res"]).new(fixed_row, self)
			BuffSystem.callv("set_" + fixed_row["debuff_type"], [buff, BuffSystem.buff_type.ELITE])
			## 遥测:BOSS 固定 debuff 获得
			EventBus.event_emit("buff_acquired", [fixed_id, "boss"])
			applied_debuff_ids.append(fixed_id)
			applied_debuff_icons += " [img=15 ]" + str(fixed_row["debuff_icon"]) + "[/img]"
			## 弱点按实例驱散收口（design D4）：记录实例引用，SHALL NOT 走全局清除
			fixed_buff_instances.append(buff)
	## 2. 再从随机池中抽取boss_curse_count个不重复BOSS效果（由_used_debuff_ids统一去重）
	for i in range(curse_count):
		var debuff_row = _pick_random_debuff()
		if debuff_row.is_empty():
			break
		var buff = load(debuff_row["debuff_res"]).new(debuff_row, self)
		BuffSystem.callv("set_" + debuff_row["debuff_type"], [buff, BuffSystem.buff_type.ELITE])
		## 遥测:BOSS 随机 debuff 获得
		EventBus.event_emit("buff_acquired", [debuff_row["debuff_id"], "boss"])
		applied_debuff_ids.append(debuff_row["debuff_id"])
		applied_debuff_icons += " [img=15 ]" + str(debuff_row["debuff_icon"]) + "[/img]"
	## 3. 注册常驻固定能力（task 2.2：按注册表条目 boss_abilities 列表遍历注册；
	## 混沌王条目配置 chaos_transform，其他 BOSS 未配置时不注册。debuff.json 中
	## severity=boss 条目不入随机池；ELITE 生命周期注册 → 击杀/过关清除之外的
	## 常驻语义 + 随存档恢复，design D5）
	for ability_id in boss_entry.get("boss_abilities", []):
		var ability_row: Dictionary = _find_debuff_row_by_id(str(ability_id))
		if ability_row.is_empty():
			print("[boss-slime] WARNING: 常驻能力 %s 配置缺失，跳过常驻能力注册" % str(ability_id))
			continue
		var ability_buff = load(ability_row["debuff_res"]).new(ability_row, self)
		BuffSystem.callv("set_" + ability_row["debuff_type"], [ability_buff, BuffSystem.buff_type.ELITE])
		## 遥测:BOSS 常驻能力注册
		EventBus.event_emit("buff_acquired", [ability_row["debuff_id"], "boss"])
		applied_debuff_icons += " [img=15 ]" + str(ability_row["debuff_icon"]) + "[/img]"
	## task 4.2：记录固定诅咒的 buff 实例引用（弱点按实例驱散收口，不走全局清除）；
	## 读档重建路径由 _restore_run_from_save 在管线重建后按 ID 重查挂回
	slime_instantiate.set_meta("boss_fixed_curse_buffs", fixed_buff_instances)
	debuff_effect_label.text = tr("BOSS出现！%s") % applied_debuff_icons
	await EffectManager.debuff_change_effect()
	## 根据注册表条目的 boss_extra_elites 生成额外精英史莱姆（当前配置为 0 时自然跳过）
	var extra_elites: int = int(boss_entry.get("boss_extra_elites", 0))
	for i in range(extra_elites):
		await _spawn_elite_slime(stage_config)
	print("[boss-slime] 生成了BOSS史莱姆: boss_id=%s entry_hit=%s gate=%s count=%d curse_count=%d extra_elites=%d" % [
		str(boss_entry.get("boss_id", "")), not boss_entry.is_empty(),
		gate_type, slime_instantiate.gate_count, applied_debuff_ids.size(), extra_elites])

## 驱散 BOSS 固定诅咒（弱点达成，design D4 硬约定）：按注册表条目固定诅咒 ID
## 从管线重查实例逐个移除（task 2.2：与 spawn/读档重建同源取数），SHALL NOT
## 调用全局 clear_elite_buff（会连混沌变换等常驻能力一起清，终盘被"白嫖"）；
## 已驱散态记录为空引用列表
func _dispel_boss_fixed_curses(boss_slime: Node2D) -> void:
	for fixed_id in get_active_boss_entry().get("boss_fixed_curses", []):
		var inst: Buff = BuffSystem.get_buff_instance(str(fixed_id))
		if inst != null:
			BuffSystem.remove_buff_instance(inst)
	boss_slime.set_meta("boss_fixed_curse_buffs", [])

## 读档重建后重建 BOSS 固定诅咒实例引用（task 4.2）：管线实例为新建，
## 生成时记录的旧引用已失效——按注册表条目的固定诅咒 ID 从管线重查挂回
## （弱点已驱散的存档查不到实例，按空引用记录 = 保持已驱散态）
func _record_boss_fixed_curse_refs(boss_slime: Node2D) -> void:
	var refs: Array = []
	for fixed_id in get_active_boss_entry().get("boss_fixed_curses", []):
		var inst: Buff = BuffSystem.get_buff_instance(str(fixed_id))
		if inst != null:
			refs.append(inst)
	boss_slime.set_meta("boss_fixed_curse_buffs", refs)

## 移动精英/BOSS史莱姆（同时移动模式）
func _move_elite_boss_slimes():
	var directions = [Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0), Vector2(0, -1)]
	var target_grid_index_array: Array
	## 阶段1：批量计算目标位置并设置（不等待移动完成）
	for _slime in Current.elite_slime_array + Current.boss_slime_array:
		if not is_instance_valid(_slime):
			continue
		var movable_grid_array: Array
		## 找出所有可移动的相邻格子
		for direction in directions:
			var next_grid = _slime.enemy_grid_index + direction
			if next_grid.x >= 0 and next_grid.x < 7 and next_grid.y >= 0 and next_grid.y < 7:
				if next_grid not in Current.all_enemy_grid_index_array and next_grid != Current.hero.hero_grid_index and next_grid not in target_grid_index_array:
					movable_grid_array.append(next_grid)
		## 从可移动数组中随机选一个移动
		if movable_grid_array.size() > 0:
			var target_grid = movable_grid_array.pick_random()
			_slime.target_position = grid_index_to_position(target_grid)
			target_grid_index_array.append(target_grid)
	## 阶段2：统一等待所有史莱姆移动完成
	while Current.has_move_slime:
		await Tools.time_sleep(0.01)

func _create_slime():
	## 生成史莱姆（同时生成模式）
	_set_turn_button_disabled(true)
	## 清空上一回合的史莱姆生成记录，确保点数锁定只修改当前回合的史莱姆
	Current.last_slime_create_array = []
	var grids_array = grids.get_children()
	for grid in grids_array:
		grid.warning.visible = false
	print("[slime-reset] _create_slime: _slime_create_array.size=%d, enemys.get_child_count=%d" % [_slime_create_array.size(), enemys.get_child_count()])
	## 阶段1：批量加入场景树
	var spawned_enemies: Array = []
	for enemy in _slime_create_array:
		if not is_instance_valid(enemy):
			print("[slime-reset] 跳过无效节点")
			continue
		if enemy.enemy_grid_index != Current.hero.hero_grid_index and \
		enemy.enemy_grid_index not in Current.all_enemy_grid_index_array:
			enemys.add_child(enemy)
			Current.last_slime_create_array.append(enemy)
			spawned_enemies.append(enemy)
		else:
			print("[slime-reset] 跳过重叠位置节点: grid=%s hero=%s" % [str(enemy.enemy_grid_index), str(Current.hero.hero_grid_index)])
			enemy.queue_free()
	_slime_create_array.clear()
	## 阶段2：等待所有节点注册到 Current.all_enemy_array
	await get_tree().process_frame
	## 阶段3：并行触发所有骰子动画（波起点只播一组三层，与波内史莱姆数量无关）
	if not spawned_enemies.is_empty():
		AudioManager.play_dice_shake_wave()
	for enemy in spawned_enemies:
		if not is_instance_valid(enemy):
			continue
		enemy.dice.play("roll")
		enemy.animated_sprite_2d.play("roll")
	## 阶段4：统一等待动画时长
	await Tools.time_sleep(1)
	## 阶段5：批量停止动画并设置随机帧
	for enemy in spawned_enemies:
		if not is_instance_valid(enemy):
			continue
		enemy.dice.stop()
		enemy.dice.set_frame_and_progress(dice_point.pick_random(), 0)
		enemy.animated_sprite_2d.play("idle")


## 边缘生成史莱姆
func _create_slime_on_margin_grid():
	## 边缘地块随机生成3个史莱姆
	var available_grid_array: Array[Vector2]
	var create_slime_grid_index_array: Array[Vector2]
	var slime_num: int
	for grid_index in _margin_grid:
		if ! grid_index in Current.all_enemy_grid_index_array:
			available_grid_array.append(grid_index)
	if available_grid_array.size() > 0:
		slime_num = clamp(available_grid_array.size(), 1, 3)
		while create_slime_grid_index_array.size() < slime_num:
			var grid_index = available_grid_array.pick_random()
			if ! grid_index in create_slime_grid_index_array:
				create_slime_grid_index_array.append(grid_index)
		for grid_index in create_slime_grid_index_array:
			var slime_sence = slime_scene_array.pick_random()
			var enemy_instantiate = SceneManager.create_scene(slime_sence)
			enemy_instantiate.position = grid_index_to_position(grid_index)
			enemy_instantiate.enemy_grid_index = grid_index
			_slime_create_array.append(enemy_instantiate)
			var grids_array = grids.get_children()
			for grid in grids_array:
				if grid.grid_index == grid_index:
					grid.warning.visible = true

## 添加能量史莱姆
func _create_power_slime():
	var _normal_slimes = Current.normal_slime_array
	if Current.power_slime_array.size() < Current.power_slime_num and _normal_slimes.size() > 0:
		for i in range(Current.power_slime_num - Current.power_slime_array.size()):
			if _normal_slimes.is_empty():
				break
			var power_slime = _normal_slimes.pick_random()
			if power_slime not in Current.power_slime_array:
				power_slime.animated_sprite_2d.material.set_shader_parameter("outline_color", Color(0.0, 18.892, 18.892))
				power_slime.animated_sprite_2d.material.set_shader_parameter("is_high_light", true)

## 史莱姆移动（同时移动模式）
func slime_move_ai():
	var target_grid_index_array: Array
	var slime_create_grid_index_array: Array
	## 获取所有即将出生的史莱姆位置
	for slime in _slime_create_array:
		slime_create_grid_index_array.append(slime.enemy_grid_index)
	## 阶段1：批量计算目标位置并设置（不等待移动完成）
	for enemy in Current.all_enemy_array:
		var movable_grid_array: Array
		for offset in grid_offset:
			var next_grid_index = enemy.enemy_grid_index + offset
			## 判断是否有英雄、史莱姆、出生点、超出边界
			if Current.hero.hero_grid_index == next_grid_index or \
			Current.all_enemy_grid_index_array.has(next_grid_index) or \
			target_grid_index_array.has(next_grid_index) or \
			slime_create_grid_index_array.has(next_grid_index) or \
			next_grid_index.x < 0 or \
			next_grid_index.x > _removable_map_vec.x - 1 or \
			next_grid_index.y < 0 or \
			next_grid_index.y > _removable_map_vec.y - 1:
				continue
			movable_grid_array.append(next_grid_index)
		## 从可移动数组中随机一个移动
		if movable_grid_array.size() > 0:
			var target_grid_index = movable_grid_array.pick_random()
			var target_position: Vector2 = grid_index_to_position(target_grid_index)
			enemy.target_position = target_position
			target_grid_index_array.append(target_grid_index)
	## 阶段2：统一等待所有史莱姆移动完成
	while Current.has_move_slime:
		await Tools.time_sleep(0.01)

## 史莱姆重掷（design D3：入口统一拒绝精英/BOSS——四个调用方分散，入口是唯一可靠收口）
## 返回是否实际执行（同步返回，无 await）：false = 目标为精英/BOSS 被豁免，
## 其颜色、点数与形象保持原样。单体重掷/重掷颜色调用方据返回值跳过技能消耗；
## 重掷所有照常消耗一次；史莱姆混沌按返回值排除精英/BOSS 后计数。
func slime_reroll(slime: Node2D, only_roll_dice=0, only_roll_color=0) -> bool:
	if slime.is_elite or slime.is_boss:
		print("[slime-reroll] 精英/BOSS 豁免重掷，已拒绝")
		return false
	_execute_slime_reroll(slime, only_roll_dice, only_roll_color)
	return true

## 重掷执行体（保持原 slime_reroll 异步时序；slime_reroll 内 fire-and-forget 调用不变）
func _execute_slime_reroll(slime: Node2D, only_roll_dice=0, only_roll_color=0) -> void:
	var slime_grid_index = slime.enemy_grid_index
	## 获取史莱姆颜色
	#var regex = RegEx.new()
	#regex.compile(".*(?<name>slime.*)\\.tscn")
	#var result = regex.search(slime.scene_file_path)
	#var slime_color = Tools.fetch_slime_scene(slime)
	#if slime_color:
		#var copy_slime_scene_array = slime_scene_array.duplicate()
		#copy_slime_scene_array.pop_at(copy_slime_scene_array.find(slime_color))
	if only_roll_dice:
		await _roll_dice(slime, 1, 0)
	elif only_roll_color:
		## 获取原始点数
		var old_frame = slime.dice.frame
		slime.queue_free()
		var slime_sence = slime_scene_array.pick_random()
		var slime_instantiate = SceneManager.create_scene(slime_sence)
		slime_instantiate.position = grid_index_to_position(slime_grid_index)
		slime_instantiate.enemy_grid_index = slime_grid_index
		enemys.add_child(slime_instantiate)
		## 设置点数
		slime_instantiate.dice.set_frame_and_progress(old_frame, 0)
		await _roll_dice(slime_instantiate, 0, 1)
	else:
		slime.queue_free()
		var slime_sence = slime_scene_array.pick_random()
		var slime_instantiate = SceneManager.create_scene(slime_sence)
		slime_instantiate.position = grid_index_to_position(slime_grid_index)
		slime_instantiate.enemy_grid_index = slime_grid_index
		enemys.add_child(slime_instantiate)
		await _roll_dice(slime_instantiate)
	slime_reroll_finished.emit()

## BOSS 原位变换执行体（混沌变换能力专用，design D5——stage-cadence-weakness-boss）：
## 不重生成实例（queue_free 重建会丢 is_boss/gate_type/weakness_used，破坏读档与弱点）。
## 变点：骰面帧替换（沿用 _roll_dice 掷骰演出与随机帧口径）；变色：先改逻辑色
## （scene_file_path 是 fetch_slime_scene 的唯一真值源，计分/存档/悬停/存读全部跟随），
## 再按新 (tier, 颜色) 原位重刷 slime_small.gd 族色贴图。节奏与普通史莱姆变换一致（1s），
## 完成同样发 slime_reroll_finished（完成计数等待模式统一收口）。
## only_roll_point=true：变点；false：变色（参数名对齐 _execute_slime_reroll 的二选一语义）
func _execute_boss_inplace_transform(slime: Node2D, only_roll_point: bool) -> void:
	if not is_instance_valid(slime):
		return
	if only_roll_point:
		await _roll_dice(slime, 1, 0)
	else:
		## 变色：四族全池随机（可同色重抽——用户定案：不做必换色，
		## 变换可见性由轮换演出承担）
		var new_scene_name: String = slime_scene_array.pick_random()
		## 复用重掷变换演出（design D5）：BOSS tier 表无 body roll——按同构口径
		## 播四色轮换演出（_get_boss_roll_frames，与普通史莱姆场景 roll 同节奏），
		## dice_shake 音效 + 1s 后落到新色 idle；变色保点数，骰面全程不动
		_set_turn_button_disabled(true)
		AudioManager.play_sfx("dice_shake")
		slime.animated_sprite_2d.sprite_frames = slime._get_boss_roll_frames()
		slime.animated_sprite_2d.play("roll")
		await Tools.time_sleep(1)
		if not is_instance_valid(slime):
			slime_reroll_finished.emit()
			return
		slime.scene_file_path = "res://scenes/%s.tscn" % new_scene_name
		slime._apply_tier_visual()
		_set_turn_button_disabled(false)
	slime_reroll_finished.emit()

func _set_stage_debuff(boss=0):
	var curse_debuffs = []
	for debuff_row in debuff_json_data:
		if debuff_row.get("severity", "normal") == "normal":
			curse_debuffs.append(debuff_row)
	if curse_debuffs.is_empty():
		return
	var debuff_row = curse_debuffs.pick_random()
	var buff = load(debuff_row["debuff_res"]).new(debuff_row, self)
	BuffSystem.callv("set_" + debuff_row["debuff_type"], [buff, BuffSystem.buff_type.STAGE])
	## 遥测:关卡 debuff 获得
	EventBus.event_emit("buff_acquired", [debuff_row["debuff_id"], "stage"])
	debuff_effect_label.text = tr("获得BOSS效果  [img=15 ]%s[/img]") % debuff_row["debuff_icon"]

func _set_buff(buff_row):
	if not ResourceLoader.exists(buff_row["buff_res"]):
		print("[WARNING] buff 脚本不存在，跳过: buff_id=%s buff_res=%s" % [buff_row.get("buff_id", "?"), buff_row["buff_res"]])
		return
	var buff = load(buff_row["buff_res"]).new(buff_row, self)
	## buff_type 支持字符串或数组（一个buff注册到多个时序pipeline）
	var buff_types = buff_row["buff_type"]
	if typeof(buff_types) == TYPE_ARRAY:
		for bt in buff_types:
			BuffSystem.callv("set_" + bt, [buff, BuffSystem.buff_type.ALWAYS])
	else:
		BuffSystem.callv("set_" + buff_types, [buff, BuffSystem.buff_type.ALWAYS])
	## 遥测:商店 buff 获得(注册成功后统一记录)（debuff 行无 buff_id，回退 debuff_id）
	EventBus.event_emit("buff_acquired", [buff_row.get("buff_id", buff_row.get("debuff_id", "?")), "shop"])
	# 在buff.set_buff()创建buff_texture后，统一设置元数据
	if buff.buff_texture:
		buff.buff_texture.set_meta("buff_meta", buff.buff_meta)
		buff.buff_texture.set_meta("buff_instance", buff)
	if buff.debuff_texture:
		buff.debuff_texture.set_meta("buff_meta", buff.buff_meta)
		buff.debuff_texture.set_meta("buff_instance", buff)
	## 同族霸主自动注册：购买buff后检查同族数量≥4，自动注册对应霸主buff
	var buff_family = buff.family
	if buff_family != "" and BuffSystem.get_family_count(buff_family) >= 4:
		for overlord_row in buff_json_data:
			if overlord_row.get("family", "") == buff_family and overlord_row.get("auto_activate", false):
				var overlord_id = overlord_row.get("buff_id", "")
				if not BuffSystem.is_buff_registered(overlord_id):
					var overlord = load(overlord_row["buff_res"]).new(overlord_row, self)
					BuffSystem.callv("set_" + overlord_row["buff_type"], [overlord, BuffSystem.buff_type.ALWAYS])

##设置验条刻度
func _set_exp_bar_scale(num_now: int, num_max: int) -> void:
	exp_label.text = str(num_now) + '/' + str(num_max)

## 增加经验
func add_exp(new_exp: int) -> void:
	Current.hero_exp += new_exp
	exp_bar.value = Current.hero_exp
	_set_exp_bar_scale(Current.hero_exp, Current.require_exp)
	## 等待一会让一次攻击下的史莱姆经验全加上再升级
	await Tools.time_sleep(0.2)
	await wait_for_buff_finish()
	await _check_and_level_up()

## 根据卡牌效果生成动态描述（BBCode格式）
func _generate_card_description(effects: Array) -> String:
	var score_names = {"one_score": "一点", "two_score": "二点", "three_score": "三点", "four_score": "四点", "five_score": "五点", "six_score": "六点"}
	var percent_names = {"duizi_percent": "对子倍率", "shunzi_percent": "顺子倍率", "tongse_percent": "同色倍率", "tongdui_percent": "同对倍率", "tongshun_percent": "同顺倍率"}
	var parts := []
	for effect in effects:
		var target = effect["target"]
		var operate = effect["operate"]
		var value = effect["value"]
		var target_name = ""
		match target:
			"all_score":
				target_name = tr("所有点数")
			"all_percent":
				target_name = tr("所有倍率")
			"random_score":
				target_name = tr("随机一个点数")
			"min_score":
				target_name = tr("最低点数")
			"max_score":
				target_name = tr("最高点数")
			_:
				if target in score_names:
					target_name = tr(score_names[target])
				elif target in percent_names:
					target_name = tr(percent_names[target])
				else:
					target_name = target
		var desc = ""
		match operate:
			"add":
				desc = tr("%s[color=green]+%d[/color]") % [target_name, int(value)]
			"sub":
				desc = tr("%s[color=red]-%d[/color]") % [target_name, int(value)]
			"mul":
				if value >= 1.0:
					var pct = roundi((value - 1.0) * 100)
					desc = tr("%s[color=green]+%d%%[/color]") % [target_name, pct]
				else:
					var pct = roundi((1.0 - value) * 100)
					desc = tr("%s[color=red]-%d%%[/color]") % [target_name, pct]
			"set":
				if int(value) == 0:
					desc = tr("%s[color=red]归零[/color]") % target_name
				else:
					desc = tr("%s[color=green]=%d[/color]") % [target_name, int(value)]
			"swap":
				var from_name = ""
				if str(value) in score_names:
					from_name = tr(score_names[str(value)])
				elif str(value) in percent_names:
					from_name = tr(percent_names[str(value)])
				else:
					from_name = str(value)
				desc = tr("%s和%s[color=green]互换[/color]") % [target_name, from_name]
			"copy_from":
				var from_name = ""
				if str(value) in score_names:
					from_name = tr(score_names[str(value)])
				elif str(value) in percent_names:
					from_name = tr(percent_names[str(value)])
				else:
					from_name = str(value)
				desc = tr("%s[color=green]=%s的值[/color]") % [target_name, from_name]
			"set_to_max":
				desc = tr("%s[color=green]=最高点数[/color]") % target_name
			"set_to_avg":
				desc = tr("%s[color=green]=平均值[/color]") % target_name
		parts.append(desc)
	return tr("，").join(parts)

## 对卡牌效果进行随机波动（add/sub 固定 ±2 绝对区间，下限 0）
func _fluctuate_card_effects(effects: Array) -> Array:
	var fluctuated := []
	for effect in effects:
		var new_effect = effect.duplicate()
		var operate = effect["operate"]
		var value = effect["value"]
		if operate == "add" or operate == "sub":
			var v := roundi(value)
			new_effect["value"] = randi_range(maxi(v - 2, 0), v + 2)
		elif operate == "mul":
			var delta = value - 1.0
			var fluctuated_delta = delta * randf_range(0.8, 1.2)
			new_effect["value"] = snappedf(1.0 + fluctuated_delta, 0.01)
		# set, swap, copy_from, set_to_max, set_to_avg: no fluctuation
		fluctuated.append(new_effect)
	return fluctuated

func _set_level_up_card():
	## 生成3个随机卡牌
	var total_weight := 0
	## 计算总权重
	for row in card_level_up_json_data:
		if row['weight'] > 0:
			total_weight += row['weight']
	## 累加权重匹配随机项，获取3条不重复的随机项到组
	var tmp_weight := 0
	level_up_three_card_array = []
	while level_up_three_card_array.size() < 3:
		## 随机总权重
		var random_weight_num = randi_range(1, total_weight)
		for row in card_level_up_json_data:
			if row['weight'] > 0:
				tmp_weight += row['weight']
				if tmp_weight > random_weight_num:
					if row not in level_up_three_card_array:
						level_up_three_card_array.append(row)
						break
	## 对每张卡牌效果进行随机波动
	for i in range(level_up_three_card_array.size()):
		var row = level_up_three_card_array[i].duplicate()
		row["card_effects"] = _fluctuate_card_effects(row["card_effects"])
		row["card_description"] = _generate_card_description(row["card_effects"])
		level_up_three_card_array[i] = row
	## 根据随机结果将数据填入卡牌
	var card_1_texture = load(level_up_three_card_array[0]['card_textrue'])
	card_1.texture_normal = card_1_texture
	card_1_icon.texture = load(level_up_three_card_array[0]['icon_texture'])
	card_1_name.text = tr(level_up_three_card_array[0]['card_name'])
	card_1_description.text = tr(level_up_three_card_array[0]['card_description'])
	var card_2_texture = load(level_up_three_card_array[1]['card_textrue'])
	card_2.texture_normal = card_2_texture
	card_2_icon.texture = load(level_up_three_card_array[1]['icon_texture'])
	card_2_name.text = tr(level_up_three_card_array[1]['card_name'])
	card_2_description.text = tr(level_up_three_card_array[1]['card_description'])
	var card_3_texture = load(level_up_three_card_array[2]['card_textrue'])
	card_3.texture_normal = card_3_texture
	card_3_icon.texture = load(level_up_three_card_array[2]['icon_texture'])
	card_3_name.text = tr(level_up_three_card_array[2]['card_name'])
	card_3_description.text = tr(level_up_three_card_array[2]['card_description'])
	## 重置悬浮缩放，避免上一轮点击时残留放大状态
	for card in [card_1, card_2, card_3]:
		card.scale = Vector2.ONE

## 检查并升级
func _check_and_level_up() -> void:
	if Current.hero_exp >= Current.require_exp:
		Current.level += 1
		## 每5级max_hp+1（仅上限成长，不回血）
		if Current.level % 5 == 0:
			Current.max_hp += 1
		var overflow_exp = Current.hero_exp - Current.require_exp
		## 最多增加到10个史莱姆可以升级
		if Current.require_exp < 10:
			Current.require_exp += 1
		Current.hero_exp = overflow_exp
		## 设置经验条数值
		exp_bar.value = overflow_exp
		exp_bar.max_value = Current.require_exp
		## 设置经验label
		_set_exp_bar_scale(Current.hero_exp, Current.require_exp)
		## 攻击得分演出期间不弹卡：等 skill_attack 全链（含气球/token 演出
		## perform）完成再弹——add_exp 由史莱姆死亡 fire-and-forget 触发，
		## 只等 buff 锁不知道演出在跑，曾致"飘字未播完就弹升级卡"截断演出。
		## 主流程 erase("skill_attack") 后有"等待一会让升级先弹出"的 0.4s
		## 协作窗（见 skill_attack 段），此等待恰在该窗内通过，无死锁
		while "skill_attack" in Current.public_lock_array:
			await Tools.time_sleep(0.1)
		## 设置升级时卡牌UI
		_set_level_up_card()
		## 有其他全局界面操作时等待
		while get_tree().paused:
			await Tools.time_sleep(0.1)
		## 等待他升级界面完成
		while "level_up_ui" in Current.public_lock_array:
			await Tools.time_sleep(0.1)
		Current.public_lock_array.append("level_up_ui")
		## 升级效果
		await EffectManager.level_up_effect(Current.hero.animated_sprite_2d)
		## 弹出升级卡牌选择
		level_up_ui.show()
		## 增加权重
		for row in card_level_up_json_data:
			row["weight"] += 40
		## 防止切换面paused切换导致暂停没有成功
		await Tools.time_sleep(0.1)
		## 暂停
		get_tree().paused = true

## 设置英雄信息
func _set_hero_properties(hero: Hero, properties: Dictionary):
	hero.hero_name = properties.name
	Current.hero = hero
	hero.hero_movement = properties.movement
	hero.position = grid_index_to_position(properties.init_vec)
	## 职业图标
	class_icon.texture = load(properties.class_icon)
	#Current.all_hero_dict[hero.hero_name] = hero
	hero.hero_cmd.connect(_on_hero_cmd)
	var hero_skills_ui = SceneManager.create_scene(hero.hero_name + "_skills")
	hero_skill.add_child(hero_skills_ui)
	hero_skills_ui.name = "skills_root"
	hero_skill_ui = hero_skill.get_node("skills_root/%skill_1")


## 设置3技能的状态脚本
func _set_hero_skill_scripts(hero: Hero):
	var script_path_1 = "res://scripts/skills_state/" + hero.hero_name + "_skill_1.gd"
	var script_path_2 = "res://scripts/skills_state/" + hero.hero_name + "_skill_2.gd"
	var script_path_3 = "res://scripts/skills_state/" + hero.hero_name + "_skill_3.gd"
	var script_1 = load(script_path_1)
	var script_2 = load(script_path_2)
	var script_3 = load(script_path_3)
	hero.skill_1.set_script(script_1)
	hero.skill_2.set_script(script_2)
	hero.skill_3.set_script(script_3)

## 可变参数信号
func _on_hero_cmd(cmd_name: String, event: InputEvent = null):
	if event != null:
		call(cmd_name, event)
	else:
		call(cmd_name)

## 投骰子动画
func _roll_dice(slime_instantiate, roll_dice=1, roll_color=1):
	if not is_instance_valid(slime_instantiate):
		return
	AudioManager.play_sfx("dice_shake")
	_set_turn_button_disabled(true)
	if roll_dice:
		slime_instantiate.dice.play("roll")
	if roll_color:
		slime_instantiate.animated_sprite_2d.play("roll")
	await Tools.time_sleep(1)
	if not is_instance_valid(slime_instantiate):
		return
	if roll_dice:
		slime_instantiate.dice.stop()
		slime_instantiate.dice.set_frame_and_progress(dice_point.pick_random(), 0)
	if roll_color:
		slime_instantiate.animated_sprite_2d.play("idle")
	_set_turn_button_disabled(false)

## 显示英雄移动网格
func show_move_range():
	var hero = Current.hero
	Current.movable_grid_index_array.append(hero.hero_grid_index)
	var grid_index_array = [hero.hero_grid_index]
	var next_iter_grid_index_array: Array
	## 根据移动力决定迭代次数
	for i in range(hero.hero_movement):
		## 从原点找四周可以移动的格子，四个格子作为下次迭代的原点继续迭代
		for grid_index in grid_index_array:
			for offset in grid_offset:
				var next_grid_index = grid_index + offset
				## 判断有英雄或者敌人占位
				if Current.all_hero_grid_index_array.has(next_grid_index) or \
				Current.all_enemy_grid_index_array.has(next_grid_index):
					continue
				## 判断是否已经加入可移动数组
				if next_grid_index in Current.movable_grid_index_array:
					continue
				## 可移动数组
				Current.movable_grid_index_array.append(next_grid_index)
				## 下次迭代用的数组
				next_iter_grid_index_array.append(next_grid_index)
		grid_index_array = next_iter_grid_index_array
		next_iter_grid_index_array = []
	## 显示可移动范围
	for grid_index in all_grid_dict:
		if grid_index in Current.movable_grid_index_array:
			all_grid_dict[grid_index].range.visible = true

## 隐藏英雄移动网格
func hide_move_range():
	Current.movable_grid_index_array = []
	for grid_index in all_grid_dict:
		all_grid_dict[grid_index].range.visible = false

## 英雄移动路径
func hero_move(event: InputEvent = null):
	if Current.id_path.size() > 0:
		return
	var hero = Current.clicked_hero
	## 用鼠标点击位置计算目标格子索引，而非依赖 Current.grid_index
	var target_grid_index: Vector2
	if event != null:
		## event.global_position 是视口坐标，需转换为世界坐标后再 to_local
		var world_pos = get_viewport().canvas_transform.affine_inverse() * event.global_position
		var local_pos = to_local(world_pos)
		target_grid_index = position_to_grid_index(local_pos).floor()
	else:
		target_grid_index = Current.grid_index
	## 判断目标位置不在移动围内或有其他棋子，则不能移动
	if not Current.movable_grid_index_array.has(target_grid_index) \
	or Current.all_hero_grid_index_array.has(target_grid_index) \
	or Current.all_enemy_grid_index_array.has(target_grid_index):
		return
	Current.id_path = astar.get_id_path(hero.hero_grid_index, target_grid_index)
	Current.grids_moved_this_turn = Current.id_path.size() - 1
	print(Current.id_path)
	EventBus.event_emit("do_post_hero_move_buff")

## 显示技能可点击范围
func show_skill_range():
	skill_system.show_skill_range(Current.clicked_hero.hero_name, Current.skill_num)

## 隐藏技能可点击范围
func hide_skill_range():
	skill_system.hide_skill_range()

## 显示技能伤害范围
func show_skill_attack():
	skill_system.show_skill_attack(Current.clicked_hero.hero_name, Current.skill_num)

## 隐藏技能伤害范围
func hide_skill_attack():
	skill_system.hide_skill_attack()

## 回合操作
var _turn_processing := false
func _turn_process():
	if _turn_processing:
		return
	_turn_processing = true
	## 敌人回合期间禁用回合结束按钮
	_set_turn_button_disabled(true)
	## 敌人回合
	_turn_clean()
	## 后期回合（8-10回合）史莱姆生成翻倍
	Current.slime_create_num = 3  ## 重置为基础值
	if Current.count_round >= 8 and Current.count_round <= 10:
		Current.slime_create_num = 6
	## 读取并消耗slime_tide_pending和swarm_call_pending标记
	if Current.slime_tide_pending > 0:
		Current.slime_create_num += Current.slime_tide_pending
		Current.slime_tide_pending = 0
	if Current.swarm_call_pending > 0:
		Current.slime_create_num += Current.swarm_call_pending
		Current.swarm_call_pending = 0

	## 第8回合显示危险提示
	if Current.count_round == 8:
		stage_effect_label.text = tr("危险⚠️")
		await EffectManager.stage_change_effect()
	## 等待回合船动画
	while "turn_ship_animation" in Current.public_lock_array:
		await Tools.time_sleep(0.05)
	## 生成史莱姆加入节点
	await _create_slime()
	## 回合开始显式刷新 HUD 预告（slime-count-eat-heart-hud）：
	## 预告史莱姆入场完成后徽章/预告心按最新场上数量重算（覆盖读档恢复与新一关首回合路径）
	_refresh_hud_preview()
	## 史莱姆预生成和告警信息
	_pre_create_slime()
	## 保证骰子动画完成
	while "slime_chaos_buff" in Current.public_lock_array:
		await Tools.time_sleep(0.05)
	## 移动精英/BOSS史莱姆（等待移动完成再继续，防止玩家在移动期间操作）
	await _move_elite_boss_slimes()
	## 生成能量史莱姆
	_create_power_slime()
	## 玩家回合前
	_pre_hero_turn_begin()
	_turn_processing = false

## 技能结算
func skill_attack():
	## 攻击的时候禁用合结束按钮
	_set_turn_button_disabled(true)
	await skill_system.skill_attack()
	Current.public_lock_array.erase("skill_attack")
	Current.is_attacked = true
	## 执行敌人回合前buff
	EventBus.event_emit("do_pre_enemy_turn_buff")
	## 等待buff处理完成
	await wait_for_buff_finish()
	## 等待一会让升级先弹出
	await Tools.time_sleep(0.4)
	## 有其他全局界面操作时等待（主要是升级）
	while "level_up_effect" in Current.public_lock_array:
		await Tools.time_sleep(0.1)
	while get_tree().paused:
		await Tools.time_sleep(0.1)
	## 攻击结算后，得分累计回血（在检查过关之前，确保血瓶即时获得）
	_apply_score_heal()
	## 更新连续得分回合数（连击风暴/连击狂热用）
	if Current.once_total_score > 0:
		Current.consecutive_score_turns += 1
	else:
		Current.consecutive_score_turns = 0
	## 清空单次总分（移至此处，确保 _apply_score_heal 能正确读取 once_total_score）
	Current.once_total_score = 0
	## 检查过关
	var stage_cleared = await _check_stage_clear()
	## 等待过关结算
	while clear_stage_ui.visible == true:
		await Tools.time_sleep(0.2)
	## 等待关卡切换完成
	while "stage_transition" in Current.public_lock_array:
		await Tools.time_sleep(0.1)
	## 过关后不再扣血，但需要执行敌人回合（生成新关卡史莱姆、设置玩家回合）
	if stage_cleared:
		await _turn_process()
		## 回合边界成对时序（b1）：回合前 buff 执行 → 等待完成 → 快照 → 启用按钮
		EventBus.event_emit("do_pre_hero_turn_buff")
		await wait_for_buff_finish()
		_capture_turn_boundary()
		_set_turn_button_disabled(false)
		return
	## 攻击结算后，基于当前场上残留史莱姆扣血
	_apply_hp_damage()
	## 敌人回合
	await _turn_process()
	## 执行玩家回合前buff
	EventBus.event_emit("do_pre_hero_turn_buff")
	## 等待buff处理完成（b1：快照收口在回合前 buff 完成之后、启用按钮之前）
	await wait_for_buff_finish()
	_capture_turn_boundary()
	_set_turn_button_disabled(false)

##等待buff执行完成
func wait_for_buff_finish():
		while Current.buff_lock_array.size() > 0:
			for lock_name in Current.buff_lock_array:
				await Tools.time_sleep(0.05)

## 跳过回合按钮按下
func _on_turn_button_pressed() -> void:
	_set_turn_button_disabled(true)
	## 等待英雄移动完
	while Current.id_path.size() > 0:
		await Tools.time_sleep(0.01)
	## 跳过回合：断连击（连击风暴用）
	Current.last_turn_attacked = false
	Current.consecutive_score_turns = 0
	## 跳过回合：生成随机骰子放入掉落格子，不再+1能量
	var color_options := ["red", "green", "blue", "yellow"]
	var random_color: String = color_options[randi_range(0, 3)]
	var random_point: int = randi_range(1, 6)
	var random_dice: Array = [random_color, random_point]
	## 如果掉落格子已有骰子，弹出选择
	if Current.drop_slot_dice != null:
		Current.public_lock_array.append("drop_selection")
		var drop_selection_ui = get_node("drop_selection_ui")
		drop_selection_ui.setup([Current.drop_slot_dice.duplicate(), random_dice])
		## 等待玩家选择完成
		while "drop_selection" in Current.public_lock_array:
			await Tools.time_sleep(0.05)
		if Current.has_meta("drop_selection_result"):
			Current.drop_slot_dice = Current.get_meta("drop_selection_result")
			Current.remove_meta("drop_selection_result")
	else:
		Current.drop_slot_dice = random_dice
	## 跳过回合也会掉落骰子，触发掉落奖励buff
	Current.dropped_dice_count = 1  ## 跳过回合只掉落1个新骰子
	await _trigger_drop_bonus()
	## 执行敌人回合前buff
	EventBus.event_emit("do_pre_enemy_turn_buff")
	## 等待buff处理完成
	await wait_for_buff_finish()
	## 检查过关
	var stage_cleared = await _check_stage_clear()
	## 等待过关结算
	while clear_stage_ui.visible == true:
		await Tools.time_sleep(0.2)
	## 过关后不再扣血，但需要执行敌人回合（生成新关卡史莱姆、设置玩家回合）
	if stage_cleared:
		await _turn_process()
		## 回合边界成对时序（b1）：回合前 buff 执行 → 等待完成 → 快照 → 启用按钮
		EventBus.event_emit("do_pre_hero_turn_buff")
		await wait_for_buff_finish()
		_capture_turn_boundary()
		_set_turn_button_disabled(false)
		return
	## 跳过回合不攻击，不触发得分回血（once_total_score为0）
	## 跳过回合后，基于当前场上残留史莱姆扣血
	_apply_hp_damage()
	## 回合处理
	await _turn_process()
	## 执行玩家回合前buff
	EventBus.event_emit("do_pre_hero_turn_buff")
	## 等待buff处理完成（b1：快照收口在回合前 buff 完成之后、启用按钮之前）
	await wait_for_buff_finish()
	_capture_turn_boundary()
	_set_turn_button_disabled(false)
	## 测试

## 回合按钮视觉按下态(由 button_down/up 信号驱动,用于同步内容偏移)
var _turn_button_visual_pressed := false

## 同步回合按钮内容(scale_wrapper3)偏移:按下或禁用时下移1px,否则回原位
func _sync_turn_button_content_offset() -> void:
	scale_wrapper3.position.y = 1.0 if (turn_button.disabled or _turn_button_visual_pressed) else 0.0

## 设置回合按钮禁用状态并同步内容偏移
func _set_turn_button_disabled(state: bool) -> void:
	turn_button.disabled = state
	_sync_turn_button_content_offset()

## 让label跟着按钮下降(含禁用态,偏移由 _sync 统一计算)
func _on_turn_button_button_down() -> void:
	_turn_button_visual_pressed = true
	_sync_turn_button_content_offset()
## 让label跟着按钮回弹
func _on_turn_button_button_up() -> void:
	_turn_button_visual_pressed = false
	_sync_turn_button_content_offset()

## ============================================================
## 重置回合按钮（原"撤回移动"，design D1/D3）
## ============================================================

## 重置回合按钮按下（快捷键 R）：把回合边界内存快照整体恢复到战场。
## 门控（design D3）：处于玩家回合 && 未攻击 && 锁外（action_lock=false 且
## public_lock_array 为空）；门控不满足或无可用快照时按下无任何状态变化
## （与既有按钮守卫惯例一致）。门控满足时不做脏标记检测——本回合无变化时
## 按下即恢复到相同状态（无可感知变化），次数不限。
func _on_reset_turn_button_pressed() -> void:
	if Current.turn != "hero_turn" or Current.is_attacked:
		return
	if Current.action_lock or not Current.public_lock_array.is_empty():
		return
	var snapshot: Dictionary = SaveManager.get_last_snapshot()
	if snapshot.is_empty():
		return
	_restore_run_from_save(snapshot, true)

## 回合的清理工作
func _turn_clean():
	## 重置英雄能
	EventBus.event_emit("reset_all_hero_skills")
	## 重置金币技能
	EventBus.event_emit("reset_cursor")
	## 重置击杀过能量史莱姆标记
	Current.killed_power_slime = false
	## 重置掉落格子骰子消耗标记（每回合开始时重置）
	Current.drop_slot_consumed_this_turn = false
	## 增加回合数
	Current.count_round += 1
	## 进入敌人回合
	Current.turn = "enemy_turn"

## 场上有效史莱姆统计（单一口径：enemys 有效子节点；结算/徽章/预告心共用）
func _get_field_slime_count() -> int:
	## 计算场上史莱姆数量（预告史莱姆未入树，天然不计入）
	var slime_count = 0
	for _slime in Current.all_enemy_array:
		if is_instance_valid(_slime):
			slime_count += 1
	return slime_count

## HP扣血预告计算（design D1 单一预览入口，UI 与结算共用同一份公式）：
## 返回"若当前时刻立即结算将扣除的血量"
func _get_pending_hp_damage() -> int:
	## 防御公式扣血: damage = max(0, ceil((slime_count - defense) / 3))
	var effective: int = _get_field_slime_count() - Current.player_defense
	var damage: int = ceili(effective / 3.0) if effective > 0 else 0
	## 铁胃减伤：最终伤害-1（最少0）
	if damage > 0 and Current.iron_stomach_reduction > 0:
		damage = maxi(0, damage - Current.iron_stomach_reduction)
	return damage

## HP扣血逻辑：根据场上史莱姆数量阶梯扣血
func _apply_hp_damage():
	var damage: int = _get_pending_hp_damage()
	if damage > 0:
		Current.player_hp -= damage
		## 掉血音效：实际扣血发生时一声（无扣血不发声；读档灌入不经此函数天然无声）
		AudioManager.play_sfx("damage_taken", 0.0, 0.0, DAMAGE_TAKEN_VOLUME_DB)
		## HP扣减视觉反馈
		if has_node("round_process_bar/hp_bar"):
			var hp_bar = get_node("round_process_bar/hp_bar")
			if hp_bar.has_method("play_damage_effect"):
				hp_bar.play_damage_effect()

## 回合开始/读档恢复的 HUD 预告显式刷新（task 4.1）：
## 徽章数量与预告心按最新场况重建，轮询为兜底、此处保证确定性刷新
func _refresh_hud_preview() -> void:
	if hud_hp_bar and hud_hp_bar.has_method("update_hearts"):
		hud_hp_bar.update_hearts(Current._player_hp, Current._max_hp, _get_pending_hp_damage())
	if slime_count_badge and slime_count_badge.has_method("refresh"):
		slime_count_badge.refresh()


## 得分累计回血结算（在扣血之前调用）
func _apply_score_heal() -> void:
	if Current.once_total_score <= 0:
		return
	## 累加本回合得分
	Current.score_heal_accumulated += Current.once_total_score
	## 有效阈值（不再受嗜血战意或逆境翻盘降低）
	var effective_threshold := Current.score_heal_threshold
	## 本波发放数：单波多瓶合并为一次获得特效，数量口径与音效单波一声一致
	var granted := 0
	## 进度条显示冻结（试听反馈「血瓶经验满值→白闪→再归零」）：抑制 setter 链
	## 即时进度刷新，满值保持到白闪结束，由 potion_gain_effect 闪后落定；
	## 无发放分支（如满瓶储备）立即解除。置位在累计加分刷新之后（凑齐过程的
	## 填条保持实时，只冻结发放时刻的清零/缩水）
	Current.score_heal_ui_muted = true
	## 循环检查阈值获得血瓶
	while Current.score_heal_accumulated >= effective_threshold and Current.potion_count < Current.potion_max:
		## 有嗜血战意时溢出保留，无时清零
		if BuffSystem.is_buff_registered("blood_fury"):
			Current.score_heal_accumulated -= effective_threshold
		else:
			Current.score_heal_accumulated = 0
		## 获得血瓶
		Current.potion_count += 1
		granted += 1
		## 获得血瓶音：发放分支同刻一声；单波多瓶经短去重窗只响一声
		AudioManager.play_sfx("potion_gain", 0.0, POTION_GAIN_DEDUP_WINDOW, POTION_GAIN_VOLUME_DB)
		## 基础阈值上涨（不受修正影响）
		Current.score_heal_threshold += Current.score_heal_threshold_increase
		## 重新计算有效阈值（阈值已上涨）
		effective_threshold = Current.score_heal_threshold
	## 本波获得特效：循环结束后按本波发放数调用一次（potion-gain-fx design D1：
	## 收口在发放点而非 potion_count setter——单波多瓶合并一次演出，避免 setter
	## 方案同帧对同一图标叠加多个 scale tween）；fire-and-forget 不阻塞结算演出。
	## 白闪结束后由特效侧解除进度冻结并落定真实值
	if granted > 0:
		EffectManager.potion_gain_effect(granted)
	else:
		## 无发放（如满瓶储备）：无白闪演出，立即解除冻结并按真实值刷新
		Current.score_heal_ui_muted = false
		Current._update_score_heal_ui()
	## 嗜血战意溢出封顶：血瓶已满时accumulated不超过effective_threshold
	if BuffSystem.is_buff_registered("blood_fury") and Current.potion_count >= Current.potion_max:
		if Current.score_heal_accumulated > effective_threshold:
			Current.score_heal_accumulated = effective_threshold

## 触发掉落奖励buff（跳过回合时也需要触发）
func _trigger_drop_bonus():
	if Current.dropped_dice_count <= 0:
		return
	var trigger_buffs = BuffSystem.get_buffs_by_tag("drop_bonus_trigger")
	for buff in trigger_buffs:
		## 飘字图标归属窗口（读取方见 EffectManager.float_context_buff）
		EffectManager.float_context_buff = buff
		await buff.process_buff()
		EffectManager.float_context_buff = null

func _pre_hero_turn_begin():
	## 绝境霸主免死检查：若拥有免死且未消耗，则HP=1不死亡
	if Current.player_hp <= 0 and Current.has_death_immunity and not Current.death_immunity_used:
		Current.death_immunity_used = true
		Current.player_hp = 1
		# 免死救场闪光：绝境霸主图标亮一次（保留原 print）
		var desperation_overlord = BuffSystem.get_buff_instance("desperation_overlord")
		if desperation_overlord:
			desperation_overlord.flash_icon()
		print("绝境霸主免死触发！HP恢复至1")
	## 判断失败：HP<=0时游戏结束
	if Current.player_hp <= 0:
		print("游戏失败")
		## 遥测:run 结束(失败)
		EventBus.event_emit("run_end", ["fail"])
		get_tree().paused = true
	## 兜底恢复回合按钮
	_set_turn_button_disabled(false)
	## 重置英雄状态
	for hero in Current.all_hero_array:
		hero.hero_state_machine.transition_to("idle")
	## 重新计算不可移动地块
	reset_astar_solid()
	## 重置已移动标记
	Current.is_moved = false
	## 重掷已攻击标记
	Current.is_attacked = false
	## 重置本回合移动格数
	Current.grids_moved_this_turn = 0
	## 恢复鼠标
	CursorManager.reset_cursor()
	EventBus.event_emit("hide_all_skills")
	## 下回合开始
	Current.turn = "hero_turn"
	## 重置回合按钮按门控收口刷新（design D3）：turn/is_attacked 直写不触发
	## 按钮联动，回合开始处显式刷一次，保证"玩家回合且未攻击时始终可用"
	Current._update_reset_turn_button_state()

func reset_astar_solid() -> void:
	## 重新计算不可移动地块
	for grid in grids.get_children():
		astar.set_point_solid(grid.grid_index, false)
	for grid_index in Current.all_enemy_grid_index_array:
		astar.set_point_solid(grid_index, true)

## 判断是否过关
func _check_stage_clear() -> bool:
	if Current.total_score >= Current.target_score:
		## 回合固定金币
		var stage_add_coin = 1
		Current.count_add_coins += stage_add_coin
		## 显示剩余HP奖励的金币（1点HP = 1金币）
		var hp_add_coin = Current.player_hp
		Current.count_add_coins += hp_add_coin
		#var add_coin := 0
		#for i in range(10 - Current.count_round):
			#add_coin += 1
			#stage_coin_label_2.text = str(add_coin)
			#await Tools.time_sleep(0.1)
		## 过关时骰型等级奖励累计
		var dice_type_add_coin = Current.dice_type_add_coin
		Current.count_add_coins += dice_type_add_coin
		await _do_stage_clear_effect(stage_add_coin, hp_add_coin, dice_type_add_coin)
		## 以战养战：过关时floor(残余史莱姆/3)HP（阶梯式）
		if BuffSystem.is_buff_registered("sustain"):
			var sustain_slime_count = 0
			for _slime in Current.all_enemy_array:
				if is_instance_valid(_slime):
					sustain_slime_count += 1
			if sustain_slime_count > 0:
				var sustain_heal = floori(sustain_slime_count / 3.0)
				if sustain_heal > 0:
					Current.player_hp = mini(Current.player_hp + sustain_heal, Current.max_hp)
					if has_node("round_process_bar/hp_bar"):
						var hp_bar = get_node("round_process_bar/hp_bar")
						if hp_bar.has_method("play_heal_effect"):
							hp_bar.play_heal_effect()
		## 生机霸主：vitality系≥4时激活，过关时hp+1；若满血则max_hp+1
		if BuffSystem.get_family_count("vitality") >= 4:
			if Current.player_hp < Current.max_hp:
				Current.player_hp += 1
			else:
				Current.max_hp += 1
				Current.player_hp = Current.max_hp
			# 生机霸主过关触发：仅闪霸主自身图标（不再联动闪烁同族）
			var vitality_overlord = BuffSystem.get_buff_instance("vitality_overlord")
			if vitality_overlord:
				vitality_overlord.flash_icon()
		## 遥测:过关事件(置于 clear_stage_buff 之前,保证 buff 明细含本关条目)
		## 第 4 参 = 本关精英击杀金币（design D3：金币流入既有 stage_clear 遥测
		## 金额口径，不新增事件类型）
		EventBus.event_emit("stage_clear", [stage_add_coin, hp_add_coin, dice_type_add_coin, Current.stage_kill_coin])
		## 清理关卡buff
		EventBus.event_emit("clear_stage_buff")
		return true
	return false

func _do_stage_clear_effect(stage_add_coin, hp_add_coin, dice_type_add_coin):
	## 陈旧 tooltip 回收（tooltip-over-settlement 修复）：结算弹出即暂停树，
	## mouse_exited 不再派发，悬停残留 tooltip 会以 layer 100 叠在结算纸上方
	## 遮挡内容；打开时刻统一回收一次
	TooltipManager.hide_tooltip()
	## 万一有升级让升级先出现
	await Tools.time_sleep(0.1)
	while get_tree().paused:
		await Tools.time_sleep(0.05)
	get_tree().paused = true
	## 公共锁登记（pause_ui 的 ESC 守卫只认 public_lock_array）：结算金币画面期间禁止 ESC
	## 切暂停；否则关暂停把 paused 拍回 false，WHEN_PAUSED 的本面板收不到输入（确定按钮失活）
	Current.public_lock_array.append("stage_clear")
	## 纸
	clear_stage_ui.show()
	## 过关音效：纸面铺下动画开始的第一时刻一声（progression-sfx「纸落下即响」，
	## 试听反馈修订：早于"过关"标题显示与第一行打字机）；AudioManager 为
	## PROCESS_MODE_ALWAYS，全局暂停态照常播完；fire-and-forget 不延后打字机/
	## 金币滚动节奏（音量见 STAGE_CLEAR_VOLUME_DB）
	AudioManager.play_sfx("stage_clear", 0.0, 0.0, STAGE_CLEAR_VOLUME_DB)
	await EffectManager.top_to_bottom_effect(paper_texture, 0.5)
	## 标题
	clear_stage_label.show()
	## 第一行（逐字配音：每字符显现同刻一声，音量试听校准见 TYPEWRITER_KEY_VOLUME_DB）
	stage_clear_label_1.show()
	## 打字机逐字前缀赋值会让每个前缀都重新过翻译查表（前缀无键 → 中文现形，打满才翻面）；
	## 先 tr 成整句再喂打字机，全程显示译文（键以场景原始中文为准，_hide_all 每次复位）
	await EffectManager.typewriter_effect(stage_clear_label_1, tr(stage_clear_label_1.text), 0.5, 1, true, TYPEWRITER_KEY_VOLUME_DB)
	stage_coin_rlabel_1.show()
	stage_coin_label_1.show()
	await EffectManager.label_num_rolling_effect(stage_coin_label_1, stage_add_coin, 1, true)
	## 第二行
	stage_clear_label_2.show()
	await EffectManager.typewriter_effect(stage_clear_label_2, tr(stage_clear_label_2.text), 0.5, 1, true, TYPEWRITER_KEY_VOLUME_DB)
	stage_coin_rlabel_2.show()
	stage_coin_label_2.show()
	await EffectManager.label_num_rolling_effect(stage_coin_label_2, hp_add_coin, 1, true)
	## 第三行
	stage_clear_label_3.show()
	await EffectManager.typewriter_effect(stage_clear_label_3, tr(stage_clear_label_3.text), 0.5, 1, true, TYPEWRITER_KEY_VOLUME_DB)
	stage_coin_rlabel_3.show()
	stage_coin_label_3.show()
	await EffectManager.label_num_rolling_effect(stage_coin_label_3, dice_type_add_coin, 1, true)
	## 汇总金币（B 方案）：总数 = 三行明细之和，与本刻实际入账一致——
	## 精英击杀币在击杀瞬间已即时入账 total_coins 并有"精英击杀! +N"合并飘字
	## （slime_small die 收口），不再计入本行，避免"明细加不出总数"的观感矛盾
	stage_coin_rlabel_4.show()
	stage_coin_label_4.show()
	await EffectManager.label_num_rolling_effect(
		stage_coin_label_4,
		stage_add_coin + hp_add_coin + dice_type_add_coin,
		1,
		true
		)
	stage_clear_button.disabled = false
	stage_clear_button.show()

## 修改数值
func _modifiy_value(original_value: int, operate: String, value: float) -> int:
	var modified_value: float
	match operate:
		'add':
			modified_value = original_value + value
		'sub':
			modified_value = original_value - value
		'mul':
			modified_value = original_value * value
		'div':
			modified_value = original_value / value
	return maxi(roundi(modified_value), 0)

## 应用卡牌效果（支持多效果链）
func _apply_card_effect(effect: Dictionary):
	var target = effect["target"]
	var operate = effect["operate"]
	var value = effect["value"]
	## 所有点数基础分名称数组
	var score_names = ["one_score", "two_score", "three_score", "four_score", "five_score", "six_score"]
	## 所有倍率名称数组
	var percent_names = ["duizi_percent", "shunzi_percent", "tongse_percent", "tongdui_percent", "tongshun_percent"]
	## 封印态写入守卫（seal-absorb-guard，design D5）：
	##   增量族（add/sub/mul/div）→ 目标被封印时按记账口径吸收（显示/表保持 0）；
	##   设值族（set/swap/copy_from/set_to_max/set_to_avg）→ 覆盖语义与吸收冲突，
	##   对被封印目标不生效（跳过该条效果）。
	var setting_family: bool = operate in ["set", "swap", "copy_from", "set_to_max", "set_to_avg"]
	## 处理特殊target
	match target:
		"all_score":
			## 对所有点数基础分执行操作（逐点守卫）
			for score_name in score_names:
				var point: int = score_names.find(score_name) + 1
				if setting_family:
					if BuffSystem.is_point_sealed(point):
						continue
				elif BuffSystem.absorb_base_operate(point, operate, value):
					continue
				var current_val = Current.get(score_name)
				Current.set(score_name, _modifiy_value(current_val, operate, value))
			return
		"all_percent":
			## 对所有倍率执行操作（逐型守卫）
			for percent_name in percent_names:
				var dice_type: String = percent_name.trim_suffix("_percent")
				if setting_family:
					if BuffSystem.is_type_sealed(dice_type):
						continue
				elif BuffSystem.absorb_type_operate(dice_type, operate, value):
					continue
				var current_val = Current.get(percent_name)
				var new_val = _modifiy_value(current_val, operate, value)
				Current.set(percent_name, new_val)
				_update_multiplier_dict(percent_name, operate, value)
			return
		"random_score":
			## 随机选择一个点数
			var random_name = score_names[randi_range(0, 5)]
			var random_point: int = score_names.find(random_name) + 1
			if BuffSystem.is_point_sealed(random_point):
				## 封印态：设值族跳过；增量族按记账吸收（显示保持 0）
				if not setting_family:
					BuffSystem.absorb_base_operate(random_point, operate, value)
				return
			if operate == "set":
				Current.set(random_name, maxi(int(value), 0))
			elif operate == "set_to_avg":
				var avg = _get_score_average()
				Current.set(random_name, maxi(avg, 0))
			else:
				var current_val = Current.get(random_name)
				Current.set(random_name, _modifiy_value(current_val, operate, value))
			return
		"min_score":
			## 最低点数
			var min_name = _get_min_score_name()
			var min_point: int = score_names.find(min_name) + 1
			if BuffSystem.is_point_sealed(min_point):
				if not setting_family:
					BuffSystem.absorb_base_operate(min_point, operate, value)
				return
			if operate == "set_to_max":
				var max_val = _get_max_score_value()
				Current.set(min_name, maxi(max_val, 0))
			else:
				var current_val = Current.get(min_name)
				Current.set(min_name, _modifiy_value(current_val, operate, value))
			return
		"max_score":
			## 最高点数
			var max_name = _get_max_score_name()
			var max_point: int = score_names.find(max_name) + 1
			if BuffSystem.is_point_sealed(max_point):
				if not setting_family:
					BuffSystem.absorb_base_operate(max_point, operate, value)
				return
			if operate == "swap":
				## 交换最高和最低点数
				var min_name = _get_min_score_name()
				var max_val = Current.get(max_name)
				var min_val = Current.get(min_name)
				Current.set(max_name, maxi(min_val, 0))
				Current.set(min_name, maxi(max_val, 0))
			else:
				var current_val = Current.get(max_name)
				Current.set(max_name, _modifiy_value(current_val, operate, value))
			return
	## 处理普通target
	## 封印态守卫：目标被封印时——设值族整条跳过；增量族按记账吸收（显示/表保持 0）
	var target_point: int = score_names.find(target) + 1   ## 未命中为 0
	if target in percent_names:
		var target_type: String = target.trim_suffix("_percent")
		if BuffSystem.is_type_sealed(target_type):
			if not setting_family:
				BuffSystem.absorb_type_operate(target_type, operate, value)
			return
	elif target_point > 0 and BuffSystem.is_point_sealed(target_point):
		if not setting_family:
			BuffSystem.absorb_base_operate(target_point, operate, value)
		return
	if operate == "swap":
		## 交换两个属性的值
		var from_name = value
		var target_val = Current.get(target)
		var from_val = Current.get(from_name)
		Current.set(target, maxi(from_val, 0))
		Current.set(from_name, target_val)
	elif operate == "copy_from":
		## 将来源属性的值复制到目标
		var from_name = value
		var from_val = Current.get(from_name)
		Current.set(target, maxi(from_val, 0))
	elif operate == "set_to_max":
		## 将目标设为所有点数中的最大值
		var max_val = _get_max_score_value()
		Current.set(target, maxi(max_val, 0))
	elif operate == "set_to_avg":
		## 将目标设为所有点数的平均值
		var avg = _get_score_average()
		Current.set(target, avg)
	elif operate == "set":
		## 将目标设为指定值
		Current.set(target, maxi(int(value), 0))
	else:
		## add/sub/mul/div 操作
		var current_val = Current.get(target)
		var new_val = _modifiy_value(current_val, operate, value)
		Current.set(target, new_val)
		## 如果是倍率属性，同步更新 dice_multiplier_dict
		if target.ends_with("_percent"):
			_update_multiplier_dict(target, operate, value)

## 同步更新 dice_multiplier_dict 中所有骰子数量的倍率值
func _update_multiplier_dict(percent_name: String, operate: String, value: float):
	var dict_key = percent_name.replace("_percent", "")
	for dice_sum in Current.dice_multiplier_dict.keys():
		var old_val = int(Current.dice_multiplier_dict[dice_sum][dict_key])
		var new_val = _modifiy_value(old_val, operate, value)
		Current.dice_multiplier_dict[dice_sum][dict_key] = new_val

## 获取所有点数基础分的平均值（四舍五入）
func _get_score_average() -> int:
	var total = Current.one_score + Current.two_score + Current.three_score + Current.four_score + Current.five_score + Current.six_score
	return roundi(total / 6.0)

## 获取值最大的点数名称
func _get_max_score_name() -> String:
	var scores = {"one_score": Current.one_score, "two_score": Current.two_score, "three_score": Current.three_score, "four_score": Current.four_score, "five_score": Current.five_score, "six_score": Current.six_score}
	var max_name = "one_score"
	var max_val = Current.one_score
	for name in scores:
		if scores[name] > max_val:
			max_val = scores[name]
			max_name = name
	return max_name

## 获取值最大的点数值
func _get_max_score_value() -> int:
	return max(Current.one_score, Current.two_score, Current.three_score, Current.four_score, Current.five_score, Current.six_score)

## 获取值最小的点数名称
func _get_min_score_name() -> String:
	var scores = {"one_score": Current.one_score, "two_score": Current.two_score, "three_score": Current.three_score, "four_score": Current.four_score, "five_score": Current.five_score, "six_score": Current.six_score}
	var min_name = "one_score"
	var min_val = Current.one_score
	for name in scores:
		if scores[name] < min_val:
			min_val = scores[name]
			min_name = name
	return min_name

func _on_skill_system_hide_all_skill() -> void:
	hero_skill_ui.hide_all_skills()

func _apply_level_up_card(index: int) -> void:
	## 遍历卡牌效果列表，逐一应用
	for effect in level_up_three_card_array[index]["card_effects"]:
		_apply_card_effect(effect)
	get_tree().paused = false
	level_up_ui.hide()
	Current.public_lock_array.erase("level_up_ui")

## 悬浮卡牌：居中弹性放大（带过冲回弹）
func _on_level_up_card_mouse_entered(card: TextureButton) -> void:
	_kill_card_hover_tween(card)
	card.pivot_offset = card.size / 2.0
	## 提升绘制层级盖住邻卡；不能 move_to_front()——会重排 HBoxContainer 子节点顺序导致卡位互换
	card.z_index = 1
	var tween: Tween = card.create_tween()
	tween.tween_property(card, "scale", Vector2(1.1, 1.1), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	card.set_meta("hover_tween", tween)

## 移出卡牌：弹性弹回原尺寸
func _on_level_up_card_mouse_exited(card: TextureButton) -> void:
	_kill_card_hover_tween(card)
	card.z_index = 0
	var tween: Tween = card.create_tween()
	tween.tween_property(card, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	card.set_meta("hover_tween", tween)

## 结束该卡上一段悬浮动画，避免连续进出时叠加冲突
func _kill_card_hover_tween(card: TextureButton) -> void:
	if card.has_meta("hover_tween"):
		var old_tween: Variant = card.get_meta("hover_tween")
		if old_tween is Tween and (old_tween as Tween).is_valid():
			(old_tween as Tween).kill()

func _hide_all_clear_stage_ui():
	clear_stage_label.hide()
	stage_clear_label_1.hide()
	## 复位场景原始键文本：打字机会把 label.text 写成上次译文，复位保证
	## 下一次结算（可能已切语言）仍从中文键重新 tr，不拿旧译文当键
	stage_clear_label_1.text = "通过奖励"
	stage_coin_rlabel_1.hide()
	stage_coin_label_1.hide()
	stage_coin_label_1.text = ""
	stage_clear_label_2.hide()
	stage_clear_label_2.text = "剩余生命奖励"
	stage_coin_rlabel_2.hide()
	stage_coin_label_2.hide()
	stage_coin_label_2.text = ""
	stage_clear_label_3.hide()
	stage_clear_label_3.text = "骰型等级奖励"
	stage_coin_rlabel_4.hide()
	stage_coin_label_4.hide()
	stage_coin_label_4.text = ""
	stage_clear_button.hide()
	clear_stage_ui.hide()

func _set_shop_buff():
	## 显示商品
	buff_shop_icon_1.modulate.a = 1
	buff_shop_icon_2.modulate.a = 1
	buff_shop_icon_3.modulate.a = 1
	var _shop_pool = buff_json_data.filter(func(row): return not row.get("auto_activate", false))
	## 锁定buff从池中排除，避免重复出现（已购槽位除外，已购buff已被从buff_json_data移除）
	if buff_lock_button_1.button_pressed == true and shop_buff_bought[0] == false:
		_shop_pool.erase(shop_buff_1)
	if buff_lock_button_2.button_pressed == true and shop_buff_bought[1] == false:
		_shop_pool.erase(shop_buff_2)
	if buff_lock_button_3.button_pressed == true and shop_buff_bought[2] == false:
		_shop_pool.erase(shop_buff_3)
	## 抽取buff：已购槽位无视锁定直接换新，未锁定正常抽取，锁定保留
	if shop_buff_bought[0] == true:
		shop_buff_bought[0] = false
		buff_shop_button_1.disabled = false
		buff_lock_button_1.disabled = false
		shop_buff_1 = _shop_pool.pick_random()
		_shop_pool.erase(shop_buff_1)
	elif buff_lock_button_1.button_pressed == false:
		shop_buff_1 = _shop_pool.pick_random()
		_shop_pool.erase(shop_buff_1)
	if shop_buff_bought[1] == true:
		shop_buff_bought[1] = false
		buff_shop_button_2.disabled = false
		buff_lock_button_2.disabled = false
		shop_buff_2 = _shop_pool.pick_random()
		_shop_pool.erase(shop_buff_2)
	elif buff_lock_button_2.button_pressed == false:
		shop_buff_2 = _shop_pool.pick_random()
		_shop_pool.erase(shop_buff_2)
	if shop_buff_bought[2] == true:
		shop_buff_bought[2] = false
		buff_shop_button_3.disabled = false
		buff_lock_button_3.disabled = false
		shop_buff_3 = _shop_pool.pick_random()
		_shop_pool.erase(shop_buff_3)
	elif buff_lock_button_3.button_pressed == false:
		shop_buff_3 = _shop_pool.pick_random()
	## 没有锁buff的加回数组
	if buff_lock_button_1.button_pressed == false:
		_shop_pool.append(shop_buff_1)
	if buff_lock_button_2.button_pressed == false:
		_shop_pool.append(shop_buff_2)
	buff_shop_icon_1.texture = load(shop_buff_1["buff_icon"])
	buff_shop_icon_2.texture = load(shop_buff_2["buff_icon"])
	buff_shop_icon_3.texture = load(shop_buff_3["buff_icon"])
	TooltipManager.set_dynamic_tooltip(buff_shop_icon_1, shop_buff_1, TooltipFormatter.format_buff)
	TooltipManager.set_dynamic_tooltip(buff_shop_icon_2, shop_buff_2, TooltipFormatter.format_buff)
	TooltipManager.set_dynamic_tooltip(buff_shop_icon_3, shop_buff_3, TooltipFormatter.format_buff)
	buff_shop_rlabel_1.text = "[img=13 ]res://images/ui_icon/coin.png[/img] " + \
		str(maxi(0, int(shop_buff_1["buff_price"]) - Current.buff_price_discount))
	buff_shop_rlabel_2.text = "[img=13 ]res://images/ui_icon/coin.png[/img] " + \
		str(maxi(0, int(shop_buff_2["buff_price"]) - Current.buff_price_discount))
	buff_shop_rlabel_3.text = "[img=13 ]res://images/ui_icon/coin.png[/img] " + \
		str(maxi(0, int(shop_buff_3["buff_price"]) - Current.buff_price_discount))
	## 刷新按钮状态
	Current.total_coins = Current.total_coins

## 设置商店金币技能（每关随机1个技能展示在商店）
func _set_shop_coin_skill():
	## 从技能栏未持有的金币技能中随机抽取1个（未持有的技能可重复上架，已持有的技能不再上架）
	var owned_skill_ids: Array = []
	for row in Current.coin_skill_array_dict:
		owned_skill_ids.append(row["coin_skill_id"])
	var available_skills: Array = []
	for row in coin_skill_json_data:
		if row["coin_skill_id"] not in owned_skill_ids:
			available_skills.append(row)
	shop_coin_skill_row = available_skills.pick_random()
	## 设置商店技能图标
	shop_coin_skill_icon.texture = load(shop_coin_skill_row["coin_skill_icon"])
	TooltipManager.set_dynamic_tooltip(shop_coin_skill_icon, shop_coin_skill_row, TooltipFormatter.format_coin_skill)
	## 设置商店技能价格标签
	shop_coin_skill_rlabel.text = "[img=13 ]res://images/ui_icon/coin.png[/img] " + str(int(shop_coin_skill_row["coin_skill_shop_cost"]))
	## 重置购买标记
	shop_coin_skill_bought = false
	## 根据金币是否足够设置按钮状态
	if Current.total_coins < int(shop_coin_skill_row["coin_skill_shop_cost"]):
		shop_coin_skill_button.disabled = true
		shop_coin_skill_button.modulate = Color(0.5, 0.5, 0.5, 1)
	else:
		shop_coin_skill_button.disabled = false
		shop_coin_skill_button.modulate = Color(1, 1, 1, 1)
	shop_coin_skill_icon.modulate.a = 1

## 商店金币技能购买按钮按下
func _on_shop_coin_skill_button_pressed() -> void:
	## 判断金币是否足够
	if Current.total_coins < int(shop_coin_skill_row["coin_skill_shop_cost"]):
		## 防御性兜底：常规路径下按钮已由 total_coins setter 联动禁用，
		## 此分支兜数据时序差；静默 return（用户决定不做金币不足提示）
		return
	## 扣除金币
	Current.total_coins -= int(shop_coin_skill_row["coin_skill_shop_cost"])
	## 标记已购买
	shop_coin_skill_bought = true
	## 遥测:商店购买金币技能(直接添加与替换两条路径统一在此记录)
	EventBus.event_emit("shop_tx", [
		"coin_skill_buy",
		shop_coin_skill_row["coin_skill_id"],
		int(shop_coin_skill_row["coin_skill_shop_cost"])
	])
	## 禁用商店技能购买按钮，防止重复购买
	shop_coin_skill_button.disabled = true
	shop_coin_skill_icon.modulate.a = 0.3
	## 判断技能栏是否已满（3个技能）
	if Current.coin_skill_array_dict.size() >= 3:
		## 技能栏已满，保存待处理技能，显示替换选择UI
		pending_shop_skill = shop_coin_skill_row
		_show_replace_skill_ui()
	else:
		## 技能栏未满，直接添加技能
		_set_coin_skill(shop_coin_skill_row)

## 显示技能替换选择UI
func _show_replace_skill_ui():
	## 设置3个已有技能的图标和tooltip
	replace_skill_1_icon.texture = load(Current.coin_skill_array_dict[0]["coin_skill_icon"])
	TooltipManager.set_dynamic_tooltip(replace_skill_1, Current.coin_skill_array_dict[0], TooltipFormatter.format_coin_skill)
	replace_skill_2_icon.texture = load(Current.coin_skill_array_dict[1]["coin_skill_icon"])
	TooltipManager.set_dynamic_tooltip(replace_skill_2, Current.coin_skill_array_dict[1], TooltipFormatter.format_coin_skill)
	replace_skill_3_icon.texture = load(Current.coin_skill_array_dict[2]["coin_skill_icon"])
	TooltipManager.set_dynamic_tooltip(replace_skill_3, Current.coin_skill_array_dict[2], TooltipFormatter.format_coin_skill)
	## 显示替换UI
	replace_skill_ui.show()

## 替换技能1按钮按下
func _on_replace_skill_1_pressed() -> void:
	## 替换第1个技能槽位
	_replace_coin_skill(0, pending_shop_skill)
	## 关闭替换UI
	replace_skill_ui.hide()
	## 禁用已购买的商店技能按钮
	shop_coin_skill_button.disabled = true
	shop_coin_skill_icon.modulate.a = 0.3

## 替换技能2按钮按下
func _on_replace_skill_2_pressed() -> void:
	## 替换第2个技能槽位
	_replace_coin_skill(1, pending_shop_skill)
	## 关闭替换UI
	replace_skill_ui.hide()
	## 禁用已购买的商店技能按钮
	shop_coin_skill_button.disabled = true
	shop_coin_skill_icon.modulate.a = 0.3

## 替换技能3按钮按下
func _on_replace_skill_3_pressed() -> void:
	## 替换第3个技能槽位
	_replace_coin_skill(2, pending_shop_skill)
	## 关闭替换UI
	replace_skill_ui.hide()
	## 禁用已购买的商店技能按钮
	shop_coin_skill_button.disabled = true
	shop_coin_skill_icon.modulate.a = 0.3

## 取消替换按钮按下
func _on_cancel_replace_button_pressed() -> void:
	## 关闭替换UI，不替换，不退费
	replace_skill_ui.hide()

## 替换指定索引的金币技能
func _replace_coin_skill(index: int, new_skill_row: Dictionary):
	## 更新技能栏数据
	Current.coin_skill_array_dict[index] = new_skill_row
	## 重置该技能的本关使用状态为未使用
	Current.coin_skill_used[index] = false
	## 更新技能栏UI
	match index:
		0:
			coin_skill_1_icon.texture = load(new_skill_row["coin_skill_icon"])
			#coin_skill_1_label.text = tr(new_skill_row["coin_skill_name"])
			TooltipManager.set_dynamic_tooltip(coin_skill_1, new_skill_row, TooltipFormatter.format_coin_skill)
			coin_skill_1.disabled = false
			coin_skill_1_icon.self_modulate = Color(1, 1, 1, 1)
		1:
			coin_skill_2_icon.texture = load(new_skill_row["coin_skill_icon"])
			_refresh_coin_skill_slot_labels()
			TooltipManager.set_dynamic_tooltip(coin_skill_2, new_skill_row, TooltipFormatter.format_coin_skill)
			coin_skill_2.disabled = false
			coin_skill_2_icon.self_modulate = Color(1, 1, 1, 1)
		2:
			coin_skill_3_icon.texture = load(new_skill_row["coin_skill_icon"])
			_refresh_coin_skill_slot_labels()
			TooltipManager.set_dynamic_tooltip(coin_skill_3, new_skill_row, TooltipFormatter.format_coin_skill)
			coin_skill_3.disabled = false
			coin_skill_3_icon.self_modulate = Color(1, 1, 1, 1)
	## 清空待处理技能
	pending_shop_skill = {}

func _on_stage_clear_button_pressed() -> void:
	stage_clear_button.hide()
	stage_clear_button.disabled = true
	## 加锁：防止 _turn_process 在关卡切换完成前执行
	Current.public_lock_array.append("stage_transition")
	## 增加金币
	Current.total_coins += Current.count_add_coins
	## 黄金之手：委托调用 buff 实例的 process_stage_clear()
	if BuffSystem.is_buff_registered("golden_touch"):
		var inst = BuffSystem.get_buff_instance("golden_touch")
		if inst:
			await inst.process_stage_clear()
	## 更新回合、关卡、当前分数、目标分数
	Current.count_round = 0
	Current.total_score = 0
	Current.drop_slot_dice = null
	if Current.count_stage < 12:
		Current.count_stage += 1
		## 重置所有金币技能本关使用状态为未使用
		Current.coin_skill_used = []
		for i in range(Current.coin_skill_array_dict.size()):
			Current.coin_skill_used.append(false)
		## 重置后刷新技能按钮状态
		Current.refresh_coin_skill_buttons()
	else:
		## 游戏胜利：流程收口——显示结算画面（end_settlement_ui 订阅 run_end 弹出），
		## 不再进入商店/下一关流程
		print("胜利")
		## 遥测:run 结束(胜利)
		## 交棒终局结算：先释放金币画面锁，run_end 弹出终局结算即换 end_settlement 锁接管
		## （此刻 stage_transition 仍持有，pause_ui 的 ESC 守卫全程不断档）
		Current.public_lock_array.erase("stage_clear")
		EventBus.event_emit("run_end", ["win"])
		## 释放关卡切换锁（胜利流程终止，无后续切换）
		Current.public_lock_array.erase("stage_transition")
		return
	## 隐藏结算显示内容
	_hide_all_clear_stage_ui()
	## 释放金币画面锁：后续商店流程由 stage_transition→shop_ui 锁接力守卫
	Current.public_lock_array.erase("stage_clear")
	## 设置商店buff和价格UI
	_set_shop_buff()
	## 设置商店金币技能
	_set_shop_coin_skill()
	## 刷新按钮价格标签显式刷新（免费刷新次数跨关恢复后，本刻即按 0 费显示；
	## 原先只在金币变动/购买时经批刷路径重写，首进商店会先显示旧费用）
	_refresh_buff_refresh_label()
	## 商店
	get_tree().paused = true
	Current.public_lock_array.append("shop_ui")
	## 陈旧 tooltip 回收（同 tooltip-over-settlement 修复）：商店弹出后 mouse_exited
	## 不再派发，残留 tooltip 会叠在商店面板上方
	TooltipManager.hide_tooltip()
	## 商店 BGM（add-scene-bgm）：商店打开即切商店曲
	## （AudioManager 为 PROCESS_MODE_ALWAYS，暂停中切曲照常生效，结算音先例同证）；
	## 商店关闭后的下一关由 stage_start 锚点切回战局曲
	AudioManager.play_bgm(SHOP_BGM_PATH)
	shop_ui.show()
	## 商店UI效果
	await EffectManager.top_to_bottom_effect(shop_texture_ui, 0.5)
	shop_next_level_button.show()

	## 等待商店关闭
	while "shop_ui" in Current.public_lock_array:
		await Tools.time_sleep(0.1)
	## 从配置中查找当前关卡数据（共享查找结果，避免重复遍历）
	var current_stage_info: Dictionary = {}
	for row in stage_info_json_data:
		if row["stage_num"] == Current.count_stage:
			current_stage_info = row
			break
	Current.target_score = current_stage_info.get("target_score", 300)
	difficulty_icon.texture = load(current_stage_info.get("stage_type_icon", "res://images/enemy_icon/normal.png"))
	TooltipManager.set_dynamic_tooltip(difficulty_icon, current_stage_info, _format_difficulty_tooltip)
	## 清空一关金币奖励数、本关精英击杀币与骰型等级奖励累计
	Current.count_add_coins = 0
	Current.stage_kill_coin = 0
	Current.dice_type_add_coin = 0
	get_tree().paused = false
	## 等待升级选卡
	while "level_up_ui" in Current.public_lock_array:
		await Tools.time_sleep(0.1)
	## 清空上一关残留的史莱姆和预生成告警
	await _clear_all_slimes()
	## 重置史莱姆生成数量为基础值（防止上一关8-10回合的翻倍值残留）
	Current.slime_create_num = 3
	Current.slime_tide_pending = 0
	Current.swarm_call_pending = 0
	## 遥测:新关起点(目标分已设置,预生成史莱姆之前)
	## 战局选曲（add-scene-bgm）：商店关闭后进下一关，按新关卡类型重新选曲
	_apply_stage_bgm()
	EventBus.event_emit("stage_start")
	## 为新关卡第一回合预生成史莱姆（设置warning告警）
	_pre_create_slime()
	## 关卡切换效果
	await EffectManager.stage_change_effect()
	## 根据关卡配置的stage_type判断生成精英或BOSS（缺失时默认为"普通"）
	var stage_type: String = current_stage_info.get("stage_type", "普通")
	if stage_type == "精英":
		await _spawn_elite_slime(current_stage_info)
	elif stage_type == "BOSS":
		await _spawn_boss_slime(current_stage_info)
	## 解锁：关卡切换完成，允许 _turn_process 执行
	Current.public_lock_array.erase("stage_transition")

## 血瓶按钮按下：使用1个血瓶恢复1HP（霸主+2HP）
func _on_potion_button_pressed() -> void:
	if Current.potion_count <= 0 or Current.player_hp >= Current.max_hp:
		return
	## 吃血瓶音：过守卫后实际消耗时一声（无效按压无声；与按钮 hover/press 音叠放）
	AudioManager.play_sfx("potion_use", 0.0, 0.0, POTION_USE_VOLUME_DB)
	var heal_amount := 1
	## 逆境翻盘：HP=1时血瓶恢复量+1
	if BuffSystem.is_buff_registered("comeback_king") and Current.player_hp == 1:
		heal_amount = 2
	Current.potion_count -= 1
	Current.player_hp += heal_amount
	## 遥测:血瓶使用
	EventBus.event_emit("potion_used")
	## 回血视觉反馈
	if has_node("round_process_bar/hp_bar"):
		var hp_bar = get_node("round_process_bar/hp_bar")
		if hp_bar.has_method("play_heal_effect"):
			hp_bar.play_heal_effect()
	## 使用血瓶后立即检查储备触发（血瓶满时accumulated保留在阈值以上，用掉后应立即获得新血瓶）
	_apply_score_heal()

func _on_coin_skill_1_pressed() -> void:
	## 行走中拦截：与自带技能入口闸同口径，英雄沿路径行走时忽略本次触发
	if Current.id_path:
		EventBus.event_emit("reset_all_button")
		return
	if coin_skill_1.button_pressed == false:
		coin_skill_1.button_pressed = true
	else:
		EventBus.event_emit("reset_all_hero_skills")
		CursorManager.change_cursor(Current.coin_skill_array_dict[0]["coin_skill_id"])
		EventBus.event_emit(Current.coin_skill_array_dict[0]["coin_skill_id"])

func _on_coin_skill_2_pressed() -> void:
	## 行走中拦截：与自带技能入口闸同口径，英雄沿路径行走时忽略本次触发
	if Current.id_path:
		EventBus.event_emit("reset_all_button")
		return
	if coin_skill_2.button_pressed == false:
		coin_skill_2.button_pressed = true
	else:
		EventBus.event_emit("reset_all_hero_skills")
		CursorManager.change_cursor(Current.coin_skill_array_dict[1]["coin_skill_id"])
		EventBus.event_emit(Current.coin_skill_array_dict[1]["coin_skill_id"])

func _on_coin_skill_3_pressed() -> void:
	## 行走中拦截：与自带技能入口闸同口径，英雄沿路径行走时忽略本次触发
	if Current.id_path:
		EventBus.event_emit("reset_all_button")
		return
	if coin_skill_3.button_pressed == false:
		coin_skill_3.button_pressed = true
	else:
		EventBus.event_emit("reset_all_hero_skills")
		CursorManager.change_cursor(Current.coin_skill_array_dict[2]["coin_skill_id"])
		EventBus.event_emit(Current.coin_skill_array_dict[2]["coin_skill_id"])

func _on_cancel_direction_button_pressed() -> void:
	EventBus.event_emit("reset_cursor")
	direction_ui.hide()
	get_tree().paused = false

func _on_up_button_pressed() -> void:
	direction_ui.hide()
	get_tree().paused = false
	CursorManager.change_cursor("mouse_up")

func _on_left_button_pressed() -> void:
	direction_ui.hide()
	get_tree().paused = false
	CursorManager.change_cursor("mouse_left")

func _on_right_button_pressed() -> void:
	direction_ui.hide()
	get_tree().paused = false
	CursorManager.change_cursor("mouse_right")

func _on_down_button_pressed() -> void:
	direction_ui.hide()
	get_tree().paused = false
	CursorManager.change_cursor("mouse_down")

func _on_cancel_dice_adjust_button_pressed() -> void:
	EventBus.event_emit("reset_cursor")
	coin_skill_system._dice_adjust_target = null
	dice_adjust_ui.hide()
	get_tree().paused = false

func _on_dice_add_button_pressed() -> void:
	## ▲+1：点数+1（6→1循环），技能消耗，面板关闭
	dice_adjust_ui.hide()
	get_tree().paused = false
	var _target_slime = coin_skill_system._dice_adjust_target
	if _target_slime and is_instance_valid(_target_slime):
		var _old_dice_point = _target_slime.dice_point
		var _new_dice_point = 1 if _old_dice_point == 6 else _old_dice_point + 1
		_target_slime.dice.set_frame_and_progress(_target_slime.dice_to_frame_dice[_new_dice_point], 0)
		EventBus.event_emit("dice_adjust_apply", ["dice_adjust", _target_slime])

func _on_dice_sub_button_pressed() -> void:
	## ▼-1：点数-1（1→6循环），技能消耗，面板关闭
	dice_adjust_ui.hide()
	get_tree().paused = false
	var _target_slime = coin_skill_system._dice_adjust_target
	if _target_slime and is_instance_valid(_target_slime):
		var _old_dice_point = _target_slime.dice_point
		var _new_dice_point = 6 if _old_dice_point == 1 else _old_dice_point - 1
		_target_slime.dice.set_frame_and_progress(_target_slime.dice_to_frame_dice[_new_dice_point], 0)
		EventBus.event_emit("dice_adjust_apply", ["dice_adjust", _target_slime])

func _on_hide_level_up_ui_button_pressed() -> void:
	## 翻转状态，图标跟随状态设置（Resource 的 == 是引用比较，不能用来判断图标种类）
	_level_up_ui_hidden = not _level_up_ui_hidden
	for object in level_up_ui.get_children():
		if object.name != "hide_level_up_ui_button":
			if _level_up_ui_hidden:
				object.hide()
			else:
				object.show()
	hide_level_up_ui_button.texture_normal = LEVEL_UP_UI_HIDE_ICON if _level_up_ui_hidden else LEVEL_UP_UI_SHOW_ICON

## 设置技能到技能栏
func _set_coin_skill(coin_skill_row):
	match Current.coin_skill_array_dict.size():
		0:
			Current.coin_skill_array_dict.append(coin_skill_row)
			Current.coin_skill_used.append(false)
			coin_skill_1_icon.texture = load(coin_skill_row["coin_skill_icon"])
			#coin_skill_1_label.text = tr(coin_skill_row["coin_skill_name"])
			TooltipManager.set_dynamic_tooltip(coin_skill_1, coin_skill_row, TooltipFormatter.format_coin_skill)
		1:
			Current.coin_skill_array_dict.append(coin_skill_row)
			Current.coin_skill_used.append(false)
			coin_skill_2_icon.texture = load(coin_skill_row["coin_skill_icon"])
			_refresh_coin_skill_slot_labels()
			TooltipManager.set_dynamic_tooltip(coin_skill_2, coin_skill_row, TooltipFormatter.format_coin_skill)
		2:
			Current.coin_skill_array_dict.append(coin_skill_row)
			Current.coin_skill_used.append(false)
			coin_skill_3_icon.texture = load(coin_skill_row["coin_skill_icon"])
			_refresh_coin_skill_slot_labels()
			TooltipManager.set_dynamic_tooltip(coin_skill_3, coin_skill_row, TooltipFormatter.format_coin_skill)
	## 添加技能后刷新按钮状态
	Current.refresh_coin_skill_buttons()

func _on_buff_refresh_button_pressed() -> void:
	if Current.zero_coin_refresh_times > 0:
		Current.zero_coin_refresh_times -= 1
		buff_refresh_cost = buff_refresh_cost
		_set_shop_buff()
		Current.total_coins = Current.total_coins
	else:
		## 金币守卫（无提示，用户决定）：兜 total_coins setter 联动与商店数据更新之间的
		## 时序差（如换关后新商品价格高于当前金币但按钮尚未被联动禁用的可点击窗口）。
		## 不足时不扣费、不换品、不抬升费用，直接静默 return；
		## 免费分支（zero_coin_refresh_times > 0）不经过该判断
		if Current.total_coins < buff_refresh_cost:
			return
		## 扣除刷新费用
		Current.total_coins -= buff_refresh_cost
		## 遥测:付费刷新 buff 商店
		EventBus.event_emit("shop_tx", ["refresh", "buff_refresh", buff_refresh_cost])
		## 刷新费用增长
		buff_refresh_cost += 1
		## 复制触发修改按钮状态
		Current.total_coins = Current.total_coins
		_set_shop_buff()

## 战场补给：购买buff后获得1血瓶（不超过上限）
func _apply_war_supply_heal() -> void:
	if not BuffSystem.is_buff_registered("war_supply"):
		return
	if Current.potion_count < Current.potion_max:
		Current.potion_count += 1
		## 获得血瓶音：同键短去重窗，与得分发放同波叠放只响一声
		AudioManager.play_sfx("potion_gain", 0.0, POTION_GAIN_DEDUP_WINDOW, POTION_GAIN_VOLUME_DB)
		## 获得特效：与得分发放同款三重信号（战场补给恒 1 瓶，N=1）
		EffectManager.potion_gain_effect(1)

func _on_buff_shop_button_1_pressed() -> void:
	var _actual_price = maxi(0, shop_buff_1["buff_price"] - Current.buff_price_discount)
	if Current.total_coins < _actual_price:
		## 防御性兜底：常规路径下按钮已由 total_coins setter 联动禁用，
		## 此分支兜数据时序差；静默 return（用户决定不做金币不足提示）
		return
	shop_buff_bought[0] = true
	Current.total_coins -= _actual_price
	Current.buff_price_discount = 0
	## 遥测:商店购买 buff
	EventBus.event_emit("shop_tx", ["buff_buy", shop_buff_1["buff_id"], _actual_price])
	_set_buff(shop_buff_1)
	_apply_war_supply_heal()
	buff_shop_icon_1.modulate.a = 0
	buff_lock_button_1.button_pressed = false
	buff_shop_button_1.disabled = true
	buff_lock_button_1.disabled = true
	buff_json_data.erase(shop_buff_1)

func _on_buff_shop_button_2_pressed() -> void:
	var _actual_price = maxi(0, shop_buff_2["buff_price"] - Current.buff_price_discount)
	if Current.total_coins < _actual_price:
		## 防御性兜底：常规路径下按钮已由 total_coins setter 联动禁用，
		## 此分支兜数据时序差；静默 return（用户决定不做金币不足提示）
		return
	shop_buff_bought[1] = true
	Current.total_coins -= _actual_price
	Current.buff_price_discount = 0
	## 遥测:商店购买 buff
	EventBus.event_emit("shop_tx", ["buff_buy", shop_buff_2["buff_id"], _actual_price])
	_set_buff(shop_buff_2)
	_apply_war_supply_heal()
	buff_shop_icon_2.modulate.a = 0
	buff_lock_button_2.button_pressed = false
	buff_shop_button_2.disabled = true
	buff_lock_button_2.disabled = true
	buff_json_data.erase(shop_buff_2)

func _on_buff_shop_button_3_pressed() -> void:
	var _actual_price = maxi(0, shop_buff_3["buff_price"] - Current.buff_price_discount)
	if Current.total_coins < _actual_price:
		## 防御性兜底：常规路径下按钮已由 total_coins setter 联动禁用，
		## 此分支兜数据时序差；静默 return（用户决定不做金币不足提示）
		return
	shop_buff_bought[2] = true
	Current.total_coins -= _actual_price
	Current.buff_price_discount = 0
	## 遥测:商店购买 buff
	EventBus.event_emit("shop_tx", ["buff_buy", shop_buff_3["buff_id"], _actual_price])
	_set_buff(shop_buff_3)
	_apply_war_supply_heal()
	buff_shop_icon_3.modulate.a = 0
	buff_lock_button_3.button_pressed = false
	buff_shop_button_3.disabled = true
	buff_lock_button_3.disabled = true
	buff_json_data.erase(shop_buff_3)

func _on_shop_next_level_button_pressed() -> void:
	## 先恢复免费刷新次数（必须在重置cost之前，否则setter触发时times仍为0导致UI显示错误）
	Current.zero_coin_refresh_times = Current.zero_coin_refresh_max_times
	## 重置刷新buff的金币费用
	buff_refresh_cost = 1
	get_tree().paused = false
	shop_ui.hide()
	shop_next_level_button.hide()
	Current.public_lock_array.erase("shop_ui")


func _on_pause_button_pressed() -> void:
	## 陈旧 tooltip 回收（同 tooltip-over-settlement 修复）：暂停面板弹出后
	## mouse_exited 不再派发，残留 tooltip 会叠在暂停菜单上方
	TooltipManager.hide_tooltip()
	get_tree().paused = true
	pause_ui.show()


func _on_help_button_pressed() -> void:
	help_ui.show()


func _on_help_button_close_pressed() -> void:
	help_ui.hide()
