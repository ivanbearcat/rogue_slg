extends Node2D
@onready var game_manager: Node2D = $".."

@onready var dice_type_dict := {
	"shunzi": "shunzi_percent",
	"tongse": "tongse_percent",
	"duizi": "duizi_percent",
	"tongshun": "tongshun_percent",
	"tongdui": "tongdui_percent"
}

signal hide_all_skill

## 攻击后得分演出编排器（post-attack-score-balloon，design D3/D4）：
## 一次攻击一场演出，出生气球种子 → perform(申报列表) token 错峰连发 →
## 气球飞入计分板返回入账时刻
const SCORE_BALLOON_ORCHESTRATOR := preload("res://scripts/ui/score_balloon_orchestrator.gd")

## 骰型等级颜色字典（值取自 main.tscn 骰型行静态范例 theme_override 精确值）
## lv1-4: {"font": 字体色hex, "outline": 描边色hex}；lv5: rainbow bbcode 参数串
const LEVEL_COLORS := {
	1: {"font": "#FFFFFF", "outline": "#7F7F7F"},
	2: {"font": "#16FF00", "outline": "#0B8000"},
	3: {"font": "#009DFF", "outline": "#145681"},
	4: {"font": "#FF00BB", "outline": "#7F0E61"},
	5: {"rainbow": "freq=0.4 sat=1.0 val=1.0 speed=2.0"},
}

## 骰型等级→单次金币奖励：lv1(2骰)=0、lv2(3骰)=1、lv3(4骰)=2、lv4(5骰)=4、lv5(6骰+)=8
const LEVEL_COINS := {
	1: 0,
	2: 1,
	3: 2,
	4: 4,
	5: 8,
}

func _ready() -> void:
		## 订阅显示攻击范围
	EventBus.subscribe("show_skill_attack", show_skill_attack)
	EventBus.subscribe("hide_skill_range", hide_skill_range)
	EventBus.subscribe("hide_skill_attack", hide_skill_attack)
	EventBus.subscribe("skill_move", skill_move)

func show_skill_range(hero_name, skill_num):
	call("_show_" + hero_name + "_skill_" + skill_num + "_range")

## 隐藏所有格子
func hide_skill_range():
	for target_grid_index in game_manager.all_grid_dict:
		game_manager.all_grid_dict[target_grid_index].target.visible = false
	hide_skill_attack()

## 隐藏所有红色格子
func show_skill_attack(hero_name, skill_num):
	hide_skill_attack()
	call("_show_" + hero_name + "_skill_" + skill_num + "_attack")

func hide_skill_attack():
	for attack_grid_index in game_manager.all_grid_dict:
		game_manager.all_grid_dict[attack_grid_index].attack.visible = false
	_reset_dice_panel()

