extends Node
## 封印吸收守卫测试（seal-absorb-guard）
## 直接使用真实 autoload（Current/BuffSystem/EffectManager）+ mock game_manager（runner 装配）
##
## 覆盖：
##   1.1 封印态查询 is_point_sealed / is_type_sealed（ELITE/STAGE 检索、多封印取首条）
##   1.2 吸收入口 absorb_base_delta / absorb_type_delta（并入记账 / 未封印无触碰）
##   2.1-2.4 骰型倍率写入者接入（random/drop/kill/evolution，掷点守卫）
##   3.1-3.3 点数基础分写入者接入（random/drop/kill/evolution）+ dice_decay 负向
##   4.2 清除归还回归（吸收总量随 clear_buff 归还两处存储）
##   6.1 同边界掷点不穿透（pre_hero_turn 管线：ELITE 封印 → ALWAYS 掷点）

var _test_failed: bool = false
var _current_test: String = ""
var _assert_count: int = 0
var test_runner: Node2D = null
## 本用例注册的实例（after_each 回收）
var _registered: Array = []

## 骰型名数组（与写入者掷点池同源）
const DICE_TYPES := ["duizi", "shunzi", "tongse", "tongdui", "tongshun"]
## 点数 → 基础分键（与 point_seal_buff 记账键同源）
const SCORE_KEYS := {
	1: "one_score", 2: "two_score", 3: "three_score",
	4: "four_score", 5: "five_score", 6: "six_score",
}

func before_all() -> void:
	pass

func before_each() -> void:
	_test_failed = false
	_current_test = ""
	_assert_count = 0
	_registered = []
	if test_runner:
		test_runner.reset_current_to_defaults()

func after_each() -> void:
	## 回收本用例注册的实例（clear_buff 归还记账、回收图标）并清空管线
	for buff in _registered:
		if is_instance_valid(buff):
			buff.clear_buff()
	BuffSystem.clear_run_buffs()
	_registered = []

func after_all() -> void:
	pass

## ============================================================
## 装配助手
## ============================================================

## 按 id 从原始配置查找行（debuff.json / buff.json 真值源）
func _find_row(file_path: String, id_key: String, target_id: String) -> Dictionary:
	for row in Tools.load_json_file(file_path):
		if str(row.get(id_key, "")) == target_id:
			return row
	return {}

## 注册实例到 BuffSystem 管线并登记回收
func _register(row: Dictionary, res_key: String, timing: String, lifecycle: int) -> Buff:
	var buff = load(str(row[res_key])).new(row, get_node("/root/game_manager"))
	BuffSystem.set_buff(timing, buff, lifecycle)
	_registered.append(buff)
	return buff

## 基线装配：倍率表两档异值 + 显示值 + 基础分（真实表结构的最小化简）。
## 返回保存的原始状态供还原。
func _setup_baseline() -> Dictionary:
	var saved := {
		"dict": Current.dice_multiplier_dict.duplicate(true),
		"percents": [Current.duizi_percent, Current.shunzi_percent, Current.tongse_percent,
			Current.tongdui_percent, Current.tongshun_percent],
		"scores": [Current.one_score, Current.two_score, Current.three_score,
			Current.four_score, Current.five_score, Current.six_score],
	}
	Current.dice_multiplier_dict = {
		2: {"duizi": 4, "shunzi": 5, "tongse": 6, "tongdui": 7, "tongshun": 8},
		3: {"duizi": 14, "shunzi": 15, "tongse": 16, "tongdui": 17, "tongshun": 18},
	}
	Current.duizi_percent = 4
	Current.shunzi_percent = 5
	Current.tongse_percent = 6
	Current.tongdui_percent = 7
	Current.tongshun_percent = 8
	Current.one_score = 10
	Current.two_score = 10
	Current.three_score = 20
	Current.four_score = 10
	Current.five_score = 10
	Current.six_score = 10
	return saved

