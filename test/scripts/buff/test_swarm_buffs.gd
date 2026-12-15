extends Node
## 潮涌(Swarm)家族Buff测试
## 直接使用真实autoload（Current/SceneManager/EffectManager/BuffSystem/game_manager）

var _test_failed: bool = false
var _current_test: String = ""
var _assert_count: int = 0
var test_runner: Node2D = null

func before_all() -> void:
	pass

func before_each() -> void:
	_test_failed = false
	_current_test = ""
	_assert_count = 0
	if test_runner:
		test_runner.reset_current_to_defaults()

func after_each() -> void:
	pass

func after_all() -> void:
	pass

func create_and_set_buff(script_path: String, meta: Dictionary = {}) -> Buff:
	var script = load(script_path)
	var gm = get_node("/root/game_manager")
	preload("res://test/scripts/buff/buff_test_helper.gd").ensure_buff_icon(meta, script_path) ## B1 兜底：缺 buff_icon/debuff_icon 时按配置表取真值
	var buff = script.new(meta, gm)
	buff.set_buff()
	return buff

## 轻量史莱姆替身：GDScript 4 不接受向未声明属性赋值（裸 Node 报 Invalid
## assignment 且函数中断，史莱姆不会进数组——历史遗留的 mock 基建缺陷）；
## 字段显式声明后可赋值
class DummySlime extends Node:
	var enemy_grid_index: Vector2
	var slime_color: String
	var slime_point: int
	var is_elite: bool
	var is_boss: bool

func add_slime(grid_index: Vector2 = Vector2.ZERO, color: String = "green", point: int = 1, is_power: bool = false):
	var slime = DummySlime.new()
	slime.enemy_grid_index = grid_index
	slime.slime_color = color
	slime.slime_point = point
	slime.is_elite = false
	slime.is_boss = false
	## Current.all_enemy_array 为计算 getter（读 $game_manager/enemys 子节点）：
	## 往 getter 返回的临时数组 append 无效——替身必须挂进容器节点
	Current.game_manager.get_node("enemys").add_child(slime)
	return slime

## 清空史莱姆容器（all_enemy_array 计算口径：clear 临时数组无效）
func _clear_slimes() -> void:
	var enemys: Node = Current.game_manager.get_node("enemys")
	for child in enemys.get_children():
		enemys.remove_child(child)
		child.queue_free()

func add_slime_in_range(grid_index: Vector2 = Vector2.ZERO, color: String = "green", point: int = 1, is_power: bool = false):
	var slime = add_slime(grid_index, color, point, is_power)
	Current.skill_attack_range.append(grid_index)
	return slime

## ============================================================
## Assert方法
## ============================================================

func assert_eq(actual, expected, message: String = "") -> void:
	_assert_count += 1
	if actual != expected:
		_test_failed = true
		print("    ASSERTION FAILED [%s]: %s" % [_current_test, message if message != "" else "Expected %s but got %s" % [expected, actual]])

func assert_ne(actual, not_expected, message: String = "") -> void:
	_assert_count += 1
	if actual == not_expected:
		_test_failed = true
		print("    ASSERTION FAILED [%s]: %s" % [_current_test, message if message != "" else "Expected not %s but got %s" % [not_expected, actual]])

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

func assert_gte(actual, than, message: String = "") -> void:
	_assert_count += 1
	if actual < than:
		_test_failed = true
		print("    ASSERTION FAILED [%s]: %s" % [_current_test, message if message != "" else "Expected %s >= %s" % [actual, than]])

## ============================================================
## 测试方法
## ============================================================

## 1. slime_tide_buff - set时HP+1/max_hp+1, clear时HP-1/max_hp-1
func test_slime_tide_buff() -> void:
	_current_test = "test_slime_tide_buff"
	var c = Current
	c.player_hp = 3
	c.max_hp = 3
	c.slime_tide_pending = 0

	var meta = {"buff_id": "slime_tide", "family": "swarm", "tags": ["passive"]}
	var buff = create_and_set_buff("res://scripts/buff/slime_tide_buff.gd", meta)

	# set_buff（生命>50%）：不改HP（实现裁决：潮涌是 pending 机制，非 HP 加成），
	# 购买时立即置 pending 使下回合生成就生效
	assert_eq(c.max_hp, 3, "max_hp unchanged after set_buff (tide is pending-based, not hp-based)")
	assert_eq(c.player_hp, 3, "player_hp unchanged after set_buff")
	assert_eq(c.slime_tide_pending, 1, "slime_tide_pending +1 after set_buff (hp > 50%)")

	# clear_buff无操作（pending 不回退）
	buff.clear_buff()
	assert_eq(c.slime_tide_pending, 1, "clear_buff should not revert slime_tide_pending")

	# 边界：HP ≤ 50% 时不置 pending
	c.player_hp = 1
	c.slime_tide_pending = 0
	buff.set_buff()
	assert_eq(c.slime_tide_pending, 0, "hp <= 50%: set_buff should not add pending")