## 鼠标点击红框之后攻击
func skill_attack():
	## 攻击点击瞬间停得分爆档驻留抖动（spec「点击攻击即停」；
	## 幂等：驻留未在跑时不做任何事。点击→emit→本入口同一调用栈，同帧生效）
	EffectManager.window_shake_sustained_stop()
	## 正在攻击结算
	Current.action_lock = true
	## 命中帧标志复位（slime-death-hit-frame）：每次点击 = 新时序窗口，
	## 防连续两次攻击时第二次门闸被上一次残留标志误放行（design D2）
	Current.attack_hit_frame_reached = false
	## 攻击前buff
	EventBus.event_emit("do_pre_attack_buff")
	## 史莱姆场景名到颜色的映射（精英门槛检查和消耗匹配共用）
	var slime_color_dict := {
		"slime_small": "green",
		"slime_small_red": "red",
		"slime_small_yellow": "yellow",
		"slime_small_blue": "blue"
	}
	## 收集攻击骰子信息（含掉落格子骰子）
	var attack_slime_array = _fetch_attack_slime_array()
	var attack_slime_array_info = _fetch_attack_slime_array_info(attack_slime_array)
	## 检查精英/BOSS史莱姆的骰型门槛
	var elite_boss_slimes_in_range = []
	var gate_passed_slimes = []
	var gate_failed_slimes = []
	for slime in attack_slime_array:
		if slime.is_elite or slime.is_boss:
			elite_boss_slimes_in_range.append(slime)
			var target_color = slime_color_dict[Tools.fetch_slime_scene(slime)]
			var target_dice = [target_color, slime.dice_point]
			if ScoringAlgorithm.check_gate(attack_slime_array_info, target_dice, slime.gate_type, slime.gate_count):
				gate_passed_slimes.append(slime)
			else:
				gate_failed_slimes.append(slime)
	## BOSS 弱点达成检测（task 6.1）：门槛达成不判死，改触发一次性弱点
	## （得分 ×2 在结算末端乘区生效；驱散与失效标记在入账段执行）
	var boss_weakness_slime: Node2D = null
	for slime in gate_passed_slimes:
		if slime.is_boss:
			boss_weakness_slime = slime
			break
	## 精英击杀金币（design D3）：按该关配置即时入账（点击瞬间），每击杀 1 只一份
	var elite_kill_coin: int = game_manager.get_elite_kill_coin(game_manager.get_current_stage_config())
	## 计算骰型得分（所有骰子都参与计分，包括门槛未通过的精英/BOSS骰子）
	var dice_type_result = ScoringAlgorithm.count_total_score(attack_slime_array_info)
	Current.dice_type_point = dice_type_result[0]
	## 本次攻击得分局部快照（攻击得分与总分入账不一致修复）：
	## Current.dice_type_point 是全局共享变量，悬停预览（_show_*_attack）也会写它。
	## 结算链含死亡门闸（≈0.6s）+ 入账前 sleep(0.5s)，攻击动画播完后
	## （hover_tracker 仅挡"动画未播完"）预览即复活——窗口内鼠标移入射程另一格
	## 会把全局重算成预览值（悬停无成型组合的格子时为 0），balloon 种子取值在
	## 前、总分入账读全局在后，导致"气球显示有分、总分没加"。结算全程一律读
	## 本局部值；全局仅在 L110 写入一次，供存档快照与瞄准预览/UI 使用。
	var attack_score: int = dice_type_result[0]
	## 骰型等级金币奖励：本次结算打出的每个骰型按等级累计
	## （skill_attack 是所有攻击的真实结算路径；悬浮预览的 count_* 调用不累计，避免重复）
	_add_dice_type_add_coin(dice_type_result)
	## 设置骰型数量（骰型大师用）
	var type_array: Array = dice_type_result[1]
	var dice_type_count := 0
	for t in type_array:
		if t != "none":
			dice_type_count += 1
	Current.dice_type_count = dice_type_count
	## 设置本次攻击触发的骰型名称（击杀倍率用）
	Current.active_dice_types = []
	for t in type_array:
		if t != "none" and t not in Current.active_dice_types:
			Current.active_dice_types.append(t)
	## 设置参与计分的骰子信息（击杀特化/颜色对应骰型用）
	Current.scored_dice_info = dice_type_result[3]
	## 史莱姆死亡
	Current.slime_die_sum = 0
	Current.killed_slime_colors = []
	Current.pattern_kill_sum = 0
	## 能量史莱姆击杀标记按次攻击重置（能量猎赏按"这次得分"结算，口径同上三个击杀计数）
	Current.killed_power_slime = false
	## 击杀抖动档位跟踪：本次结算击杀含精英 → 重档，纯普通史莱姆 → 中档
	## （BOSS 不可击杀，不进入击杀口径——节奏重构 stage-cadence-weakness-boss）
	var kill_shake_heavy := false
	## 死亡名单（slime-death-hit-frame design D3）：数据计算留在点击瞬间，
	## 仅收集待死亡史莱姆，die 动画改在命中帧门闸后统一起播
	var death_slimes: Array = []
	## 能量史莱姆名单（单次取用：getter 每次访问重建数组，避免死亡循环内逐只重建）
	var power_slimes: Array = Current.power_slime_array
	var scored_dice_copy = Current.scored_dice_info.duplicate()
	for slime in Current.all_enemy_array:
		if slime.enemy_grid_index in Current.skill_attack_range:
			## 门槛未通过的精英/BOSS史莱姆不死亡
			if slime in gate_failed_slimes:
				continue
			## BOSS 不可击杀（节奏重构）：门槛达成也不入死亡名单，BOSS 存活，
			## 其骰子照常参与本次计分（弱点结算见下方入账段）
			if slime.is_boss:
				continue
			Current.slime_die_sum += 1
			if slime.is_elite or slime.is_boss:
				kill_shake_heavy = true
			## 消耗匹配：检查被击杀史莱姆的骰子是否参与了骰型计分
			var slime_color = slime_color_dict[Tools.fetch_slime_scene(slime)]
			Current.killed_slime_colors.append(slime_color)
			var slime_point = slime.dice_point
			var _matched := false
			for i in range(scored_dice_copy.size()):
				if scored_dice_copy[i][0] == slime_color and scored_dice_copy[i][1] == slime_point:
					scored_dice_copy.remove_at(i)
					_matched = true
					break
			if _matched:
				Current.pattern_kill_sum += 1
			## 判死即标记（数据瞬间，slime-death-hit-frame）：die 动画门闸后才起播、
			## 播完晚于 post_attack/pre_enemy_turn 管线，期间节点仍在场——
			## 此刻起场口径（all_enemy_array）不再计入，防 dying 实体被
			## 场数量类 buff/扣血/重掷/再攻击目标重复计入
			slime.set("is_dying", true)
			## 能量史莱姆击杀标记（能量猎赏用）：死亡判定在点击瞬间已确定，数据即时置位。
			## die 动画在命中帧门闸后才起播（slime-death-hit-frame），其 animation_finished
			## 晚于 post_attack 管线（门闸0.6s+得分等待0.5s≈1.1s，die 播完≈1.6s）——
			## 由动画结束事件置位会让能量猎赏永远读到 false 而漏判不加分
			if slime in power_slimes:
				Current.killed_power_slime = true
			## 精英击杀金币（design D3）：门槛击杀即时直加本局金币余额（不经
			## count_add_coins 结算累计器），并累计进本关击杀金币（过关结算展示
			## 与 stage_clear 遥测金额同口径）；"+N"文本合并进"精英击杀！"飘字
			## （slime_small die 动画收口按 elite_kill_coin 元数据拼装，避免双 float）
			if slime.is_elite and elite_kill_coin > 0:
				Current.total_coins += elite_kill_coin
				Current.stage_kill_coin += elite_kill_coin
				slime.set_meta("elite_kill_coin", elite_kill_coin)
			death_slimes.append(slime)
	## 门槛通过的精英史莱姆击杀后清除ELITE debuff
	## （BOSS 弱点达成不判死——固定诅咒按实例驱散，不走全局清除，design D4）
	var elite_gate_killed := false
	for slime in gate_passed_slimes:
		if slime.is_elite:
			elite_gate_killed = true
			break
	if elite_gate_killed:
		EventBus.event_emit("clear_elite_buff")
	## 死亡动画起播（slime-death-hit-frame）：有史莱姆死亡时，先过命中帧门闸再起播
	if Current.slime_die_sum > 0:
		## 命中帧 + 0.6s 节拍门闸（slime-death-hit-frame design D4/D5）：死亡起播与
		## 击杀抖动锚定攻击结算点击后 0.6s，且不早于攻击命中帧（命中帧晚于节拍时
		## 以命中帧为准）。放行条件（任一满足）：命中标志已置且已到 0.6s 节拍 /
		## 攻击动画播完（漏配命中帧兜底）/ 超时 2.0s 兜底，流程不死锁。
		## 轮询标志沿用既有等待惯例；墙钟 deadline 计时沿用 scene_transition 模式，
		## 逐帧计数不漂移真实节拍
		var gate_start_ms := Time.get_ticks_msec()
		while (not Current.attack_hit_frame_reached or Time.get_ticks_msec() - gate_start_ms < 600) \
				and Current.attack_animation_finished == 0 \
				and Time.get_ticks_msec() - gate_start_ms < 2000:
			await Tools.time_sleep(0.01)
		## 门闸后统一起播死亡动画：多杀同刻齐播，与单杀一致（spec「0.6s 节拍统一起播」）
		## 击杀抖动与 die 起播同刻（design D5：死亡+抖动同刻于点击后 0.6s，
		## 命中帧时刻只出 attack 音效；slime_die 音效仍由 die 帧表独立触发
		## （帧号=用户实机标定帧1，起播后0.2s≈点击后0.8s））；
		## 普通史莱姆中档、精英重档（档位表约定；BOSS 不可击杀不入此口径）；单次结算单次调用 =
		## 同刻多杀只抖单次量级（spec「同刻多杀只抖一层」）
		for slime in death_slimes:
			slime.animated_sprite_2d.play("die")
		EffectManager.window_shake("heavy" if kill_shake_heavy else "medium")
	## 攻击得分主飘字 → 气球种子出生（post-attack-score-balloon：气球悬停英雄头顶，
	## 种子为骰型得分、不带骰型名称标签；得分呈现由气球与 token 流承载）
	## 【计分板总分展示静默窗口开启（覆盖随后的主分写入，见 design D1：
	## 数值照常即时结算，静默仅压制 total_score label 直写与脉冲）】
	var orchestrator: Node2D = SCORE_BALLOON_ORCHESTRATOR.new()
	game_manager.add_child(orchestrator)
	orchestrator.setup_balloon(attack_score)
	## 气球出生不配音（试听反馈定稿，spec「气球出生无声」）——木琴音阶由编排器
	## 自首枚 BUFF token 到达气球起播，气球入账时刻播 MAX 收尾
	Current.total_score_display_muted = true
	await Tools.time_sleep(0.5)
	## 本次攻击入账前基线（弱点 ×2 用）：结算末端按 (入账后总分 − 基线) 取
	## 本次攻击净得分（覆盖基础分 + 全部 post_attack 申报净额）
	var score_before: int = Current.total_score
	Current.total_score += attack_score
	Current.once_total_score = attack_score
	## 同步本局单次最高得分（跨回合累积，结算画面与遥测共用）
	Current.max_once_score = maxi(Current.max_once_score, Current.once_total_score)
	## 等待攻击动画完成和公共锁释放
	while Current.attack_animation_finished == 0:
		await Tools.time_sleep(0.05)
	Current.hero.hero_state_machine.transition_to("end")
	Current.action_lock = false
	## 掉落格子骰子消耗标记（drop_hunter用）+ 掉落骰子数量（掉落惩罚用）——
	## 都必须在 post_attack buff 之前确定：掉落惩罚 debuff 在管线内读取
	## dropped_dice_count，原先在 _process_dropped_dice（管线后）才写入，
	## 管线读到的是上次攻击的陈旧值（惩罚滞后一次攻击）。口径与
	## _process_dropped_dice 一致：攻击输入 − 参与计分 = 掉落集合，
	## 再排除掉落格子原骰（非新掉落，不计数）
	var _drop_slot_scored := false
	if Current.drop_slot_dice != null:
		for dice in Current.scored_dice_info:
			if dice[0] == Current.drop_slot_dice[0] and dice[1] == Current.drop_slot_dice[1]:
				_drop_slot_scored = true
				break
	Current.drop_slot_consumed_this_turn = _drop_slot_scored
	var _dropped_count := 0
	var _scored_copy: Array = Current.scored_dice_info.duplicate()
	for dice in attack_slime_array_info:
		var _found := false
		for i in range(_scored_copy.size()):
			if _scored_copy[i][0] == dice[0] and _scored_copy[i][1] == dice[1]:
				_scored_copy.remove_at(i)
				_found = true
				break
		if not _found:
			_dropped_count += 1
	## 掉落格子原骰若未参与计分，会落在上面的未计分集合里，但它不是新掉落的
	if Current.drop_slot_dice != null and not _drop_slot_scored:
		_dropped_count -= 1
	Current.dropped_dice_count = _dropped_count
	### 攻击后buff：直接 await 管线（do_post_attack_buff 全项目单订阅者、单发射点，
	### EventBus 转发在此刻等价于直调——直调以取得"结算完成 + 申报列表齐"的确定时点；
	### 申报制下管线零硬等待、即时结算，唯一的跨帧点是 slime_rebirth 的生成等待）
	await BuffSystem.do_post_attack_buff()
	## BOSS 弱点 ×2（结算末端最终乘区，design D4）：全部得分修正之后本次攻击
	## 总得分 ×2，增量走申报演出（external 申报无 buff 归属，token 带 BOSS 图标）。
	## attack_total 与 attack_weaken(-15%) 为乘法可交换，无顺序歧义；
	## score_ceiling 不可能在场（BOSS 无随机诅咒），"末端乘区"契约仅为未来兜底。
	## 弱点一次性：weakness_used 后再达成无翻倍、无驱散（task 6.2）。
	if boss_weakness_slime != null and not boss_weakness_slime.weakness_used:
		var attack_total: int = Current.total_score - score_before
		if attack_total > 0:
			Current.total_score += attack_total
			BuffSystem.declare_external_score(attack_total, "res://images/enemy_icon/boss.png")
		## 按实例驱散固定诅咒（SHALL NOT 走全局 clear_elite_buff，混沌变换不受影响）
		game_manager._dispel_boss_fixed_curses(boss_weakness_slime)
		boss_weakness_slime.weakness_used = true
	## 演出编排：token 错峰飞入气球 → 气球定格并飞向计分板；
	## perform 返回（含异常裁剪兜底）即入账时刻——解除静默 + 显示同步 + 一次入账脉冲
	var declarations: Array = BuffSystem.take_score_declarations()
	await orchestrator.perform(declarations)
	Current.total_score_display_muted = false
	game_manager.total_score.text = str(Current.total_score)
	EffectManager.big_flow_effect(game_manager.total_score)
	orchestrator.queue_free()
	## 如果是赋能技能就消耗能量,然后重置UI
	if Current.power_skill:
		Current.power -= 1
		EventBus.event_emit("skill_power_reset")
		EventBus.event_emit("skill_button_reset")
	## 处理掉落骰子
	await _process_dropped_dice(attack_slime_array_info, dice_type_result)
	## 标记本回合攻击过（连击风暴用）
	Current.last_turn_attacked = true
	## 注意：once_total_score 不在此处清零，由 game_manager.skill_attack() 在 _apply_score_heal() 之后清零
	## 恢复技能UI弹起状态
	hide_all_skill.emit()