func _restore_baseline(saved: Dictionary) -> void:
	Current.dice_multiplier_dict = saved["dict"]
	var percents: Array = saved["percents"]
	Current.duizi_percent = int(percents[0])
	Current.shunzi_percent = int(percents[1])
	Current.tongse_percent = int(percents[2])
	Current.tongdui_percent = int(percents[3])
	Current.tongshun_percent = int(percents[4])
	var scores: Array = saved["scores"]
	Current.one_score = int(scores[0])
	Current.two_score = int(scores[1])
	Current.three_score = int(scores[2])
	Current.four_score = int(scores[3])
	Current.five_score = int(scores[4])
	Current.six_score = int(scores[5])

## 寻找使命中掷点序列成立的种子（闭包内按目标写入者的 RNG 消费次序模拟）。
## 用例在触发前 seed(返回值) 重放同一序列，实现确定性掷点。
func _find_roll_seed(check: Callable) -> int:
	for s in range(1, 4000):
		seed(s)
		if check.call():
			return s
	assert_true(false, "seed 扫描失败：未找到命中序列的种子")
	return -1

## 添加计入 decay 统计的模拟史莱姆（all_enemy_array 为计算 getter，
## 实体须挂在 mock gm 的 enemys 子节点下）
func _add_slime() -> void:
	get_node("/root/game_manager/enemys").add_child(Node.new())

## ============================================================
## Assert方法
## ============================================================

func assert_eq(actual, expected, message: String = "") -> void:
	_assert_count += 1
	if actual != expected:
		_test_failed = true
		print("    ASSERTION FAILED [%s]: %s" % [_current_test, message if message != "" else "Expected %s but got %s" % [expected, actual]])

func assert_true(value: bool, message: String = "") -> void:
	_assert_count += 1
	if not value:
		_test_failed = true
		print("    ASSERTION FAILED [%s]: %s" % [_current_test, message if message != "" else "Expected true"])

func assert_false(value: bool, message: String = "") -> void:
	_assert_count += 1
	if value:
		_test_failed = true
		print("    ASSERTION FAILED [%s]: %s" % [_current_test, message if message != "" else "Expected false"])

## ============================================================
## 测试方法
## ============================================================

## 1.1 is_type_sealed 查询：封印骰型命中、其余骰型/点数不误报、清除后为 false
func test_is_type_sealed_query() -> void:
	_current_test = "test_is_type_sealed_query"
	var row: Dictionary = _find_row("res://config/debuff.json", "debuff_id", "type_seal_tongshun")
	assert_false(row.is_empty(), "type_seal_tongshun 配置行存在")
	_setup_baseline()
	_register(row, "debuff_res", "pre_hero_turn", BuffSystem.buff_type.ELITE)
	assert_true(BuffSystem.is_type_sealed("tongshun"), "封印同顺后 is_type_sealed(tongshun) 为 true")
	for other in ["duizi", "shunzi", "tongse", "tongdui"]:
		assert_false(BuffSystem.is_type_sealed(other), "未封印骰型 %s 不误报" % other)
	for point in range(1, 7):
		assert_false(BuffSystem.is_point_sealed(point), "骰型封印不影响点数查询（点 %d）" % point)
	BuffSystem.remove_buff_instance(_registered[0])
	assert_false(BuffSystem.is_type_sealed("tongshun"), "清除后 is_type_sealed(tongshun) 为 false")

## 1.1 is_point_sealed 查询：封印点数命中、其余点数不误报、清除后为 false
func test_is_point_sealed_query() -> void:
	_current_test = "test_is_point_sealed_query"
	var row: Dictionary = _find_row("res://config/debuff.json", "debuff_id", "point_seal_3")
	assert_false(row.is_empty(), "point_seal_3 配置行存在")
	_setup_baseline()
	_register(row, "debuff_res", "pre_hero_turn", BuffSystem.buff_type.ELITE)
	assert_true(BuffSystem.is_point_sealed(3), "封印 3 点后 is_point_sealed(3) 为 true")
	for point in [1, 2, 4, 5, 6]:
		assert_false(BuffSystem.is_point_sealed(point), "未封印点数 %d 不误报" % point)
	BuffSystem.remove_buff_instance(_registered[0])
	assert_false(BuffSystem.is_point_sealed(3), "清除后 is_point_sealed(3) 为 false")