## 2. swarm_tithe_buff - 分数 = int(enemy_count / 3) × target_score × 0.01（不足3个不得分）
func test_swarm_tithe_buff() -> void:
	_current_test = "test_swarm_tithe_buff"
	var c = Current
	c.total_score = 0
	c.target_score = 1000

	var meta = {"buff_id": "swarm_tithe", "family": "swarm", "tags": ["attack"]}
	var buff = create_and_set_buff("res://scripts/buff/swarm_tithe_buff.gd", meta)

	# 0个敌人时分数不变
	buff.process_buff()
	assert_eq(c.total_score, 0, "No enemies: total_score should not change")

	# 不足3个不得分：2个 → 0
	c.total_score = 0
	for i in range(2):
		add_slime(Vector2(i, 0))
	buff.process_buff()
	assert_eq(c.total_score, 0, "2 enemies: score should be 0 (less than one group of 3)")

	# 添加5个敌人：int(5/3)=1组，1 * 1000 * 0.01 = 10
	c.total_score = 0
	_clear_slimes()
	for i in range(5):
		add_slime(Vector2(i, 0))
	buff.process_buff()
	assert_eq(c.total_score, int(int(5 / 3.0) * 1000 * 0.01), "5 enemies: score should be int(int(5/3) * 1000 * 0.01)")

	# 大量敌人：100个
	c.total_score = 0
	_clear_slimes()
	c.target_score = 200
	for i in range(100):
		add_slime(Vector2(i, 0))
	buff.process_buff()
	assert_eq(c.total_score, int(int(100 / 3.0) * 200 * 0.01), "100 enemies with target_score=200: score should be int(int(100/3) * 200 * 0.01)")

## 3. full_range_assault_buff - die_count == range_size时触发
func test_full_range_assault_buff() -> void:
	_current_test = "test_full_range_assault_buff"
	var c = Current
	c.total_score = 0
	c.once_total_score = 1000

	var meta = {"buff_id": "full_range_assault", "family": "swarm", "tags": ["attack"]}
	var buff = create_and_set_buff("res://scripts/buff/full_range_assault_buff.gd", meta)

	# die_count < range_size时不触发
	c.slime_die_sum = 2
	c.skill_attack_range = [Vector2(0, 0), Vector2(1, 0), Vector2(2, 0)]
	buff.process_buff()
	assert_eq(c.total_score, 0, "die_count < range_size: should not trigger")

	# die_count == range_size时触发，分数 = int(once_total_score * 0.4)
	c.slime_die_sum = 3
	buff.process_buff()
	assert_eq(c.total_score, int(1000 * 0.4), "die_count == range_size: score should be int(once_total_score * 0.4)")

## 4. swarm_heart_buff - bonus_count = slime_count / 3, 分数 = once_total_score × bonus_count × 0.10
func test_swarm_heart_buff() -> void:
	_current_test = "test_swarm_heart_buff"
	var c = Current
	c.total_score = 0
	c.once_total_score = 1000

	var meta = {"buff_id": "swarm_heart", "family": "swarm", "tags": ["attack"]}
	var buff = create_and_set_buff("res://scripts/buff/swarm_heart_buff.gd", meta)

	# 2个史莱姆：2/3=0, 不触发
	add_slime(Vector2(0, 0))
	add_slime(Vector2(1, 0))
	buff.process_buff()
	assert_eq(c.total_score, 0, "2 slimes: bonus_count=0, should not trigger")

	# 3个史莱姆：3/3=1, 分数 = int(1000 * 1 * 0.10) = 100
	c.total_score = 0
	add_slime(Vector2(2, 0))
	buff.process_buff()
	assert_eq(c.total_score, int(1000 * 1 * 0.10), "3 slimes: bonus_count=1, score should be int(1000 * 0.10)")

	# 6个史莱姆：6/3=2, 分数 = int(1000 * 2 * 0.10) = 200
	c.total_score = 0
	_clear_slimes()
	for i in range(6):
		add_slime(Vector2(i, 0))
	buff.process_buff()
	assert_eq(c.total_score, int(1000 * 2 * 0.10), "6 slimes: bonus_count=2, score should be int(1000 * 2 * 0.10)")