## 处理掉落骰子：从攻击结果中提取未参与骰型的骰子，让玩家选择保留1个
func _process_dropped_dice(attack_slime_array_info: Array, dice_type_result: Array):
	var scored_dice_info: Array = dice_type_result[3]  ## 参与计分的骰子
	## 保存掉落格子骰子引用（用于排除非新掉落的骰子）
	var old_drop_slot = Current.drop_slot_dice
	## 计算掉落骰子 = 所有输入骰子 - 参与计分的骰子
	var dropped_dice: Array = []
	var scored_copy = scored_dice_info.duplicate()
	for dice in attack_slime_array_info:
		var found := false
		for i in range(scored_copy.size()):
			if scored_copy[i][0] == dice[0] and scored_copy[i][1] == dice[1]:
				scored_copy.remove_at(i)
				found = true
				break
		if not found:
			dropped_dice.append(dice.duplicate())
	## 设置掉落骰子数量（掉落奖励/掉落惩罚用）
	## 排除掉落格子骰子（它不是新掉落的，不应计入掉落奖励数量）
	var drop_slot_in_dropped := 0
	if old_drop_slot != null:
		for dice in dropped_dice:
			if dice[0] == old_drop_slot[0] and dice[1] == old_drop_slot[1]:
				drop_slot_in_dropped += 1
				break
	Current.dropped_dice_count = dropped_dice.size() - drop_slot_in_dropped
	## 手动触发掉落奖励buff（因为掉落骰子数量在此处才确定）
	await _apply_drop_bonus()
	## 如果掉落格子骰子参与了计分，则从格子中消耗
	## （它已经在dropped_dice中不存在了，因为它是scored_dice的一部分）
	## 如果掉落格子骰子没有参与计分，它已经在dropped_dice中
	## 清空掉落格子（骰子已被消耗或已加入dropped_dice）
	Current._drop_slot_dice = null  ## 临时清空，不触发UI更新
	## 检查禁用掉落格子debuff（通过检查drop_ban_buff是否在buff列表中）
	var buff_sys = game_manager.get_node("/root/BuffSystem")
	var timing_arrays = buff_sys._get_timing_arrays("pre_hero_turn")
	var drop_ban_active := false
	for buff_list in timing_arrays:
		for buff in buff_list:
			if buff.buff_meta.get("debuff_id", "") == "drop_ban":
				drop_ban_active = true
				break
		if drop_ban_active:
			break
	if drop_ban_active:
		Current.drop_slot_dice = null
		return
	## 如果没有掉落骰子，格子变空
	if dropped_dice.size() == 0:
		Current.drop_slot_dice = null
		return
	## 弹出掉落选择界面
	await _show_drop_selection(dropped_dice)