## 1.2 absorb_type_delta：封印态并入两处记账（显示记账值 + 倍率表记账整列逐档）；
## 未封印返回 false 且不触碰任何状态
func test_absorb_type_delta() -> void:
	_current_test = "test_absorb_type_delta"
	var row: Dictionary = _find_row("res://config/debuff.json", "debuff_id", "type_seal_tongshun")
	_setup_baseline()
	var seal: Buff = _register(row, "debuff_res", "pre_hero_turn", BuffSystem.buff_type.ELITE)
	## 封印生效后两处存储已归零
	assert_eq(Current.tongshun_percent, 0, "封印后同顺显示为 0")
	assert_eq(Current.dice_multiplier_dict[2]["tongshun"], 0, "封印后表[2]同顺为 0")
	## 未封印骰型：absorb 返回 false 且不写入
	assert_false(BuffSystem.absorb_type_delta("duizi", 6), "未封印骰型 absorb 返回 false")
	assert_eq(Current.duizi_percent, 4, "未封印 absorb 不触碰显示（duizi 保持基线 4）")
	## 封印骰型：absorb 并入记账并返回 true
	assert_true(BuffSystem.absorb_type_delta("tongshun", 6), "封印同顺 absorb_type_delta(+6) 返回 true")
	assert_eq(Current.tongshun_percent, 0, "显示保持 0（穿透窗口消除）")
	assert_eq(Current.dice_multiplier_dict[2]["tongshun"], 0, "表[2]同顺保持 0")
	assert_eq(Current.dice_multiplier_dict[3]["tongshun"], 0, "表[3]同顺保持 0")
	assert_eq(int(seal.data["tongshun_percent"]), 8 + 6, "封印显示记账 = 原值 8 + 吸收 6")
	assert_eq(int(seal.data["mult_tongshun"][2]), 8 + 6, "记账表[2] = 原值 8 + 吸收 6")
	assert_eq(int(seal.data["mult_tongshun"][3]), 18 + 6, "记账表[3] = 原值 18 + 吸收 6（逐档）")

## 1.2 absorb_base_delta：封印态并入点数记账；未封印返回 false
func test_absorb_base_delta() -> void:
	_current_test = "test_absorb_base_delta"
	var row: Dictionary = _find_row("res://config/debuff.json", "debuff_id", "point_seal_3")
	_setup_baseline()
	var seal: Buff = _register(row, "debuff_res", "pre_hero_turn", BuffSystem.buff_type.ELITE)
	assert_eq(Current.three_score, 0, "封印后 3 点显示为 0")
	assert_false(BuffSystem.absorb_base_delta(2, 5), "未封印点数 absorb 返回 false")
	assert_eq(Current.two_score, 10, "未封印 absorb 不触碰显示")
	assert_true(BuffSystem.absorb_base_delta(3, 5), "封印 3 点 absorb_base_delta(+5) 返回 true")
	assert_eq(Current.three_score, 0, "显示保持 0")
	assert_eq(int(seal.data["three_score"]), 20 + 5, "记账 = 原值 20 + 吸收 5")
	## 多封印并存：告警取首条（第二条实例的记账不并入）
	var seal2: Buff = _register(row, "debuff_res", "pre_hero_turn", BuffSystem.buff_type.STAGE)
	assert_true(BuffSystem.absorb_base_delta(3, 1), "多封印并存仍吸收")
	assert_eq(int(seal.data["three_score"]), 20 + 5 + 1, "记账并入首条实例（20+5+1=26）")
	assert_eq(int(seal2.data["three_score"]), 0, "第二条实例记账未被并入")

