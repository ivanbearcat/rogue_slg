extends Buff

func set_buff():
	# 进化霸主：创建自身图标（购买激活与读档重建共用此路径）
	_setup_overlord_icon()

func process_buff():
	# 进化霸主 - 进化系≥4时：每回合随机基础分+1 + 随机倍率+1%
	if BuffSystem.get_family_count("evolution") < 4:
		return
	# 随机基础分+1（封印态写入守卫：seal-absorb-guard——掷中封印点数增量并入
	# 封印记账，显示保持 0；未封印保持原路径）
	var _rand_num = randi_range(1, 6)
	var _score_name = ""
	if not BuffSystem.absorb_base_delta(_rand_num, 1):
		match _rand_num:
			1: Current.one_score += 1; _score_name = "一点"
			2: Current.two_score += 1; _score_name = "二点"
			3: Current.three_score += 1; _score_name = "三点"
			4: Current.four_score += 1; _score_name = "四点"
			5: Current.five_score += 1; _score_name = "五点"
			6: Current.six_score += 1; _score_name = "六点"
	# 随机倍率+1%（封印态写入守卫：seal-absorb-guard——掷中封印骰型增量并入
	# 封印记账，显示值/倍率表保持 0；未封印保持原路径）
	var _dice_types = ["duizi", "shunzi", "tongse", "tongdui", "tongshun"]
	var _rand_type = _dice_types[randi_range(0, 4)]
	var _type_name = ""
	if not BuffSystem.absorb_type_delta(_rand_type, 1):
		match _rand_type:
			"duizi": Current.duizi_percent += 1; game_manager._update_multiplier_dict("duizi_percent", "add", 1); _type_name = "对子"
			"shunzi": Current.shunzi_percent += 1; game_manager._update_multiplier_dict("shunzi_percent", "add", 1); _type_name = "顺子"
			"tongse": Current.tongse_percent += 1; game_manager._update_multiplier_dict("tongse_percent", "add", 1); _type_name = "同色"
			"tongdui": Current.tongdui_percent += 1; game_manager._update_multiplier_dict("tongdui_percent", "add", 1); _type_name = "同对"
			"tongshun": Current.tongshun_percent += 1; game_manager._update_multiplier_dict("tongshun_percent", "add", 1); _type_name = "同顺"
	# 视觉反馈：+1/+1% 由计分板增减飘字承接（setter 拦截，本 buff 执行窗口内带霸主图标），
	# 不再在英雄位置弹加成飘字
	# 触发闪光：仅闪霸主自身图标（不再联动闪烁同族）
	flash_icon()

func clear_buff():
	pass