## 手动触发掉落奖励buff（掉落骰子数量在 _process_dropped_dice 中才确定）
func _apply_drop_bonus():
	if Current.dropped_dice_count <= 0:
		return
	var trigger_buffs = BuffSystem.get_buffs_by_tag("drop_bonus_trigger")
	for buff in trigger_buffs:
		## 飘字图标归属窗口（读取方见 EffectManager.float_context_buff）
		EffectManager.float_context_buff = buff
		await buff.process_buff()
		EffectManager.float_context_buff = null

## 显示掉落骰子选择界面，玩家选择1个保留在掉落格子
func _show_drop_selection(dropped_dice: Array):
	## 如果掉落格子已有骰子（不应该有，因为上面已清空，但防御性编程）
	## 玩家从所有掉落骰子中选1个保留
	if dropped_dice.size() == 0:
		return
	## 如果只有1个掉落骰子，直接放入格子
	if dropped_dice.size() == 1:
		Current.drop_slot_dice = dropped_dice[0]
		return
	## 多个掉落骰子，弹出选择界面
	Current.public_lock_array.append("drop_selection")
	var drop_selection_ui = game_manager.get_node("drop_selection_ui")
	drop_selection_ui.setup(dropped_dice)
	## 等待玩家选择完成
	while "drop_selection" in Current.public_lock_array:
		await Tools.time_sleep(0.05)
	## 选择结果存储在 Current 的 meta 中
	if Current.has_meta("drop_selection_result"):
		Current.drop_slot_dice = Current.get_meta("drop_selection_result")
		Current.remove_meta("drop_selection_result")
	else:
		## 玩家未选择（不应该发生），保留第一个
		Current.drop_slot_dice = dropped_dice[0]
func skill_move():
	Current.action_lock = true
	## 判断技能朝向
	var position_offset: Vector2
	var all_slime_array = Current.all_enemy_array.duplicate()
	## 上
	if Current.grid_index.x == Current.hero.hero_grid_index.x and \
	Current.grid_index.y < Current.hero.hero_grid_index.y:
		position_offset = Vector2(0, 16)
		all_slime_array.sort_custom(func(a, b): return a.enemy_grid_index.y > b.enemy_grid_index.y)
	## 下
	if Current.grid_index.x == Current.hero.hero_grid_index.x and \
	Current.grid_index.y > Current.hero.hero_grid_index.y:
		position_offset = Vector2(0, -16)
		all_slime_array.sort_custom(func(a, b): return a.enemy_grid_index.y < b.enemy_grid_index.y)
	## 左
	if Current.grid_index.y == Current.hero.hero_grid_index.y and \
	Current.grid_index.x < Current.hero.hero_grid_index.x:
		position_offset = Vector2(16, 0)
		all_slime_array.sort_custom(func(a, b): return a.enemy_grid_index.x > b.enemy_grid_index.x)
	## 右
	if Current.grid_index.y == Current.hero.hero_grid_index.y and \
	Current.grid_index.x > Current.hero.hero_grid_index.x:
		position_offset = Vector2(-16, 0)
		all_slime_array.sort_custom(func(a, b): return a.enemy_grid_index.x < b.enemy_grid_index.x)
	## 史莱姆移动
	for slime in all_slime_array:
		if slime.enemy_grid_index in Current.skill_attack_range:
			var target_position = slime.position + position_offset
			if target_position not in Current.all_enemy_position_array:
				slime.target_position = target_position
				var old_position = slime.position
				while slime.position == old_position:
					await Tools.time_sleep(0.01)
	## 如果是赋能技能就消耗能量,然后重置UI
	if Current.power_skill:
		Current.power -= 1
		EventBus.event_emit("skill_power_reset")
		EventBus.event_emit("skill_button_reset")
	hide_all_skill.emit()
	## 等待攻击动画完成
	while Current.attack_animation_finished == 0:
		await Tools.time_sleep(0.05)
	## 切换状态
	if Current.is_moved == false:
		Current.hero.animated_sprite_2d.play(Current.hero.hero_name + "_idle")
		Current.hero.hero_state_machine.transition_to("idle")
	else:
		Current.hero.animated_sprite_2d.play(Current.hero.hero_name + "_end")
		Current.hero.hero_state_machine.transition_to("move")
	Current.action_lock = false

func _show_soldier_skill_1_range():
	Current.skill_target_range = []
	var hero_grid_index = Current.clicked_hero.hero_grid_index
	for offset in game_manager.grid_offset:
		var target_grid_index
		target_grid_index = hero_grid_index + offset
		if target_grid_index in game_manager.all_grid_dict:
			game_manager.all_grid_dict[target_grid_index].target.visible = true
			Current.skill_target_range.append(target_grid_index)
	if Current.grid_index in Current.skill_target_range:
		_show_soldier_skill_1_attack()

func _show_soldier_skill_1_attack():
	Current.skill_attack_range = []
	if Current.power_skill == 1:
		for grid_index in Current.skill_target_range:
			## 鼠标选中格子等于技能格子,显示伤害范围
			if Current.grid_index == grid_index:
				if grid_index.x == Current.clicked_hero.hero_grid_index.x:
					var offset = grid_index.y - Current.clicked_hero.hero_grid_index.y
					for attack_grid_index in \
					[grid_index + Vector2(-1, 0),
					grid_index,
					grid_index + Vector2(1, 0),
					grid_index + Vector2(-1, offset),
					grid_index + Vector2(0, offset),
					grid_index + Vector2(1, offset)]:
						if attack_grid_index in game_manager.all_grid_dict:
							game_manager.all_grid_dict[attack_grid_index].attack.visible = true
							Current.skill_attack_range.append(attack_grid_index)
				if grid_index.y == Current.clicked_hero.hero_grid_index.y:
					var offset = grid_index.x - Current.clicked_hero.hero_grid_index.x
					for attack_grid_index in \
					[grid_index + Vector2(0, -1),
					grid_index,
					grid_index + Vector2(0, 1),
					grid_index + Vector2(offset, -1),
					grid_index + Vector2(offset, 0),
					grid_index + Vector2(offset, 1)]:
						if attack_grid_index in game_manager.all_grid_dict:
							game_manager.all_grid_dict[attack_grid_index].attack.visible = true
							Current.skill_attack_range.append(attack_grid_index)
	else:
		for grid_index in Current.skill_target_range:
			## 鼠标选中格子等于技能格子,显示伤害范围
			if Current.grid_index == grid_index:
				if grid_index.x == Current.clicked_hero.hero_grid_index.x:
					for attack_grid_index in \
					[grid_index + Vector2(-1, 0), grid_index, grid_index + Vector2(1, 0)]:
						if attack_grid_index in game_manager.all_grid_dict:
							game_manager.all_grid_dict[attack_grid_index].attack.visible = true
							Current.skill_attack_range.append(attack_grid_index)
				if grid_index.y == Current.clicked_hero.hero_grid_index.y:
					for attack_grid_index in \
					[grid_index + Vector2(0, -1), grid_index, grid_index + Vector2(0, 1)]:
						if attack_grid_index in game_manager.all_grid_dict:
							game_manager.all_grid_dict[attack_grid_index].attack.visible = true
							Current.skill_attack_range.append(attack_grid_index)
	var attack_slime_array_info = _fetch_attack_slime_array_info(_fetch_attack_slime_array())
	#count_highest_score([['red',1],['red',5],['blue',2]])
	#var dice_type_point = _count_dice_type(attack_slime_array_info)
	var dice_type_point = ScoringAlgorithm.count_total_score(attack_slime_array_info)
	Current.dice_type_point = dice_type_point[0]
	#print(dice_type_point)
	_show_dice_panel(dice_type_point)