## 2.1 random_type_boost：未封印原路径不变；封印生效时掷点被吸收（显示/表不动）
func test_random_type_boost_guard() -> void:
	_current_test = "test_random_type_boost_guard"
	var saved: Dictionary = _setup_baseline()
	var boost_row: Dictionary = _find_row("res://config/buff.json", "buff_id", "random_type_boost")
	var boost: Buff = _register(boost_row, "buff_res", "pre_hero_turn", BuffSystem.buff_type.ALWAYS)
	## —— 未封印：原路径行为与现版一致（显示 +6、表整列同步 +6）——
	var roll_seed: int = _find_roll_seed(func():
		return randf() < 0.3 and randi_range(0, 4) == 4)
	seed(roll_seed)
	boost.process_buff()
	assert_eq(Current.tongshun_percent, 8 + 6, "未封印掷中同顺：显示 +6")
	assert_eq(Current.dice_multiplier_dict[2]["tongshun"], 8 + 6, "未封印：表[2]同步 +6")
	assert_eq(Current.dice_multiplier_dict[3]["tongshun"], 18 + 6, "未封印：表[3]同步 +6")
	## —— 封印生效：掷点吸收（显示/表保持 0、记账入账）——
	_setup_baseline()
	var seal_row: Dictionary = _find_row("res://config/debuff.json", "debuff_id", "type_seal_tongshun")
	var seal: Buff = _register(seal_row, "debuff_res", "pre_hero_turn", BuffSystem.buff_type.ELITE)
	seed(roll_seed)
	boost.process_buff()
	assert_eq(Current.tongshun_percent, 0, "封印生效：显示保持 0")
	assert_eq(Current.dice_multiplier_dict[2]["tongshun"], 0, "封印生效：表[2]保持 0")
	assert_eq(Current.dice_multiplier_dict[3]["tongshun"], 0, "封印生效：表[3]保持 0")
	assert_eq(int(seal.data["tongshun_percent"]), 8 + 6, "封印记账 +6")
	_restore_baseline(saved)

## 2.2 drop_type_boost：掉落触发路径不变，写入分支同口径吸收
func test_drop_type_boost_guard() -> void:
	_current_test = "test_drop_type_boost_guard"
	var saved: Dictionary = _setup_baseline()
	var boost_row: Dictionary = _find_row("res://config/buff.json", "buff_id", "drop_type_boost")
	var boost: Buff = _register(boost_row, "buff_res", "pre_hero_turn", BuffSystem.buff_type.ALWAYS)
	Current.dropped_dice_count = 1
	var roll_seed: int = _find_roll_seed(func():
		return randi_range(0, 4) == 4)
	seed(roll_seed)
	boost.process_buff()
	assert_eq(Current.tongshun_percent, 8 + 6, "未封印掷中同顺：显示 +6")
	_setup_baseline()
	var seal_row: Dictionary = _find_row("res://config/debuff.json", "debuff_id", "type_seal_tongshun")
	var seal: Buff = _register(seal_row, "debuff_res", "pre_hero_turn", BuffSystem.buff_type.ELITE)
	Current.dropped_dice_count = 1
	seed(roll_seed)
	boost.process_buff()
	assert_eq(Current.tongshun_percent, 0, "封印生效：显示保持 0")
	assert_eq(Current.dice_multiplier_dict[2]["tongshun"], 0, "封印生效：表[2]保持 0")
	assert_eq(int(seal.data["tongshun_percent"]), 8 + 6, "封印记账 +6")
	_restore_baseline(saved)

## 2.3 kill_score_empower：击杀触发路径不变，写入分支同口径吸收
func test_kill_score_empower_guard() -> void:
	_current_test = "test_kill_score_empower_guard"
	var saved: Dictionary = _setup_baseline()
	var boost_row: Dictionary = _find_row("res://config/buff.json", "buff_id", "kill_score_empower")
	var boost: Buff = _register(boost_row, "buff_res", "post_attack", BuffSystem.buff_type.ALWAYS)
	Current.pattern_kill_sum = 1
	var roll_seed: int = _find_roll_seed(func():
		return randi_range(0, 4) == 4)
	seed(roll_seed)
	boost.process_buff()
	assert_eq(Current.tongshun_percent, 8 + 3, "未封印掷中同顺：显示 +3")
	_setup_baseline()
	var seal_row: Dictionary = _find_row("res://config/debuff.json", "debuff_id", "type_seal_tongshun")
	var seal: Buff = _register(seal_row, "debuff_res", "pre_hero_turn", BuffSystem.buff_type.ELITE)
	Current.pattern_kill_sum = 1
	seed(roll_seed)
	boost.process_buff()
	assert_eq(Current.tongshun_percent, 0, "封印生效：显示保持 0")
	assert_eq(Current.dice_multiplier_dict[2]["tongshun"], 0, "封印生效：表[2]保持 0")
	assert_eq(int(seal.data["tongshun_percent"]), 8 + 3, "封印记账 +3")
	_restore_baseline(saved)

