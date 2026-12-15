extends Buff

func set_buff():
	var texture = load(buff_meta["debuff_icon"])
	debuff_texture = SceneManager.create_scene("debuff_texture")
	debuff_texture.texture = texture
	game_manager.debuff_container.add_child(debuff_texture)
	debuff_texture.set_rich_tooltip(TooltipFormatter.format_debuff(buff_meta))

func process_buff():
	## 攻击削弱：按本次攻击的得分（气泡总分 once_total_score）扣 15%
	## 负向申报 → 红色 token 飞入气球扣减（与掉落惩罚同类演出；once_total_score
	## 在 do_post_attack_buff 之前写入，管线内读取即本次攻击值，空攻得 0 分不扣不申报）
	var sub_num = int(Current.once_total_score * 0.15)
	if sub_num > 0:
		Current.total_score -= sub_num
		BuffSystem.declare_score_contribution(-sub_num)

func clear_buff():
	clear_debuff_texture()