func _show_soldier_skill_2_range():
	Current.skill_target_range = []
	var hero_grid_index = Current.clicked_hero.hero_grid_index
	for offset in game_manager.grid_offset:
		var target_grid_index
		target_grid_index = hero_grid_index + offset
		if target_grid_index in game_manager.all_grid_dict:
			game_manager.all_grid_dict[target_grid_index].target.visible = true
			Current.skill_target_range.append(target_grid_index)
	if Current.grid_index in Current.skill_target_range:
		_show_soldier_skill_2_attack()

func _show_soldier_skill_2_attack():
	Current.skill_attack_range = []
	if Current.power_skill == 2:
		for grid_index in Current.skill_target_range:
			## 鼠标选中格子等于技能格子,显示伤害范围
			if Current.grid_index == grid_index:
				Current.skill_attack_range = Current.skill_target_range.duplicate()
				## 加入英雄围四个角的坐标
				var offset_list = [Vector2(1, 1), Vector2(1, -1), Vector2(-1, 1), Vector2(-1, -1)]
				for offset in offset_list:
					Current.skill_attack_range.append(Current.clicked_hero.hero_grid_index + offset)
				for attack_grid_index in Current.skill_attack_range:
					if attack_grid_index in game_manager.all_grid_dict:
						game_manager.all_grid_dict[attack_grid_index].attack.visible = true
	else:
		for grid_index in Current.skill_target_range:
			## 鼠标选中格子等于技能格子,显示伤害范围
			if Current.grid_index == grid_index:
				Current.skill_attack_range = Current.skill_target_range
				for attack_grid_index in Current.skill_attack_range:
					if attack_grid_index in game_manager.all_grid_dict:
						game_manager.all_grid_dict[attack_grid_index].attack.visible = true
	var attack_slime_array_info = _fetch_attack_slime_array_info(_fetch_attack_slime_array())
	#_count_dice_type([['red',1],['red',5],['blue',2]])
	#var dice_type_point = _count_dice_type(attack_slime_array_info)
	var dice_type_point = ScoringAlgorithm.count_total_score(attack_slime_array_info)
	Current.dice_type_point = dice_type_point[0]
	#print(dice_type_point)
	_show_dice_panel(dice_type_point)

func _show_soldier_skill_3_range():
	Current.skill_target_range = []
	var hero_grid_index = Current.clicked_hero.hero_grid_index
	for offset in game_manager.grid_offset:
		var target_grid_index
		target_grid_index = hero_grid_index + offset
		if target_grid_index in game_manager.all_grid_dict:
			game_manager.all_grid_dict[target_grid_index].target.visible = true
			Current.skill_target_range.append(target_grid_index)
	if Current.grid_index in Current.skill_target_range:
		_show_soldier_skill_3_attack()

func _show_soldier_skill_3_attack():
	Current.skill_attack_range = []
	for grid_index in Current.skill_target_range:
			## 鼠标选中格子等于技能格子,显示伤害范围
			if Current.grid_index == grid_index:
				## 上
				if grid_index.x == Current.clicked_hero.hero_grid_index.x and \
				grid_index.y < Current.clicked_hero.hero_grid_index.y:
					for attack_grid_index in [
						grid_index + Vector2(-1, 0),
						grid_index + Vector2(1, 0),
						grid_index + Vector2(-1, -1),
					 	grid_index + Vector2(0, -1),
					 	grid_index + Vector2(1, -1)
					]:
						if attack_grid_index in game_manager.all_grid_dict:
							game_manager.all_grid_dict[attack_grid_index].attack.visible = true
							Current.skill_attack_range.append(attack_grid_index)
				## 下
				if grid_index.x == Current.clicked_hero.hero_grid_index.x and \
				grid_index.y > Current.clicked_hero.hero_grid_index.y:
					for attack_grid_index in [
						grid_index + Vector2(-1, 0),
						grid_index + Vector2(1, 0),
						grid_index + Vector2(-1, 1),
					 	grid_index + Vector2(0, 1),
					 	grid_index + Vector2(1, 1)
					]:
						if attack_grid_index in game_manager.all_grid_dict:
							game_manager.all_grid_dict[attack_grid_index].attack.visible = true
							Current.skill_attack_range.append(attack_grid_index)
				## 左
				if grid_index.y == Current.clicked_hero.hero_grid_index.y and \
				grid_index.x < Current.clicked_hero.hero_grid_index.x:
					for attack_grid_index in [
						grid_index + Vector2(0, -1),
						grid_index + Vector2(0, 1),
						grid_index + Vector2(-1, 1),
					 	grid_index + Vector2(-1, 0),
					 	grid_index + Vector2(-1, -1)
					]:
						if attack_grid_index in game_manager.all_grid_dict:
							game_manager.all_grid_dict[attack_grid_index].attack.visible = true
							Current.skill_attack_range.append(attack_grid_index)
				## 右
				if grid_index.y == Current.clicked_hero.hero_grid_index.y and \
				grid_index.x > Current.clicked_hero.hero_grid_index.x:
					for attack_grid_index in [
						grid_index + Vector2(0, 1),
						grid_index + Vector2(0, -1),
						grid_index + Vector2(1, 1),
					 	grid_index + Vector2(1, 0),
					 	grid_index + Vector2(1, -1)
					]:
						if attack_grid_index in game_manager.all_grid_dict:
							game_manager.all_grid_dict[attack_grid_index].attack.visible = true
							Current.skill_attack_range.append(attack_grid_index)