## 2.4 + 3.2 evolution_overlord：进化系≥4 时点数掷点与倍率掷点同口径吸收
func test_evolution_overlord_guard() -> void:
	_current_test = "test_evolution_overlord_guard"
	var saved: Dictionary = _setup_baseline()
	## 补足进化系 4 件（空壳实例，family=evolution 使掷点生效）
	for i in 4:
		_register_base_buff()
	var overlord_row: Dictionary = _find_row("res://config/buff.json", "buff_id", "evolution_overlord")
	var overlord: Buff = _register(overlord_row, "buff_res", "pre_hero_turn", BuffSystem.buff_type.ALWAYS)
	## —— 未封印：点数 +1、倍率 +1% 原路径 ——
	var roll_seed: int = _find_roll_seed(func():
		var a := randi_range(1, 6)
		var b := randi_range(0, 4)
		return a == 3 and b == 4)
	seed(roll_seed)
	overlord.process_buff()
	assert_eq(Current.three_score, 20 + 1, "未封印掷中 3 点：基础分 +1")
	assert_eq(Current.tongshun_percent, 8 + 1, "未封印掷中同顺：显示 +1")
	## —— 封印（3 点 + 同顺双封）：两点掷点均被吸收 ——
	_setup_baseline()
	var point_row: Dictionary = _find_row("res://config/debuff.json", "debuff_id", "point_seal_3")
	var type_row: Dictionary = _find_row("res://config/debuff.json", "debuff_id", "type_seal_tongshun")
	var point_seal: Buff = _register(point_row, "debuff_res", "pre_hero_turn", BuffSystem.buff_type.ELITE)
	var type_seal: Buff = _register(type_row, "debuff_res", "pre_hero_turn", BuffSystem.buff_type.ELITE)
	seed(roll_seed)
	overlord.process_buff()
	assert_eq(Current.three_score, 0, "封印生效：3 点显示保持 0")
	assert_eq(Current.tongshun_percent, 0, "封印生效：同顺显示保持 0")
	assert_eq(Current.dice_multiplier_dict[2]["tongshun"], 0, "封印生效：表[2]保持 0")
	assert_eq(int(point_seal.data["three_score"]), 20 + 1, "点数封印记账 +1")
	assert_eq(int(type_seal.data["tongshun_percent"]), 8 + 1, "骰型封印显示记账 +1")
	assert_eq(int(type_seal.data["mult_tongshun"][3]), 18 + 1, "骰型封印记账表[3] +1")
	_restore_baseline(saved)

## 注册空壳 buff（family=evolution 补件用；基类 set_buff 为空操作）
func _register_base_buff() -> Buff:
	var buff = load("res://scripts/buff/buff.gd").new({"family": "evolution"}, get_node("/root/game_manager"))
	BuffSystem.set_buff("pre_hero_turn", buff, BuffSystem.buff_type.ALWAYS)
	_registered.append(buff)
	return buff

