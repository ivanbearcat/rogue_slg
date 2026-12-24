extends Node2D
## MockGameManager - 替代 game_manager autoload 用于测试
## 提供buff脚本所需的接口

var buff_container: MockContainer
var debuff_container: MockContainer
var target_score: MockLabel
var total_score: MockLabel
var total_coins_label: MockLabel
var turn_label: MockLabel
var stage_label: MockLabel
var clear_stage_label: MockLabel
var stage_effect_label: MockLabel
var potion_button: MockLabel
var heros: MockContainer
var enemys: MockContainer
var slime_scene_array: Array = []
var buff_refresh_cost: int = 2
var grid_size: Vector2 = Vector2(64, 64)
var start_pos: Vector2 = Vector2(100, 100)
var stage_info_json_data: Array = []

## 修改数值（镜像 game_manager._modifiy_value：骰型/点数写入者的未封印路径
## 在 mock 环境可完整验证表同步）
func _modifiy_value(original_value: int, operate: String, value: float) -> int:
	var modified_value: float
	match operate:
		'add':
			modified_value = original_value + value
		'sub':
			modified_value = original_value - value
		'mul':
			modified_value = original_value * value
		'div':
			modified_value = original_value / value
	return maxi(roundi(modified_value), 0)

## 同步更新 dice_multiplier_dict 中所有骰子数量的倍率值（镜像 game_manager 同名实现）
func _update_multiplier_dict(percent_name: String, operate: String, value: float):
	var dict_key = percent_name.replace("_percent", "")
	for dice_sum in Current.dice_multiplier_dict.keys():
		var old_val = int(Current.dice_multiplier_dict[dice_sum][dict_key])
		var new_val = _modifiy_value(old_val, operate, value)
		Current.dice_multiplier_dict[dice_sum][dict_key] = new_val

func _ready():
	buff_container = MockContainer.new()
	debuff_container = MockContainer.new()
	target_score = MockLabel.new()
	total_score = MockLabel.new()
	total_coins_label = MockLabel.new()
	turn_label = MockLabel.new()
	stage_label = MockLabel.new()
	clear_stage_label = MockLabel.new()
	stage_effect_label = MockLabel.new()
	potion_button = MockLabel.new()
	heros = MockContainer.new()
	enemys = MockContainer.new()

## MockContainer 继承 Node，使用原生 add_child/get_children/remove_child
## 避免 Godot 4.7 中 RefCounted 子类覆盖 Node 原生方法的解析错误
class MockContainer extends Node:
	pass

class MockLabel extends RefCounted:
	var text: String = "0"
	## total_score setter 的 big_flow_effect 脉冲可观测面（探针断言用；
	## 真实路径作用于 Label.scale，mock 对齐该属性名）
	var scale: Vector2 = Vector2.ONE
	## 血瓶按钮启停面（potion-gain-fx mock 环境完整性）：Current 的
	## _update_potion_button_state / total_coins setter 直写 potion_button.disabled，
	## 缺该属性会使 reset_current_to_defaults 的 player_hp 赋值链中断、
	## 级联出 9 个既有失败用例（真实路径作用于 TextureButton.disabled）
	var disabled: bool = false