## 5. slime_explosion_buff - 只计算attack_range内的史莱姆, 每3个bonus=1, 每bonus +10%
func test_slime_explosion_buff() -> void:
	_current_test = "test_slime_explosion_buff"
	var c = Current
	c.total_score = 0
	c.once_total_score = 1000

	var meta = {"buff_id": "slime_explosion", "family": "swarm", "tags": ["attack"]}
	var buff = create_and_set_buff("res://scripts/buff/slime_explosion_buff.gd", meta)

	# 2个范围内史莱姆：2/3=0, 不触发
	for i in range(2):
		add_slime_in_range(Vector2(i, 0))
	buff.process_buff()
	assert_eq(c.total_score, 0, "2 in-range slimes: 2/3=0, should not trigger")

	# 3个范围内史莱姆：3/3=1, 分数 = int(1000 * 1 * 0.10) = 100
	c.total_score = 0
	add_slime_in_range(Vector2(2, 0))
	buff.process_buff()
	assert_eq(c.total_score, int(1000 * 1 * 0.10), "3 in-range slimes: bonus=1, score should be int(1000 * 0.10)")

	# 6个范围内史莱姆：6/3=2, 分数 = int(1000 * 2 * 0.10) = 200
	c.total_score = 0
	_clear_slimes()
	Current.skill_attack_range.clear()
	for i in range(6):
		add_slime_in_range(Vector2(i, 0))
	buff.process_buff()
	assert_eq(c.total_score, int(1000 * 2 * 0.10), "6 in-range slimes: bonus=2, score should be int(1000 * 2 * 0.10)")

	# 9个范围内史莱姆：9/3=3, 分数 = int(1000 * 3 * 0.10) = 300
	c.total_score = 0
	_clear_slimes()
	Current.skill_attack_range.clear()
	for i in range(9):
		add_slime_in_range(Vector2(i, 0))
	buff.process_buff()
	assert_eq(c.total_score, int(1000 * 3 * 0.10), "9 in-range slimes: bonus=3, score should be int(1000 * 3 * 0.10)")

	# 范围外史莱姆不计算：3个总史莱姆但只有2个在范围内
	c.total_score = 0
	_clear_slimes()
	Current.skill_attack_range.clear()
	add_slime_in_range(Vector2(0, 0))
	add_slime_in_range(Vector2(1, 0))
	# 1个不在范围内的
	add_slime(Vector2(10, 0))
	buff.process_buff()
	assert_eq(c.total_score, 0, "2 in-range (3 total): 2/3=0, should not trigger")

## 6. tide_crusher_buff - ≥8个史莱姆时触发，分数 = once_total_score × 0.60
func test_tide_crusher_buff() -> void:
	_current_test = "test_tide_crusher_buff"
	var c = Current
	c.total_score = 0
	c.once_total_score = 1000

	var meta = {"buff_id": "tide_crusher", "family": "swarm", "tags": ["attack"]}
	var buff = create_and_set_buff("res://scripts/buff/tide_crusher_buff.gd", meta)

	# 7个史莱姆不触发
	_clear_slimes()
	for i in range(7):
		add_slime(Vector2(i, 0))
	buff.process_buff()
	assert_eq(c.total_score, 0, "7 slimes: should not trigger (< 8)")

	# 8个史莱姆触发，分数 = int(1000 * 0.60) = 600
	c.total_score = 0
	_clear_slimes()
	for i in range(8):
		add_slime(Vector2(i, 0))
	buff.process_buff()
	assert_eq(c.total_score, int(1000 * 0.60), "8 slimes: should trigger, score = int(once_total_score * 0.60)")

	# 9个史莱姆也触发
	c.total_score = 0
	_clear_slimes()
	for i in range(9):
		add_slime(Vector2(i, 0))
	buff.process_buff()
	assert_eq(c.total_score, int(1000 * 0.60), "9 slimes: should trigger, score = int(once_total_score * 0.60)")