## 3.1 random_base_boost / drop_base_boost / kill_base_boost：封印点数掷点吸收、
## 未封印原路径不变
func test_point_boost_writers_guard() -> void:
	_current_test = "test_point_boost_writers_guard"
	var saved: Dictionary = _setup_baseline()
	## —— 未封印基线：三个写入者各自掷中 3 点时显示 +delta ——
	var random_row: Dictionary = _find_row("res://config/buff.json", "buff_id", "random_base_boost")
	var drop_row: Dictionary = _find_row("res://config/buff.json", "buff_id", "drop_base_boost")
	var kill_row: Dictionary = _find_row("res://config/buff.json", "buff_id", "kill_base_boost")
	var random_boost: Buff = _register(random_row, "buff_res", "pre_hero_turn", BuffSystem.buff_type.ALWAYS)
	var drop_boost: Buff = _register(drop_row, "buff_res", "pre_hero_turn", BuffSystem.buff_type.ALWAYS)
	var kill_boost: Buff = _register(kill_row, "buff_res", "pre_hero_turn", BuffSystem.buff_type.ALWAYS)
	var roll_seed: int = _find_roll_seed(func():
		return randf() < 0.3 and randi_range(1, 6) == 3)
	## drop/kill 写入者无 30% 门（裸 randi_range(1,6) 单掷），种子单独扫描
	var plain_seed: int = _find_roll_seed(func():
		return randi_range(1, 6) == 3)
	seed(roll_seed)
	random_boost.process_buff()
	assert_eq(Current.three_score, 20 + 2, "random_base_boost 未封印：3 点 +2")
	Current.dropped_dice_count = 1
	seed(plain_seed)
	drop_boost.process_buff()
	assert_eq(Current.three_score, 20 + 2 + 2, "drop_base_boost 未封印：3 点 +2")
	Current.pattern_kill_sum = 1
	seed(plain_seed)
	kill_boost.process_buff()
	assert_eq(Current.three_score, 20 + 2 + 2 + 1, "kill_base_boost 未封印：3 点 +1")
	## —— 封印 3 点：三点掷点均被吸收 ——
	_setup_baseline()
	var seal_row: Dictionary = _find_row("res://config/debuff.json", "debuff_id", "point_seal_3")
	var seal: Buff = _register(seal_row, "debuff_res", "pre_hero_turn", BuffSystem.buff_type.ELITE)
	seed(roll_seed)
	random_boost.process_buff()
	Current.dropped_dice_count = 1
	seed(plain_seed)
	drop_boost.process_buff()
	Current.pattern_kill_sum = 1
	seed(plain_seed)
	kill_boost.process_buff()
	assert_eq(Current.three_score, 0, "封印生效：3 点显示保持 0")
	assert_eq(int(seal.data["three_score"]), 20 + 2 + 2 + 1, "记账 = 20 + 2 + 2 + 1")
	_restore_baseline(saved)

## 3.3 dice_decay：负向全点数写入——封印点数记账递减、显示保持 0；未封印行为不变
func test_dice_decay_guard() -> void:
	_current_test = "test_dice_decay_guard"
	var saved: Dictionary = _setup_baseline()
	var decay_row: Dictionary = _find_row("res://config/debuff.json", "debuff_id", "dice_decay")
	var decay: Buff = _register(decay_row, "debuff_res", "pre_hero_turn", BuffSystem.buff_type.STAGE)
	for i in 3:
		_add_slime()
	## —— 未封印：全点数 -penalty（显示口径）——
	decay.process_buff()
	assert_eq(Current.one_score, 10 - 1, "未封印 decay：1 点 -1")
	assert_eq(Current.three_score, 20 - 1, "未封印 decay：3 点 -1")
	## —— 封印 3 点：3 点吸收负向（记账递减、显示保持 0），其余点数照常 ——
	_setup_baseline()
	var seal_row: Dictionary = _find_row("res://config/debuff.json", "debuff_id", "point_seal_3")
	var seal: Buff = _register(seal_row, "debuff_res", "pre_hero_turn", BuffSystem.buff_type.ELITE)
	decay.process_buff()
	assert_eq(Current.three_score, 0, "封印生效：3 点显示保持 0")
	assert_eq(int(seal.data["three_score"]), 20 - 1, "封印记账递减（20-1=19）")
	assert_eq(Current.one_score, 10 - 1, "未封印点数照常 decay")
	assert_eq(Current.six_score, 10 - 1, "未封印点数照常 decay（6 点）")