## 直线三格和直线到底
func _show_soldier_skill_3_attack_bak():
	Current.skill_attack_range = []
	if Current.power_skill == 3:
		var hero_grid_index = Current.clicked_hero.hero_grid_index
		for grid_index in Current.skill_target_range:
			## 鼠标选中格子等于技能格子,显示伤害范围
			if Current.grid_index == grid_index:
				var offset = Current.grid_index - hero_grid_index
				var attack_grid_index = hero_grid_index
				for i in range(6):
					attack_grid_index += offset
					if attack_grid_index in game_manager.all_grid_dict:
						Current.skill_attack_range.append(attack_grid_index)
						game_manager.all_grid_dict[attack_grid_index].attack.visible = true
	else:
		var hero_grid_index = Current.clicked_hero.hero_grid_index
		for grid_index in Current.skill_target_range:
			## 鼠标选中格子等于技能格子,显示伤害范围
			if Current.grid_index == grid_index:
				var offset = Current.grid_index - hero_grid_index
				var attack_grid_index = hero_grid_index
				for i in range(3):
					attack_grid_index += offset
					if attack_grid_index in game_manager.all_grid_dict:
						Current.skill_attack_range.append(attack_grid_index)
						game_manager.all_grid_dict[attack_grid_index].attack.visible = true
	var attack_slime_array_info = _fetch_attack_slime_array_info(_fetch_attack_slime_array())
	#_count_dice_type([['red',1],['red',5],['blue',2]])
	var dice_type_point = ScoringAlgorithm.count_highest_score(attack_slime_array_info)
	Current.dice_type_point = dice_type_point[1]
	#print(dice_type_point)
	_show_dice_panel(dice_type_point)

## 所有在红格子里的史莱姆组
func _fetch_attack_slime_array():
	var slime_array: Array
	for slime in Current.all_enemy_array:
		if slime.enemy_grid_index in Current.skill_attack_range:
			slime_array.append(slime)
	return slime_array

## 统计史莱姆骰子的颜色、点数、数量, return: [[<color>, <dice_num>], ...]
## example: [[\"red\"， 3]， [\"blue\", 3]]
## 包含掉落格子骰子（如果有）
func _fetch_attack_slime_array_info(slime_array):
	var slime_color_dict := {
		"slime_small": "green",
		"slime_small_red": "red",
		"slime_small_yellow": "yellow",
		"slime_small_blue": "blue"
	}
	var attack_slime_array_info: Array
	for slime in slime_array:
		var slime_color = slime_color_dict[Tools.fetch_slime_scene(slime)]
		if slime_color:
			attack_slime_array_info.append([slime_color, slime.dice_point])
		else:
			assert(false, "slime have not color")
	## 追加掉落格子骰子
	if Current.drop_slot_dice != null:
		attack_slime_array_info.append(Current.drop_slot_dice.duplicate())
	return attack_slime_array_info

## 骰型等级金币累计：按结算结果 [1]（骰型名数组）与 [2]（各骰型骰子数数组）定级累加到本关奖励
## 等级口径与 _build_dice_type_bbcode 一致（clampi(count-1,1,5)）；none 为未构成骰型的骰子，不计奖励
func _add_dice_type_add_coin(dice_type_result: Array) -> void:
	var type_array: Array = dice_type_result[1]
	var dice_array: Array = dice_type_result[2]
	for index in type_array.size():
		if type_array[index] == "none":
			continue
		var dice_count: int = dice_array[index]
		var level: int = clampi(dice_count - 1, 1, 5)
		Current.dice_type_add_coin += LEVEL_COINS[level]

## 生成骰型行富文本：wave 包裹的 lv.等级 + 按骰子数量的骰子图标
func _build_dice_type_bbcode(dice_type: String, dice_count: int) -> String:
	var level: int = clampi(dice_count - 1, 1, 5)
	var lv_text: String
	if level == 5:
		lv_text = "[rainbow %s]lv.5[/rainbow]" % LEVEL_COLORS[5]["rainbow"]
	else:
		lv_text = "[color=%s]lv.%d[/color]" % [LEVEL_COLORS[level]["font"], level]
	var icons := ""
	for i in range(dice_count):
		icons += "[font sp=-7] [/font][img=14]res://images/ui_icon/dice_icon.tres[/img]"
	return "[wave amp=40.0 freq=7.0 connected=1]%s%s[/wave]" % [lv_text, icons]

## 骰型板展示待攻击史莱姆的分值和骰型
func _show_dice_panel(dice_type_point):
	var score = dice_type_point[0]
	_apply_score_visual(score)
	_play_score_bounce(score)
	game_manager.score_bar_label.text = str(score)
	game_manager.score_bar_label.show()

	var frame_dict = {
		1: game_manager.one_score_frame.get("theme_override_styles/panel"),
		2: game_manager.two_score_frame.get("theme_override_styles/panel"),
		3: game_manager.three_score_frame.get("theme_override_styles/panel"),
		4: game_manager.four_score_frame.get("theme_override_styles/panel"),
		5: game_manager.five_score_frame.get("theme_override_styles/panel"),
		6: game_manager.six_score_frame.get("theme_override_styles/panel"),
		'duizi': game_manager.duizi_percent_frame.get("theme_override_styles/panel"),
		'shunzi': game_manager.shunzi_percent_frame.get("theme_override_styles/panel"),
		'tongse': game_manager.tongse_percent_frame.get("theme_override_styles/panel"),
		'tongdui': game_manager.tongdui_percent_frame.get("theme_override_styles/panel"),
		'tongshun': game_manager.tongshun_percent_frame.get("theme_override_styles/panel")
	}

	## 渲染前先清空全部骰型行富文本（未命中行保持空白）
	for type in dice_type_dict.keys():
		var type_frame = game_manager.get(type + "_percent_frame")
		type_frame.get_node("RichTextLabel").text = ""

	## 骰型框线和设置倍率
	#for type in dice_type_point[1]:
		#frame_dict[type].border_color = Color.html(game_manager.color["red"])
	for index in range(dice_type_point[1].size()):
		var dice_type = dice_type_point[1][index]
		## "none"类型没有对应的骰型行UI，跳过
		if dice_type == "none":
			continue
		frame_dict[dice_type].border_color = Color.html(game_manager.color["grid_red"])
		Current.set(dice_type_dict[dice_type], Current.dice_multiplier_dict[dice_type_point[2][index]][dice_type])
		## 命中骰型行动态显示等级与骰子图标
		var dice_count: int = dice_type_point[2][index]
		var dice_frame = game_manager.get(dice_type + "_percent_frame")
		dice_frame.get_node("RichTextLabel").text = _build_dice_type_bbcode(dice_type, dice_count)

