extends Buff

func set_buff():
	var texture = load(buff_meta["debuff_icon"])
	debuff_texture = SceneManager.create_scene("debuff_texture")
	debuff_texture.texture = texture
	game_manager.debuff_container.add_child(debuff_texture)
	debuff_texture.set_rich_tooltip(TooltipFormatter.format_debuff(buff_meta))

func process_buff():
	## b1 快照收口：位移执行期间登记 buff 锁（"buff" 命名惯例，wait_for_buff_finish
	## 轮询等待），防止回合边界快照拍到史莱姆移动中途态
	Current.public_lock_array.append("slime_migration_buff")
	await game_manager.slime_move_ai()
	Current.public_lock_array.erase("slime_migration_buff")

func clear_buff():
	clear_debuff_texture()