## 4.2 清除归还回归：封印期间注入多次吸收，清除后两处 = 原值 + 吸收总量
func test_clear_restore_after_absorb() -> void:
	_current_test = "test_clear_restore_after_absorb"
	var saved: Dictionary = _setup_baseline()
	var type_row: Dictionary = _find_row("res://config/debuff.json", "debuff_id", "type_seal_tongshun")
	var point_row: Dictionary = _find_row("res://config/debuff.json", "debuff_id", "point_seal_3")
	var type_seal: Buff = _register(type_row, "debuff_res", "pre_hero_turn", BuffSystem.buff_type.ELITE)
	var point_seal: Buff = _register(point_row, "debuff_res", "pre_hero_turn", BuffSystem.buff_type.ELITE)
	## 封印期间注入多次吸收（显示记账与整列逐档）
	assert_true(BuffSystem.absorb_type_delta("tongshun", 6), "第 1 次骰型吸收")
	assert_true(BuffSystem.absorb_type_delta("tongshun", 2), "第 2 次骰型吸收")
	assert_true(BuffSystem.absorb_base_delta(3, 5), "第 1 次点数吸收")
	assert_true(BuffSystem.absorb_base_delta(3, -1), "第 2 次点数吸收（负向）")
	## 清除归还：显示值与倍率表整列恢复为记账值（原值 + 吸收总量）
	type_seal.clear_buff()
	assert_eq(Current.tongshun_percent, 8 + 6 + 2, "清除后同顺显示 = 8+6+2")
	assert_eq(Current.dice_multiplier_dict[2]["tongshun"], 8 + 6 + 2, "清除后表[2]同顺 = 8+6+2")
	assert_eq(Current.dice_multiplier_dict[3]["tongshun"], 18 + 6 + 2, "清除后表[3]同顺 = 18+6+2")
	point_seal.clear_buff()
	assert_eq(Current.three_score, 20 + 5 - 1, "清除后 3 点 = 20+5-1")

## 6.1 同边界掷点不穿透：pre_hero_turn 管线 ELITE 封印先执行、ALWAYS 掷点后执行，
## 掷中同顺 +6% 不再穿透（显示/表保持 0、增量并入封印记账）
func test_boundary_no_pierce() -> void:
	_current_test = "test_boundary_no_pierce"
	_setup_baseline()
	var seal_row: Dictionary = _find_row("res://config/debuff.json", "debuff_id", "type_seal_tongshun")
	var boost_row: Dictionary = _find_row("res://config/buff.json", "buff_id", "random_type_boost")
	_register(seal_row, "debuff_res", "pre_hero_turn", BuffSystem.buff_type.ELITE)
	var boost: Buff = _register(boost_row, "buff_res", "pre_hero_turn", BuffSystem.buff_type.ALWAYS)
	var roll_seed: int = _find_roll_seed(func():
		return randf() < 0.3 and randi_range(0, 4) == 4)
	seed(roll_seed)
	await BuffSystem.do_buff("pre_hero_turn")
	var seal: Buff = BuffSystem.get_buff_instance("type_seal_tongshun")
	assert_true(seal != null, "同边界管线内封印实例存在")
	assert_eq(Current.tongshun_percent, 0, "同边界掷中同顺：显示保持 0%（不穿透）")
	assert_eq(Current.dice_multiplier_dict[2]["tongshun"], 0, "同边界掷中同顺：表[2]保持 0")
	assert_eq(Current.dice_multiplier_dict[3]["tongshun"], 0, "同边界掷中同顺：表[3]保持 0")
	assert_eq(int(seal.data["tongshun_percent"]), 8 + 6, "同边界掷点 +6 并入封印记账")
	assert_eq(int(seal.data["mult_tongshun"][2]), 8 + 6, "同边界掷点并入记账表[2]")
	assert_eq(int(seal.data["mult_tongshun"][3]), 18 + 6, "同边界掷点并入记账表[3]")
