extends Buff

func set_buff():
	var texture = load(buff_meta["debuff_icon"])
	debuff_texture = SceneManager.create_scene("debuff_texture")
	debuff_texture.texture = texture
	game_manager.debuff_container.add_child(debuff_texture)
	debuff_texture.set_rich_tooltip(TooltipFormatter.format_debuff(buff_meta))

func process_buff():
	var slime_count = 0
	for _slime in Current.all_enemy_array:
		if is_instance_valid(_slime):
			slime_count += 1
	var penalty = slime_count / 3
	if penalty <= 0:
		return
	## 封印态写入守卫（seal-absorb-guard）：负向全点数写入同口径吸收——
	## 被封印点数记账递减（显示保持 0，maxi(0) 下限同未封印路径），
	## 未封印点数走原 maxi(0,…) 路径
	var score_points = ["one_score", "two_score", "three_score", "four_score", "five_score", "six_score"]
	for i in score_points.size():
		var point: int = i + 1
		if BuffSystem.absorb_base_delta(point, -penalty):
			continue
		var key: String = score_points[i]
		if Current.get(key) > 0:
			Current.set(key, maxi(0, Current.get(key) - penalty))
	EffectManager.buff_pop_effect(debuff_texture)

func clear_buff():
	clear_debuff_texture()
