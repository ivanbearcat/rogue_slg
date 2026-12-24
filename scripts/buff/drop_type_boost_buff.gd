extends Buff

func set_buff():
	var texture = load(buff_meta["buff_icon"])
	buff_texture = SceneManager.create_scene("buff_texture")
	buff_texture.texture = texture
	game_manager.buff_container.add_child(buff_texture)
	buff_texture.set_rich_tooltip(TooltipFormatter.format_buff(buff_meta))

func process_buff():
	var dropped_count: int = Current.dropped_dice_count
	if dropped_count <= 0:
		return
	var _dice_types = ["duizi", "shunzi", "tongse", "tongdui", "tongshun"]
	for i in range(dropped_count):
		var _rand_type = _dice_types[randi_range(0, 4)]
		EffectManager.buff_pop_effect(buff_texture)
		## 封印态写入守卫（seal-absorb-guard）：掷中封印骰型 → 增量并入封印记账
		## （显示值/倍率表保持 0，清除时归还）；未封印走原路径，触发路径不变
		if BuffSystem.absorb_type_delta(_rand_type, 6):
			continue
		match _rand_type:
			"duizi": Current.duizi_percent += 6; game_manager._update_multiplier_dict("duizi_percent", "add", 6)
			"shunzi": Current.shunzi_percent += 6; game_manager._update_multiplier_dict("shunzi_percent", "add", 6)
			"tongse": Current.tongse_percent += 6; game_manager._update_multiplier_dict("tongse_percent", "add", 6)
			"tongdui": Current.tongdui_percent += 6; game_manager._update_multiplier_dict("tongdui_percent", "add", 6)
			"tongshun": Current.tongshun_percent += 6; game_manager._update_multiplier_dict("tongshun_percent", "add", 6)

func clear_buff():
	pass
