extends Node

## 战局选曲纯函数回归（add-scene-bgm task 3.1，命令行无头运行）
## 用法: godot --headless --path . res://test/scripts/audio/bgm_pick_test.tscn
##
## 直调 game_manager.pick_stage_bgm_path 静态纯函数，脱离战局场景实例断言
## 四类入参映射：普通 / 精英 / 最终关（stage_num >= max_stage，
## 即使关卡类型同为 BOSS 也走 BOSS 曲），另覆盖缺省普通与越界防御分支。
## 节奏重构（stage-cadence-weakness-boss）：BOSS 仅存在于最终关，
## 旧"非最终 BOSS"分支已合并进精英分支（BOSS 型非最终关按缺省普通回退）。

## 期望路径字面量（与 config/stage_info.json 关卡口径一致：最大关卡号 12 = BOSS）
const EXPECT_NORMAL := "res://audio/bgm/常规.ogg" # NO_TRANSLATE 资源路径
const EXPECT_ELITE := "res://audio/bgm/精英.ogg" # NO_TRANSLATE 资源路径
const EXPECT_FINAL := "res://audio/bgm/BOSS.ogg" # NO_TRANSLATE 资源路径


func _ready() -> void:
	_run_pick_test()


func _run_pick_test() -> void:
	print("[BGM-PICK-TEST] === 选曲纯函数测试开始 ===")
	var gm: GDScript = load("res://scripts/game_manager.gd")
	## 普通关（第 1 关）→ 常规曲
	_assert_pick(gm, 1, "普通", 12, EXPECT_NORMAL, "1a")
	## 精英关 → 精英曲
	_assert_pick(gm, 3, "精英", 12, EXPECT_ELITE, "1b")
	## "非最终 BOSS"分支已合并（节奏重构）：BOSS 型非最终关按缺省普通回退
	## （新配置下 BOSS 仅存在于最终关，此分支为防御性回退）
	_assert_pick(gm, 4, "BOSS", 12, EXPECT_NORMAL, "1c")
	## 最终关判定优先于关卡类型：stage_num == max_stage 的 BOSS 行走 BOSS 曲
	_assert_pick(gm, 12, "BOSS", 12, EXPECT_FINAL, "1d")
	## 缺省普通：未知/缺失类型按普通处理
	_assert_pick(gm, 5, "未知类型", 12, EXPECT_NORMAL, "1e")
	## 防御分支：stage_num >= max_stage 判定（含越界值）
	_assert_pick(gm, 13, "普通", 12, EXPECT_FINAL, "1f")
	print("[BGM-PICK-TEST] === 选曲纯函数测试全部通过 ===")
	get_tree().quit(0)


func _assert_pick(gm: GDScript, stage_num: int, stage_type: String, max_stage: int, expected: String, case_id: String) -> void:
	var got: String = gm.pick_stage_bgm_path(stage_num, stage_type, max_stage)
	if got != expected:
		print("[BGM-PICK-TEST] FAIL ", case_id, ": pick_stage_bgm_path(", stage_num,
			", \"", stage_type, "\", ", max_stage, ") = ", got, "，期望 ", expected)
		get_tree().quit(1)
		return
	print("[BGM-PICK-TEST] OK ", case_id)
