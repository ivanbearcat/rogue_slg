extends Buff

## 混沌变换（BOSS 常驻固定能力，stage-cadence-weakness-boss design D5）
##
## 每个敌方回合随机二选一（变换颜色 / 变换点数），对全场全部史莱姆
## （含 BOSS 自身骰子）批量执行该模式的变换；批量完成前阻塞回合推进
## （public_lock + 完成计数等待模式照抄 slime_chaos_buff）。
##
## 执行体分流（design D5 硬约定）：
##   普通史莱姆：直调 game_manager._execute_slime_reroll（绕过 slime_reroll 玩家
##     豁免入口——该豁免面向玩家途径，BOSS 能力是新增类别）；
##   BOSS 自身：走 _execute_boss_inplace_transform 原位变换（变色族色贴图映射 /
##     变点骰面帧替换），不重生成实例——queue_free 重建会丢
##     is_boss/gate_type/weakness_used，破坏读档与弱点。
##
## _forced_mode 测试钩子（task 5.1 函数级验证"注入固定选择断言模式与执行对象集合"）：
## 非 "" 时本回合按注入值执行（"color"/"point"），运行时为空走随机。

## 完成计数（照抄 slime_chaos：单次 process_buff 内的瞬态计数，不跨回合存活）
var count_slime_reroll := 0
## 测试注入钩子：固定本回合的变换模式（运行时保持空 = 随机二选一）
var _forced_mode := ""

func set_buff():
	var texture = load(buff_meta["debuff_icon"])
	debuff_texture = SceneManager.create_scene("debuff_texture")
	debuff_texture.texture = texture
	game_manager.debuff_container.add_child(debuff_texture)
	debuff_texture.set_rich_tooltip(TooltipFormatter.format_debuff(buff_meta))

func process_buff():
	Current.public_lock_array.append("chaos_transform_buff")
	## 完成信号只挂一次（重复 connect 会被引擎拒绝并刷错误日志；计数等待语义不变）
	if not game_manager.slime_reroll_finished.is_connected(count_slime_reroll_finished):
		game_manager.slime_reroll_finished.connect(count_slime_reroll_finished)
	## 每回合随机二选一：变换颜色 / 变换点数（测试钩子非空时按注入值执行）
	var mode: String = _forced_mode if _forced_mode != "" else ["color", "point"].pick_random()
	var count := 0
	for slime in Current.all_enemy_array:
		if not is_instance_valid(slime):
			continue
		## BOSS 自身原位变换（独立分支，不重生成）；普通史莱姆直调重掷执行体
		if slime.is_boss:
			game_manager._execute_boss_inplace_transform(slime, mode == "point")
		elif mode == "point":
			game_manager._execute_slime_reroll(slime, 1, 0)
		else:
			game_manager._execute_slime_reroll(slime, 0, 1)
		count += 1
	while count_slime_reroll != count:
		await Tools.time_sleep(0.05)
	count_slime_reroll = 0
	Current.public_lock_array.erase("chaos_transform_buff")

func count_slime_reroll_finished():
	count_slime_reroll += 1

func clear_buff():
	clear_debuff_texture()