## 清空板展示史莱姆对应的点数和骰型
func _reset_dice_panel():
	var label = game_manager.score_bar_label
	var ls = label.label_settings
	ls.font_size = 14
	ls.font_color = Color.WHITE
	label.material = null
	label.scale = Vector2.ONE
	label.text = ""
	label.hide()
	## 面板清空即离开燃烧区段：停得分爆档驻留抖动（幂等，攻击点击路径由
	## skill_attack 入口先停、预览收起/离开棋盘经此处兜底），
	## 下次展示 1000+ 视为重新「进入爆档」（可再起驻留抖）
	EffectManager.window_shake_sustained_stop()
	_last_score_zone = 0
	var frame_dict = {
		1: game_manager.one_score_frame.get("theme_override_styles/panel"),
		2: game_manager.two_score_frame.get("theme_override_styles/panel"),
		3: game_manager.three_score_frame.get("theme_override_styles/panel"),
		4: game_manager.four_score_frame.get("theme_override_styles/panel"),
		5: game_manager.five_score_frame.get("theme_override_styles/panel"),
		6: game_manager.six_score_frame.get("theme_override_styles/panel"),
		'duizi': game_manager.duizi_percent_frame.get("theme_override_styles/panel"),
		'shunzi': game_manager.shunzi_percent_frame.get("theme_override_styles/panel"),
		'tongse': game_manager.tongse_percent_frame.get("theme_override_styles/panel"),
		'tongdui': game_manager.tongdui_percent_frame.get("theme_override_styles/panel"),
		'tongshun': game_manager.tongshun_percent_frame.get("theme_override_styles/panel")
	}
	for i in frame_dict.values():
		i.border_color = Color.html(game_manager.color["alpha0"])
	## 清空全部骰型行富文本
	for type in dice_type_dict.keys():
		var type_frame = game_manager.get(type + "_percent_frame")
		type_frame.get_node("RichTextLabel").text = ""
	Current.base_score = 0
	Current.percent_score = 0
	## 恢复初始lv1倍率
	for key in dice_type_dict.keys():
		if Current.get(dice_type_dict[key]) != Current.dice_multiplier_dict[2][key]:
			Current.set(dice_type_dict[key], Current.dice_multiplier_dict[2][key])
	## 重置掉落行显示（反映当前 drop_slot_dice 状态）
	Current._update_drop_slot_ui()

## 分值区段索引：0=0-99, 1=100-299, 2=300-999, 3=1000+
func _get_score_zone(score: int) -> int:
	if score >= 1000:
		return 3
	elif score >= 300:
		return 2
	elif score >= 100:
		return 1
	return 0

## 上次分值区段（得分爆档驻留抖动判定用）：面板清空（_reset_dice_panel）即归零，
## 重新展示 1000+ 视为再次「进入爆档」；已在燃烧区段内的重复渲染不重启抖动
var _last_score_zone := 0

## 根据分值区段设置 score_bar_label 的视觉属性
func _apply_score_visual(score: int) -> void:
	var zone = _get_score_zone(score)
	## 得分爆档驻留抖动（spec「得分爆档持续抖动」）：单次攻击预览得分使计分板
	## 首次进入 1000+ 燃烧区段时，与燃烧视觉（下方 _start_score_shake）同刻开始
	## 持续轻抖，驻留至点击攻击（skill_attack 入口 stop）/预览面板收起
	## （_reset_dice_panel stop）/预览离开爆档（此处 zone<3 stop）任一时刻止；
	## 已在燃烧区段内的重复渲染（同悬停重算）不重启
	if zone == 3 and _last_score_zone < 3:
		EffectManager.window_shake_sustained("light")
	elif zone < 3 and _last_score_zone == 3:
		EffectManager.window_shake_sustained_stop()
	_last_score_zone = zone
	var label = game_manager.score_bar_label
	var ls = label.label_settings
	match zone:
		0:
			ls.font_size = 16
			_stop_score_shake(label)
		1:
			ls.font_size = 17
			ls.font_color = Color.html("#FFD700")
			_stop_score_shake(label)
		2:
			ls.font_size = 18
			ls.font_color = Color.html("#FF6B35")
			_stop_score_shake(label)
		3:
			ls.font_size = 19
			ls.font_color = Color.html("#FF2200")
			_start_score_shake(label)

## 停止摇摆晃动并重置旋转
func _stop_score_shake(label: Label) -> void:
	if _score_shake_tween:
		_score_shake_tween.kill()
		_score_shake_tween = null
	label.rotation_degrees = 0.0

