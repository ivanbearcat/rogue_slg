extends Buff

func set_buff():
	var texture = load(buff_meta["buff_icon"])
	buff_texture = SceneManager.create_scene("buff_texture")
	buff_texture.texture = texture
	game_manager.buff_container.add_child(buff_texture)
	buff_texture.set_rich_tooltip(TooltipFormatter.format_buff(buff_meta))

func process_buff():
	var kill_count: int = Current.pattern_kill_sum
	if kill_count <= 0:
		return
	for i in range(kill_count):
		var _rand_num = randi_range(1, 6)
		EffectManager.buff_pop_effect(buff_texture)
		## 封印态写入守卫（seal-absorb-guard）：掷中封印点数 → 增量并入封印记账
		## （显示保持 0，清除时归还）；未封印走原路径，触发路径不变
		if BuffSystem.absorb_base_delta(_rand_num, 1):
			continue
		match _rand_num:
			1: Current.one_score += 1
			2: Current.two_score += 1
			3: Current.three_score += 1
			4: Current.four_score += 1
			5: Current.five_score += 1
			6: Current.six_score += 1

func clear_buff():
	pass
