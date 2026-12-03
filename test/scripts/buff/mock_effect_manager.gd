extends Node
## MockEffectManager - 替代 EffectManager autoload 用于测试

var _float_effects: Array = []
var _big_flow_effects: Array = []
var _potion_gain_effects: Array = []

func float_number_effect(value, color: String = "") -> Node2D:
	var effect = Node2D.new()
	_float_effects.append({"value": value, "color": color, "node": effect})
	return effect

func big_flow_effect(target) -> void:
	_big_flow_effects.append(target)

## 获得血瓶特效记录器（potion-gain-fx）：仿 big_flow_effect 记录模式，记录发放数量 N
func potion_gain_effect(count: int) -> void:
	_potion_gain_effects.append(count)

func clear_effects() -> void:
	_float_effects.clear()
	_big_flow_effects.clear()
	_potion_gain_effects.clear()