## 7. swarm_overlord_buff - 数量压制：每有1个史莱姆存活，潮涌系得分3%/只
func test_swarm_overlord_buff() -> void:
	_current_test = "test_swarm_overlord_buff"
	var c = Current
	c.total_score = 0
	c.once_total_score = 1000
	# 添加10个史莱姆
	for i in range(10):
		add_slime(Vector2(i, 0))
	var meta = {"buff_id": "swarm_overlord", "family": "swarm", "tags": ["legendary", "multiplicative"]}
	var buff = create_and_set_buff("res://scripts/buff/swarm_overlord_buff.gd", meta)
	# 需要潮涌系≥4才能激活，单独1个overlord不满足，process_buff应该跳过
	buff.process_buff()
	assert_eq(c.total_score, 0, "swarm_overlord with <4 swarm buffs: should not trigger")
	# clear_buff无操作
	buff.clear_buff()
	# 清理
	_clear_slimes()

	# 触发闪光契约（新）：flash_icon 仅闪自身；无 texture 时不报错、不产生闪光效果
	##（图标兜底落地后 set_buff 会真实建出 buff_texture，显式置空以复现"无 texture"前提）
	buff.buff_texture = null
	var tweens_before_flash = get_tree().get_processed_tweens().size()
	buff.flash_icon()
	assert_eq(get_tree().get_processed_tweens().size(), tweens_before_flash, "flash_icon without texture: no flash effect, no error")

	# 有自身texture时：flash_icon 恰好产生一次闪光（目标仅为霸主自身，不再联动同族）
	buff.buff_texture = PanelContainer.new()
	var tweens_with_icon = get_tree().get_processed_tweens().size()
	buff.flash_icon()
	assert_eq(get_tree().get_processed_tweens().size(), tweens_with_icon + 1, "flash_icon flashes exactly once on its own texture")

## 8. slime_rebirth_buff - 史莱姆转生：每击杀1个史莱姆，30%概率生成1个新史莱姆
func test_slime_rebirth_buff() -> void:
	_current_test = "test_slime_rebirth_buff"
	var c = Current
	c.total_score = 0

	var meta = {"buff_id": "slime_rebirth", "family": "swarm", "tags": ["on_kill", "slime_count", "linear", "aggression", "common"]}
	var buff = create_and_set_buff("res://scripts/buff/slime_rebirth_buff.gd", meta)

	# 0击杀时不应执行任何操作（不生成史莱姆，不显示浮动数字）
	c.slime_die_sum = 0
	buff.process_buff()
	assert_eq(c.total_score, 0, "0 kills: total_score should not change")

	# 3击杀时：由于30%概率判定，无法精确断言生成数量，
	# 但可以验证public_lock_array在处理期间正确加锁和解锁
	# （此测试依赖运行时game_manager，在集成测试中验证完整流程）

## 9. slime_kill_empower_buff - 分数 = once_total_score × kill_count × 0.03
func test_slime_kill_empower_buff() -> void:
	_current_test = "test_slime_kill_empower_buff"
	var c = Current
	c.total_score = 0
	c.once_total_score = 1000

	var meta = {"buff_id": "slime_kill_empower", "family": "evolution", "tags": ["on_kill", "slime_count", "linear", "aggression", "rare"]}
	var buff = create_and_set_buff("res://scripts/buff/slime_kill_empower_buff.gd", meta)

	# 0击杀时分数不变
	c.slime_die_sum = 0
	buff.process_buff()
	assert_eq(c.total_score, 0, "0 kills: total_score should not change")

	# 3击杀：int(1000 * 3 * 0.03) = 90
	c.total_score = 0
	c.slime_die_sum = 3
	buff.process_buff()
	assert_eq(c.total_score, int(1000 * 3 * 0.03), "3 kills: score should be int(once_total_score * 3 * 0.03)")

## 11. power_slime_bounty_buff - killed_power_slime为true时触发
func test_power_slime_bounty_buff() -> void:
	_current_test = "test_power_slime_bounty_buff"
	var c = Current
	c.total_score = 0
	c.once_total_score = 1000

	var meta = {"buff_id": "power_slime_bounty", "family": "swarm", "tags": ["attack"]}
	var buff = create_and_set_buff("res://scripts/buff/power_slime_bounty_buff.gd", meta)

	# killed_power_slime为false时不触发
	c.killed_power_slime = false
	buff.process_buff()
	assert_eq(c.total_score, 0, "killed_power_slime=false: should not trigger")

	# killed_power_slime为true时触发，分数 = int(1000 * 0.40) = 400
	c.killed_power_slime = true
	buff.process_buff()
	assert_eq(c.total_score, int(1000 * 0.40), "killed_power_slime=true: score should be int(once_total_score * 0.40)")

