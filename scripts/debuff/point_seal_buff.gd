extends Buff

func _init(meta: Dictionary = {}, game_manager_node: Node2D = null) -> void:
	super(meta, game_manager_node)

func set_buff():
	var texture = load(buff_meta["debuff_icon"])
	debuff_texture = SceneManager.create_scene("debuff_texture")
	debuff_texture.texture = texture
	game_manager.debuff_container.add_child(debuff_texture)
	debuff_texture.set_rich_tooltip(TooltipFormatter.format_debuff(buff_meta))
	var disabled_points = buff_meta.get("data", {}).get("disabled_points", [])
	var score_map := {
		1: "one_score",
		2: "two_score",
		3: "three_score",
		4: "four_score",
		5: "five_score",
		6: "six_score",
	}
	for point in disabled_points:
		## JSON 解析的数字为 float，score_map 键为 int，需归一化后匹配
		var point_int := int(point)
		if score_map.has(point_int):
			var key = score_map[point_int]
			data[key] = Current.get(key)
			Current.set(key, 0)

func process_buff():
	var disabled_points = buff_meta.get("data", {}).get("disabled_points", [])
	var score_map := {
		1: "one_score",
		2: "two_score",
		3: "three_score",
		4: "four_score",
		5: "five_score",
		6: "six_score",
	}
	for point in disabled_points:
		## JSON 解析的数字为 float，score_map 键为 int，需归一化后匹配
		var point_int := int(point)
		if score_map.has(point_int):
			var key = score_map[point_int]
			Current.set(key, 0)

func clear_buff():
	var disabled_points = buff_meta.get("data", {}).get("disabled_points", [])
	var score_map := {
		1: "one_score",
		2: "two_score",
		3: "three_score",
		4: "four_score",
		5: "five_score",
		6: "six_score",
	}
	for point in disabled_points:
		## JSON 解析的数字为 float，score_map 键为 int，需归一化后匹配
		var point_int := int(point)
		if score_map.has(point_int):
			var key = score_map[point_int]
			if data.has(key):
				Current.set(key, data[key])
				data.erase(key)
	clear_debuff_texture()

## ============================================================
## 封印期增量吸收（seal-absorb-guard，design D2）
## ============================================================
## 写入时守卫的记账并入侧（BuffSystem.absorb_base_* 命中本实例后调用）：
## 把 operate 语义的增量并入指定点数的记账值（data[基础分键]）——显示保持 0，
## clear_buff 时随记账归还；取整口径沿用 _modify_accounting（roundi/maxi(0)）。
## 返回 false = 目标不在本实例封印范围（防御兜底，检索层已保证命中）。
func absorb_point_operate(point: int, operate: String, value: float) -> bool:
	var point_int := int(point)
	var score_map := {
		1: "one_score",
		2: "two_score",
		3: "three_score",
		4: "four_score",
		5: "five_score",
		6: "six_score",
	}
	if not score_map.has(point_int):
		return false
	var key = score_map[point_int]
	data[key] = _modify_accounting(int(data.get(key, 0)), operate, value)
	return true