## 启动zone3摇摆晃动动画（左右晃动，循环播放）
func _start_score_shake(label: Label) -> void:
	_stop_score_shake(label)
	_score_shake_tween = create_tween().set_loops()
	# 向右晃 +8度
	_score_shake_tween.tween_property(label, "rotation_degrees", 8.0, 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	# 向左晃 -8度
	_score_shake_tween.tween_property(label, "rotation_degrees", -8.0, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# 回中
	_score_shake_tween.tween_property(label, "rotation_degrees", 0.0, 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	# 短暂停顿，让节奏更自然
	_score_shake_tween.tween_interval(0.3)

## 弹跳动画Tween引用
var _score_bounce_tween: Tween = null
## 摇摆晃动Tween引用
var _score_shake_tween: Tween = null

## 根据分值区段播放弹跳缩放动画
func _play_score_bounce(score: int) -> void:
	if _score_bounce_tween:
		_score_bounce_tween.kill()
	var zone = _get_score_zone(score)
	var label = game_manager.score_bar_label
	var scale_target: float
	var scale_duration: float
	var bounce_duration: float
	match zone:
		0:
			scale_target = 1.1
			scale_duration = 0.08
			bounce_duration = 0.12
		1:
			scale_target = 1.2
			scale_duration = 0.1
			bounce_duration = 0.15
		2:
			scale_target = 1.35
			scale_duration = 0.1
			bounce_duration = 0.15
		3:
			scale_target = 1.5
			scale_duration = 0.12
			bounce_duration = 0.18
	_score_bounce_tween = create_tween()
	_score_bounce_tween.tween_property(label, "scale", Vector2(scale_target, scale_target), scale_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_score_bounce_tween.tween_property(label, "scale", Vector2.ONE, bounce_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

## 计算选中的最高最终骰型
## return ['none', round(none_score_dice[0]), none_score_dice[1]]
## [<类型>, <分数>, <参与计算的骰子数组>]
func _count_dice_type(attack_slime_array_info):
	var duizi_score_dice = _count_duizi(attack_slime_array_info)
	var shunzi_score_dice = _count_shunzi(attack_slime_array_info)
	var tongse_score_dice = _count_tongse(attack_slime_array_info)
	var tongdui_score_dice = _count_tongdui(attack_slime_array_info)
	var tongshun_score_dice = _count_tongshun(attack_slime_array_info)
	var all_score_dict := {
		'duizi': duizi_score_dice,
		'shunzi': shunzi_score_dice,
		'tongse': tongse_score_dice,
		'tongdui': tongdui_score_dice,
		'tongshun': tongshun_score_dice
	}
	var biggest_score := []
	for score in all_score_dict:
		#print(score, all_score_dict[score])
		if all_score_dict[score][0] > 0:
			if biggest_score:
				if all_score_dict[score][0] > biggest_score[1]:
					biggest_score = [score, all_score_dict[score][0], all_score_dict[score][1]]
			else:
				biggest_score = [score, all_score_dict[score][0], all_score_dict[score][1]]
	if biggest_score:
		biggest_score[1] = round(biggest_score[1])
		#print(biggest_score)
		return biggest_score
	else:
		## 没有任何骰型组合 → 返回分数0
		return ['none', 0, []]

## 对子算法
func _count_duizi(attack_slime_array_info):
	var score_dict := {
		1: Current.one_score,
		2: Current.two_score,
		3: Current.three_score,
		4: Current.four_score,
		5: Current.five_score,
		6: Current.six_score
	}
	var resut_dict := {1: [], 2: [], 3: [], 4: [], 5: [], 6: []}
	for point in attack_slime_array_info:
		resut_dict[point[1]].append(point[1])
	var score := 0.0
	var tmp_score := 0.0
	var tmp_item := []
	for v in resut_dict.values():
		if tmp_item:
			if v.size() >= tmp_item.size():
				tmp_item = v
		else:
			if v.size() >= 2:
				tmp_item = v
	if tmp_item:
		for point in tmp_item:
			tmp_score += score_dict[point]
		score = tmp_score * (Current.duizi_percent / 100.0)
	return [score, tmp_item]

## 顺子算法
func _count_shunzi(attack_slime_array_info):
	var score_dict := {
		1: Current.one_score,
		2: Current.two_score,
		3: Current.three_score,
		4: Current.four_score,
		5: Current.five_score,
		6: Current.six_score
	}
	var score := 0.0
	var tmp_score := 0.0
	var tmp_item := []
	var flag := 0
	var tmp_array_1 := []
	var tmp_array_2 := []
	var unique_porint_array := []
	for point in attack_slime_array_info:
		if not unique_porint_array.has(point[1]):
			unique_porint_array.append(point[1])
	unique_porint_array.sort()
	for point in unique_porint_array:
		if flag == 0:
			if tmp_array_1:
				if point - 1 == tmp_array_1[tmp_array_1.size() - 1]:
					tmp_array_1.append(point)
				else:
					if tmp_array_1.size() > 2:
						tmp_item = tmp_array_1
						break
					else:
						flag += 1
						tmp_array_2.append(point)
						continue
			else:
				tmp_array_1.append(point)
		else:
			if point - 1 == tmp_array_2[tmp_array_2.size() - 1]:
				tmp_array_2.append(point)
			else:
				tmp_item = tmp_array_2
				break
	if tmp_array_2.size() >= 2:
		tmp_item = tmp_array_2
	else:
		if tmp_array_1.size() >= 2:
			tmp_item = tmp_array_1
		else:
			tmp_item = []
	if tmp_item:
		for point in tmp_item:
			tmp_score += score_dict[point]
		score = tmp_score * (Current.shunzi_percent / 100.0)
	return [score, tmp_item]

## 同色算法
func _count_tongse(attack_slime_array_info):
	var score_dict := {
		1: Current.one_score,
		2: Current.two_score,
		3: Current.three_score,
		4: Current.four_score,
		5: Current.five_score,
		6: Current.six_score
	}
	var resut_dict := {"red": [], "yellow": [], "green": [], "blue": []}
	for point in attack_slime_array_info:
		resut_dict[point[0]].append(point[1])
	var score := 0.0
	var tmp_score := 0.0
	var tmp_item := []
	for v in resut_dict.values():
		if tmp_item:
			if v.size() == tmp_item.size():
				var count_1 = 0
				for i in v:
					count_1 += i
				var count_2 = 0
				for i in tmp_item:
					count_2 += i
				if count_1 > count_2:
					tmp_item = v
			if v.size() > tmp_item.size():
				tmp_item = v
		else:
			if v.size() >= 2:
				tmp_item = v
	if tmp_item:
		for point in tmp_item:
			tmp_score += score_dict[point]
		score = tmp_score * (Current.tongse_percent / 100.0)
	return [score, tmp_item]

## 同色对子算法
func _count_tongdui(attack_slime_array_info):
	var score_dict := {
		1: Current.one_score,
		2: Current.two_score,
		3: Current.three_score,
		4: Current.four_score,
		5: Current.five_score,
		6: Current.six_score
	}
	var resut_dict := {1: [], 2: [], 3: [], 4: [], 5: [], 6: []}
	for point in attack_slime_array_info:
		resut_dict[point[1]].append(point)
	var tmp_item := []
	for v in resut_dict.values():
		if tmp_item:
			if v.size() >= tmp_item.size():
				tmp_item = v
		else:
			if v.size() >= 2:
				tmp_item = v
	resut_dict = {"red": [], "yellow": [], "green": [], "blue": []}
	for point in tmp_item:
		resut_dict[point[0]].append(point[1])
	var score := 0.0
	var tmp_score := 0.0
	tmp_item = []
	for v in resut_dict.values():
		if tmp_item:
			if v.size() == tmp_item.size():
				var count_1 = 0
				for i in v:
					count_1 += i
				var count_2 = 0
				for i in tmp_item:
					count_2 += i
				if count_1 > count_2:
					tmp_item = v
			if v.size() > tmp_item.size():
				tmp_item = v
		else:
			if v.size() >= 2:
				tmp_item = v
	if tmp_item:
		for point in tmp_item:
			tmp_score += score_dict[point]
		score = tmp_score * (Current.tongdui_percent / 100.0)
	return [score, tmp_item]

## 同色顺子算法
func _count_tongshun(attack_slime_array_info):
	var score_dict := {
		1: Current.one_score,
		2: Current.two_score,
		3: Current.three_score,
		4: Current.four_score,
		5: Current.five_score,
		6: Current.six_score
	}
	var score := 0.0
	var tmp_score := 0.0
	var tmp_item := []
	## 计算同色组
	var resut_dict := {"red": [], "yellow": [], "green": [], "blue": []}
	for point in attack_slime_array_info:
		resut_dict[point[0]].append(point[1])
	for v in resut_dict.values():
		if tmp_item:
			if v.size() == tmp_item.size():
				var count_1 = 0
				for i in v:
					count_1 += i
				var count_2 = 0
				for i in tmp_item:
					count_2 += i
				if count_1 > count_2:
					tmp_item = v
			if v.size() > tmp_item.size():
				tmp_item = v
		else:
			if v.size() >= 2:
				tmp_item = v
	## 计算顺子
	var flag := 0
	var tmp_array_1 := []
	var tmp_array_2 := []
	var unique_porint_array := []
	for point in tmp_item:
		if not unique_porint_array.has(point):
			unique_porint_array.append(point)
	unique_porint_array.sort()
	for point in unique_porint_array:
		if flag == 0:
			if tmp_array_1:
				if point - 1 == tmp_array_1[tmp_array_1.size() - 1]:
					tmp_array_1.append(point)
				else:
					if tmp_array_1.size() > 2:
						tmp_item = tmp_array_1
						break
					else:
						flag += 1
						tmp_array_2.append(point)
						continue
			else:
				tmp_array_1.append(point)
		else:
			if point - 1 == tmp_array_2[tmp_array_2.size() - 1]:
				tmp_array_2.append(point)
			else:
				tmp_item = tmp_array_2
				break
	if tmp_array_2.size() >= 2:
		tmp_item = tmp_array_2
	else:
		if tmp_array_1.size() >= 2:
			tmp_item = tmp_array_1
		else:
			tmp_item = []
	if tmp_item:
		for point in tmp_item:
			tmp_score += score_dict[point]
		score = tmp_score * (Current.tongshun_percent / 100.0)
	return [score, tmp_item]
