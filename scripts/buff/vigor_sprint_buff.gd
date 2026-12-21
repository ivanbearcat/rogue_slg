extends Buff

var _move_granted: bool = false

func set_buff():
	var texture = load(buff_meta["buff_icon"])
	buff_texture = SceneManager.create_scene("buff_texture")
	buff_texture.texture = texture
	game_manager.buff_container.add_child(buff_texture)
	buff_texture.set_rich_tooltip(TooltipFormatter.format_buff(buff_meta))
	EventBus.subscribe("hp_changed", _on_hp_changed)

func _on_hp_changed(_new_hp: int) -> void:
	process_buff()

func process_buff():
	if Current.max_hp > 0 and float(Current.player_hp) / float(Current.max_hp) >= 0.8:
		if not _move_granted:
			Current.hero.hero_movement += 1
			_move_granted = true
	else:
		if _move_granted:
			Current.hero.hero_movement -= 1
			_move_granted = false

func save_state() -> Dictionary:
	return {"_move_granted": _move_granted}

func restore_state(state: Dictionary) -> void:
	## ⚠️ 必须恢复为快照值（有加成时为 true）：快照的 hero_movement 已含 +1，
	## 恢复为 false 会让下次 process_buff 对已含加成的移动力再叠 +1（防双叠）
	_move_granted = bool(state.get("_move_granted", false))

func clear_buff():
	EventBus.unsubscribe("hp_changed", _on_hp_changed)
	if _move_granted:
		Current.hero.hero_movement -= 1
		_move_granted = false

## 丢弃实例订阅回收（静默丢弃路径不走 clear_buff 的移动力回写）：
## 重置回合/读档重建与新局清空只解挂接，防孤儿实例跨回合/跨局响应
## hp_changed 双写移动力（hp 跨 80% 边界时新旧实例各扣一次）
func detach():
	EventBus.unsubscribe("hp_changed", _on_hp_changed)