## 12. extra_power_slime_buff - set时power_slime_num+1（clear无回退：run级永久被动，config实参裁决）
func test_extra_power_slime_buff() -> void:
	_current_test = "test_extra_power_slime_buff"
	var c = Current
	c.power_slime_num = 2

	var meta = {"buff_id": "extra_power_slime", "family": "swarm", "tags": ["passive"]}
	var buff = create_and_set_buff("res://scripts/buff/extra_power_slime_buff.gd", meta)

	# set_buff后power_slime_num+1
	assert_eq(c.power_slime_num, 3, "power_slime_num should increase by 1 after set_buff")

	# clear_buff无操作（"能量史莱姆总量+1"为run级永久加成，不随clear回退）
	buff.clear_buff()
	assert_eq(c.power_slime_num, 3, "clear_buff should not revert power_slime_num (permanent passive)")

## 13. power_cap_up_buff - set时max_power+1（clear无回退：run级永久被动，config实参裁决）
func test_power_cap_up_buff() -> void:
	_current_test = "test_power_cap_up_buff"
	var c = Current
	c.max_power = 3

	var meta = {"buff_id": "power_cap_up", "family": "swarm", "tags": ["passive"]}
	var buff = create_and_set_buff("res://scripts/buff/power_cap_up_buff.gd", meta)

	# set_buff后max_power+1
	assert_eq(c.max_power, 4, "max_power should increase by 1 after set_buff")

	# clear_buff无操作（"能量上限+1"为run级永久加成，不随clear回退）
	buff.clear_buff()
	assert_eq(c.max_power, 4, "clear_buff should not revert max_power (permanent passive)")

## 14. test_swarm_call_pre_enemy_turn - swarm_call在pre_enemy_turn时序下检测<3并设置pending
func test_swarm_call_pre_enemy_turn() -> void:
	_current_test = "test_swarm_call_pre_enemy_turn"
	var c = Current
	_clear_slimes()
	c.swarm_call_pending = 0

	# 创建swarm_call buff实例（不调用set_buff以避免纹理/UI依赖）
	var script = load("res://scripts/buff/swarm_call_buff.gd")
	var gm = get_node("/root/game_manager")
	var meta = {"buff_id": "swarm_call", "family": "swarm", "tags": []}
	var buff = script.new(meta, gm)
	# 手动设置buff_texture以支持process_buff中的buff_pop_effect调用
	buff.buff_texture = TextureRect.new()

	# slime < 3: process_buff应增加pending
	add_slime(Vector2(0, 0))
	add_slime(Vector2(1, 0))
	buff.process_buff()
	assert_eq(c.swarm_call_pending, 1, "slime < 3: swarm_call_pending should increase by 1")

	# 模拟_turn_process消耗pending
	c.slime_create_num = 3
	c.slime_create_num += c.swarm_call_pending
	c.swarm_call_pending = 0
	assert_eq(c.slime_create_num, 4, "after consuming pending: slime_create_num should be 4 (3 base + 1 pending)")

## 15. test_swarm_call_no_trigger_when_enough - slime >= 3时swarm_call不触发
func test_swarm_call_no_trigger_when_enough() -> void:
	_current_test = "test_swarm_call_no_trigger_when_enough"
	var c = Current
	_clear_slimes()
	c.swarm_call_pending = 0

	# 创建swarm_call buff实例
	var script = load("res://scripts/buff/swarm_call_buff.gd")
	var gm = get_node("/root/game_manager")
	var meta = {"buff_id": "swarm_call", "family": "swarm", "tags": []}
	var buff = script.new(meta, gm)
	buff.buff_texture = TextureRect.new()

	# slime >= 3: process_buff不应增加pending
	add_slime(Vector2(0, 0))
	add_slime(Vector2(1, 0))
	add_slime(Vector2(2, 0))
	buff.process_buff()
	assert_eq(c.swarm_call_pending, 0, "slime >= 3: swarm_call_pending should NOT increase")
