extends Node2D

## ⚠️ 存档密钥盐片段 C（三段散落常量之一，完整密钥不出现在任何单一文件；
## 其余片段见 save_manager.gd / current.gd。改动任一片段会使现有存档失效 → 走坏档路径）
const _SAVE_SALT_C := "RG|SALT|C|b37f08e4d5a921c6"

## game_manager引用（跟随 Current 注册状态，场景切换后自动指向新战局）
var game_manager: Node2D:
	get:
		return Current.game_manager

var resonance_ramp: float = 0.0
var _last_family_accumulation: Dictionary = {}
var _current_family_accumulation: Dictionary = {}
## 当前正在执行的时序（pre_attack/post_attack/pre_enemy_turn/pre_hero_turn/post_hero_move）
## do_buff 开始时设置，结束时清空。供 buff.process_buff() 内部区分调用时序
var _current_timing: String = ""
## 记录已初始化的buff实例，避免同一实例注册到多个pipeline时重复调用set_buff()
var _initialized_buff_ids: Dictionary = {}

## ============================================================
## 得分贡献申报（post-attack-score-balloon，design D2）
## ============================================================
## 申报归属窗口：当前正在执行的效果实例（set/clear 惯例对齐
## EffectManager.float_context_buff / _current_timing）。
## do_buff 在每个 process_buff() 前 set、后 clear；效果内调用
## declare_score_contribution() 时据此归属到本实例。
var _declare_context_buff: Buff = null
## 本次 post_attack 管线的申报记录（管线执行顺序）：
## [{"buff": <Buff>, "delta": <int 有符号增量>, "icon_path": <来源图标路径>}, ...]
## do_buff("post_attack") 开始时清空；演出编排器（skill_attack 接线）消费后清空。
## 非 post_attack 时序不收集（防御；现网无非 post_attack 得分产出者）。
var _score_declarations: Array = []

enum buff_type {
	ONCE,
	STAGE,
	ALWAYS,
	ELITE
}

## 数据驱动管线：5时序 × 4生命周期
var pipelines: Dictionary = {}

const TIMINGS := ["pre_attack", "post_attack", "pre_enemy_turn", "pre_hero_turn", "post_hero_move"]
const LIFECYCLE_KEYS := ["ONCE", "STAGE", "ALWAYS", "ELITE"]

func _ready() -> void:
	## 初始化5个管线，每个包含4个空数组
	for timing in TIMINGS:
		pipelines[timing] = {}
		for key in LIFECYCLE_KEYS:
			pipelines[timing][key] = []
	EventBus.subscribe("clear_stage_buff", clear_stage_buff)
	EventBus.subscribe("clear_elite_buff", clear_elite_buff)
	EventBus.subscribe("do_pre_attack_buff", do_pre_attack_buff)
	EventBus.subscribe("do_post_attack_buff", do_post_attack_buff)
	EventBus.subscribe("do_pre_enemy_turn_buff", do_pre_enemy_turn_buff)
	EventBus.subscribe("do_pre_hero_turn_buff", do_pre_hero_turn_buff)
	EventBus.subscribe("do_post_hero_move_buff", do_post_hero_move_buff)

## ============================================================
## 通用管线方法
## ============================================================

func set_buff(timing: String, buff: Object, lifecycle: int) -> void:
	var key = _lifecycle_key(lifecycle)
	pipelines[timing][key].append(buff)
	## 同一buff实例注册到多个pipeline时，set_buff()只调用一次
	var uid = buff.get_instance_id()
	if not _initialized_buff_ids.has(uid):
		_initialized_buff_ids[uid] = true
		buff.set_buff()

func do_buff(timing: String) -> void:
	var pipeline = pipelines[timing]
	_current_timing = timing
	_current_family_accumulation.clear()
	## post_attack 申报列表按次清空（上一攻击的记录已由演出消费/作废）
	if timing == "post_attack":
		_score_declarations.clear()
	## ONCE: process + clear + remove
	var once_to_remove := []
	for buff in pipeline["ONCE"]:
		if "drop_bonus_trigger" in buff.tags:
			continue
		## 飘字图标归属窗口：本 buff 执行期间弹出的得分数字带其图标（读取方见 EffectManager.float_context_buff）
		EffectManager.float_context_buff = buff
		## 申报归属窗口：效果内 declare_score_contribution() 归属到本实例
		_declare_context_buff = buff
		await buff.process_buff()
		_declare_context_buff = null
		EffectManager.float_context_buff = null
		buff.clear_buff()
		once_to_remove.append(buff)
	for buff in once_to_remove:
		pipeline["ONCE"].erase(buff)
	## STAGE: process only
	for buff in pipeline["STAGE"]:
		if "drop_bonus_trigger" in buff.tags:
			continue
		EffectManager.float_context_buff = buff
		_declare_context_buff = buff
		await buff.process_buff()
		_declare_context_buff = null
		EffectManager.float_context_buff = null
	## ELITE: process only
	for buff in pipeline["ELITE"]:
		if "drop_bonus_trigger" in buff.tags:
			continue
		EffectManager.float_context_buff = buff
		_declare_context_buff = buff
		await buff.process_buff()
		_declare_context_buff = null
		EffectManager.float_context_buff = null
	## ALWAYS: process only
	for buff in pipeline["ALWAYS"]:
		if "drop_bonus_trigger" in buff.tags:
			continue
		EffectManager.float_context_buff = buff
		_declare_context_buff = buff
		await buff.process_buff()
		_declare_context_buff = null
		EffectManager.float_context_buff = null
	## 保存家族累积供查询
	_last_family_accumulation = _current_family_accumulation.duplicate()
	_current_timing = ""

func _lifecycle_key(lifecycle: int) -> String:
	match lifecycle:
		buff_type.ONCE:
			return "ONCE"
		buff_type.STAGE:
			return "STAGE"
		buff_type.ALWAYS:
			return "ALWAYS"
		buff_type.ELITE:
			return "ELITE"
	return "ALWAYS"

## ============================================================
## 向后兼容的 public API wrapper
## ============================================================

func set_pre_attack_buff(buff: Object, type: buff_type):
	set_buff("pre_attack", buff, type)

func set_post_attack_buff(buff: Object, type: buff_type):
	set_buff("post_attack", buff, type)

func set_pre_enemy_turn_buff(buff: Object, type: buff_type):
	set_buff("pre_enemy_turn", buff, type)

func set_pre_hero_turn_buff(buff: Object, type: buff_type):
	set_buff("pre_hero_turn", buff, type)

func set_post_hero_move_buff(buff: Object, type: buff_type):
	set_buff("post_hero_move", buff, type)

func do_pre_attack_buff():
	do_buff("pre_attack")

func do_post_attack_buff():
	do_buff("post_attack")

func do_pre_enemy_turn_buff():
	do_buff("pre_enemy_turn")

func do_pre_hero_turn_buff():
	do_buff("pre_hero_turn")

func do_post_hero_move_buff():
	do_buff("post_hero_move")

## ============================================================
## 家族/标签查询 API
## ============================================================

func is_buff_registered(buff_id: String) -> bool:
	for timing in TIMINGS:
		for key in LIFECYCLE_KEYS:
			for buff in pipelines[timing][key]:
				if buff.buff_meta.get("buff_id", buff.buff_meta.get("debuff_id", "")) == buff_id:
					return true
	return false

## 按 buff_id/debuff_id 查找首个匹配的 buff 实例，未找到返回 null
func get_buff_instance(buff_id: String) -> Buff:
	for timing in TIMINGS:
		for key in LIFECYCLE_KEYS:
			for buff in pipelines[timing][key]:
				if buff.buff_meta.get("buff_id", buff.buff_meta.get("debuff_id", "")) == buff_id:
					return buff
	return null

func get_family_count(family_name: String) -> int:
	var count := 0
	for timing in TIMINGS:
		for key in LIFECYCLE_KEYS:
			for buff in pipelines[timing][key]:
				if buff.family == family_name:
					count += 1
	return count

func get_family_buffs(family_name: String) -> Array:
	var result := []
	for timing in TIMINGS:
		for key in LIFECYCLE_KEYS:
			for buff in pipelines[timing][key]:
				if buff.family == family_name:
					result.append(buff)
	return result

func get_buffs_by_tag(tag: String) -> Array:
	var result := []
	for timing in TIMINGS:
		for key in LIFECYCLE_KEYS:
			for buff in pipelines[timing][key]:
				if tag in buff.tags:
					result.append(buff)
	return result

func get_family_accumulation(family: String) -> int:
	if _current_family_accumulation.has(family):
		return _current_family_accumulation[family]
	return 0

## ============================================================
## 封印态查询/吸收入口（seal-absorb-guard，design D2）
## ============================================================
## 写入方先查询目标是否处于封印态：命中则把增量并入活动封印实例的记账值
## （显示值与倍率表列保持归零，封印清除时随记账归还）并返回 true，调用方
## 不再触碰 Current/倍率表；未封印返回 false 且不触碰任何状态，调用方走
## 原写入路径（Current 写 + _update_multiplier_dict 同步）。
## 活动封印实例检索：扫描 ELITE/STAGE 管线中的封印类实例（按脚本类识别、
## 按条目 data 封印列表匹配目标）；封印唯一性规格保证同窗口至多一条，
## 检出多条打印告警并取首条。

const _POINT_SEAL_SCRIPT_PATH := "res://scripts/debuff/point_seal_buff.gd"
const _TYPE_SEAL_SCRIPT_PATH := "res://scripts/debuff/type_seal_buff.gd"

## 目标点数是否处于封印态
func is_point_sealed(point: int) -> bool:
	return _find_point_seal(point) != null

## 目标骰型是否处于封印态
func is_type_sealed(type: String) -> bool:
	return _find_type_seal(type) != null

## 封印态点数增量吸收：并入基础分记账值并返回 true；未封印返回 false 且不触碰任何状态
func absorb_base_delta(point: int, delta: int) -> bool:
	return absorb_base_operate(point, "add", delta)

## 封印态骰型增量吸收：并入显示记账值与倍率表记账整列逐档并返回 true；
## 未封印返回 false 且不触碰任何状态
func absorb_type_delta(type: String, delta: int) -> bool:
	return absorb_type_operate(type, "add", delta)

## operate 语义吸收入口（卡牌 add/sub/mul/div 写入专用，_apply_card_effect 接入）：
## 记账并入沿用 game_manager._modifiy_value 的 roundi/maxi(0) 取整口径——
## mul 的逐档 delta 即「记账值 × (k−1)」的精确口径（design Risks 取整误差项）。
func absorb_base_operate(point: int, operate: String, value: float) -> bool:
	var seal := _find_point_seal(point)
	if seal == null:
		return false
	return seal.absorb_point_operate(point, operate, value)

func absorb_type_operate(type: String, operate: String, value: float) -> bool:
	var seal := _find_type_seal(type)
	if seal == null:
		return false
	return seal.absorb_type_operate(type, operate, value)

## 检索封印目标点数的活动封印实例（ELITE/STAGE 管线；多封印并存打印告警并取首条）
func _find_point_seal(point: int) -> Buff:
	var matches: Array = []
	for timing in TIMINGS:
		for key in ["ELITE", "STAGE"]:
			for buff in pipelines[timing][key]:
				if not is_instance_valid(buff):
					continue
				var script: Script = buff.get_script()
				if script == null or script.resource_path != _POINT_SEAL_SCRIPT_PATH:
					continue
				for disabled_point in buff.buff_meta.get("data", {}).get("disabled_points", []):
					if int(disabled_point) == point:
						matches.append(buff)
						break
	if matches.size() > 1:
		print("[BuffSystem] 封印唯一性告警：点数 %d 检出 %d 条封印实例，取首条" % [point, matches.size()])
	return matches[0] if matches.size() > 0 else null

## 检索封印目标骰型的活动封印实例（ELITE/STAGE 管线；多封印并存打印告警并取首条）
func _find_type_seal(type: String) -> Buff:
	var matches: Array = []
	for timing in TIMINGS:
		for key in ["ELITE", "STAGE"]:
			for buff in pipelines[timing][key]:
				if not is_instance_valid(buff):
					continue
				var script: Script = buff.get_script()
				if script == null or script.resource_path != _TYPE_SEAL_SCRIPT_PATH:
					continue
				## 匹配脚本过滤后的有效封印列表（disabled_types ∩ TYPE_MAP）
				if buff._disabled_types().has(type):
					matches.append(buff)
	if matches.size() > 1:
		print("[BuffSystem] 封印唯一性告警：骰型 %s 检出 %d 条封印实例，取首条" % [type, matches.size()])
	return matches[0] if matches.size() > 0 else null

## ============================================================
## 得分贡献申报 API（post-attack-score-balloon，design D2）
## ============================================================

## 得分贡献申报：post_attack 管线内的效果在 process_buff() 内调用（有符号）。
## 数值写入仍由效果自身负责（保持既有计算语义，审计面最小），本接口只做
## "记录 + 归属"三件事：
##   1) 家族累积按申报值入账（族主 ×1.5 的同源数据，hunt_overlord 等读取）；
##   2) resonance ramp 叠层按"正向申报"判定（delta > 0，见
##      resonance-overlord-delayed 规格"永久叠层累加"）；
##   3) 申报记录进入本次 post_attack 的播报列表（token 演出消费）。
## 本次未触发或未改变得分的效果不申报（delta=0 静默返回）；
## 管线外调用（无申报归属上下文）同样静默返回。
func declare_score_contribution(delta: int) -> void:
	if delta == 0:
		return
	var buff: Buff = _declare_context_buff
	if buff == null:
		return
	_track_family_contribution(buff, delta)
	if _current_timing == "post_attack":
		_score_declarations.append({
			"buff": buff,
			"delta": delta,
			## token 来源图标取图规则（buff_icon → debuff_icon 回退，与飘字一致）
			"icon_path": str(buff.buff_meta.get("buff_icon", buff.buff_meta.get("debuff_icon", ""))),
			## 出生弹起标记（double-score-token-pop，design D4）：来源 buff 自声明
			## 出生动画（token_birth_pop，基类默认 false），perform 按此分支调用
			## 弹起段——编排器不硬编码 buff 类型，普通 buff 申报标记为 false
			"token_birth_pop": buff.token_birth_pop,
		})

## 取走本次 post_attack 的申报列表（返回副本；调用方取走后原列表清空，
## 防御同一份申报被二次消费）。skill_attack 在 do_post_attack_buff 后调用。
func take_score_declarations() -> Array:
	var declarations := _score_declarations.duplicate()
	_score_declarations.clear()
	return declarations

## 外部申报（管线外效果专用——BOSS 弱点 ×2 结算末端乘区，design D4）：
## do_post_attack_buff 之后、take_score_declarations 之前调用，增量进同一场
## token 演出（buff 归属为空：token 自气球位起飞、带传入图标，不闪栏图标）。
## 只做"记录 + 归属演出"，不走家族累积（无 buff 归属）；delta=0 静默返回
func declare_external_score(delta: int, icon_path: String = "") -> void:
	if delta == 0:
		return
	_score_declarations.append({
		"buff": null,
		"delta": delta,
		"icon_path": icon_path,
		"token_birth_pop": false,
	})

## ============================================================
## 清理
## ============================================================

func clear_stage_buff():
	clear_elite_buff()
	for timing in TIMINGS:
		for buff in pipelines[timing]["STAGE"]:
			buff.clear_buff()
		pipelines[timing]["STAGE"].clear()
	## resonance_ramp 永久跨关卡保留，不重置
	_last_family_accumulation = {}

func clear_elite_buff():
	for timing in TIMINGS:
		for buff in pipelines[timing]["ELITE"]:
			buff.clear_buff()
		pipelines[timing]["ELITE"].clear()

## 按实例移除（BOSS 弱点按实例驱散专用，design D4——stage-cadence-weakness-boss）：
## 从全部管线摘除该实例并执行其 clear_buff()（图标回收）。
## ⚠️ 调用方 SHALL NOT 改用 clear_elite_buff()：全局清除会连 BOSS 的混沌变换等
## 常驻能力一起清，弱点驱散"白嫖"常驻能力（design 风险项对应）
func remove_buff_instance(buff: Buff) -> void:
	if buff == null or not is_instance_valid(buff):
		return
	for timing in TIMINGS:
		for key in LIFECYCLE_KEYS:
			if buff in pipelines[timing][key]:
				pipelines[timing][key].erase(buff)
	buff.clear_buff()

## 新局清空全部 buff（含 ALWAYS/ONCE/shop 生命周期，过关清理不覆盖）
## 由战局入口 game_manager._ready 的 run_start 重置链调用（再玩一次/退出重开/新局进入）
## 语义边界：run 级清理为静默丢弃——不调用旧实例的 clear_buff()（不执行恢复逻辑，
## 旧局快照回写会污染新局 reset 后的初始状态），不触碰已随旧场景释放的展示节点；
## 新局初始状态由 Current.reset_run_state() 的重置链独立确定。
func clear_run_buffs() -> void:
	for timing in TIMINGS:
		for key in LIFECYCLE_KEYS:
			for buff in pipelines[timing][key]:
				if is_instance_valid(buff):
					## 静默丢弃边界不变（不调 clear_buff()，不执行恢复逻辑）；
					## 但 EventBus 订阅必须回收——EventBus 为全局 autoload，
					## 孤儿实例跨局仍会响应事件双写新局状态（vigor_sprint → hp_changed）
					buff.detach()
			pipelines[timing][key].clear()
	_initialized_buff_ids.clear()
	_last_family_accumulation = {}
	_current_family_accumulation = {}

## ============================================================
## 存档序列化（读档恢复路径专用，由 SaveManager 调用）
## ============================================================

## 快照导出：管线内全部 buff 实例 → 行列表 [{id, lifecycle, timing, local_state}]。
## 同一实例注册到多个时序（如 scorched_earth 双时序）只产出首行，
## timing 收敛为 Array；重建时按行恢复"一实例多管线"的原始结构。
## timing 存管线名（"pre_attack" 等，非配置里的 "xxx_buff" 字符串）。
func save_buff_rows() -> Array:
	var rows: Array = []
	var seen := {}  ## instance_id → 行下标（多时序实例去重）
	for timing in TIMINGS:
		for key in LIFECYCLE_KEYS:
			for buff in pipelines[timing][key]:
				if not is_instance_valid(buff):
					continue
				var uid: int = buff.get_instance_id()
				if seen.has(uid):
					var row: Dictionary = rows[seen[uid]]
					if row["timing"] is Array:
						row["timing"].append(timing)
					else:
						row["timing"] = [row["timing"], timing]
					continue
				var buff_id = buff.buff_meta.get("buff_id", buff.buff_meta.get("debuff_id", ""))
				rows.append({
					"id": buff_id,
					"lifecycle": _lifecycle_int(key),
					"timing": timing,
					"local_state": buff.save_state(),
				})
				seen[uid] = rows.size() - 1
	return rows

## 从存档行重建管线：按 id 查 buff/debuff JSON 配置实例化 → 注册进对应管线
## （set_buff() 挂图标/tooltip）→ restore_state() 恢复实例本地状态。
##
## ⚠️ 重建次序与副作用审计结论（task 3.3，design Risks 对应项；leg-shackles-rebuild-leak 修订）：
## game_manager._ready 恢复分支的次序是"先 rebuild_from_save、后 SaveManager.apply()"。
## 快照清单内各 set_buff() 的 Current 数值副作用已逐一审计：
##   armor_break（防御-2）、iron_stomach（减伤=1）、desperation_overlord（免死标记重置）、
##   drop_ban（掉落格清空）——它们的 Current 写入随后全部被 apply() 用快照值覆盖中和；
##   leg_shackles（移动力-1）——原审计遗漏：hero_movement 不在 apply() 的 run_state
##   清单内且先于本函数写入，每次重建净漏 -1（累积致英雄无法移动）；修复 = 恢复链
##   在本函数之后按快照回写 hero_movement（game_manager._restore_run_from_save），
##   归入"先 rebuild、后覆盖中和"架构；
##   其余快照清单内 buff 的 set_buff() 仅挂图标/tooltip（color_brand/resonance_chain/
##   rush 系/life_barrier 等已逐个核对），重建安全。
## 因此恢复路径唯一需要保证的是实例本地状态（restore_state）与快照一致。
func rebuild_from_save(rows: Array) -> void:
	## 防御性清空：恢复前不应有残留注册。被丢弃的旧实例先 detach()——只解除
	## EventBus 订阅（防孤儿实例继续响应事件双写状态），SHALL NOT 调 clear_buff()：
	## 其恢复性回写（如 vigor_sprint 的移动力回退）会抵消随后的快照灌入
	for timing in TIMINGS:
		for key in LIFECYCLE_KEYS:
			for buff in pipelines[timing][key]:
				if is_instance_valid(buff):
					buff.detach()
			pipelines[timing][key].clear()
	_initialized_buff_ids.clear()
	for row in rows:
		if not row is Dictionary:
			continue
		var buff_id := str(row.get("id", ""))
		var timing_v: Variant = row.get("timing", "")
		var lifecycle := int(row.get("lifecycle", buff_type.ALWAYS))
		## timing 为 String 或 Array（多时序实例）；所有时序名必须合法
		var timings: Array = timing_v if timing_v is Array else [timing_v]
		var timings_valid := not buff_id.is_empty()
		for t in timings:
			if not (t in TIMINGS):
				timings_valid = false
		if not timings_valid:
			print("[BuffSystem] 存档重建：跳过无效行 ", buff_id)
			continue
		var config := _find_save_config(buff_id)
		if config.is_empty():
			print("[BuffSystem] 存档重建：跳过无配置的 buff: ", buff_id)
			continue
		var res_path := str(config.get("buff_res", config.get("debuff_res", "")))
		if not ResourceLoader.exists(res_path):
			print("[BuffSystem] 存档重建：脚本不存在，跳过: ", buff_id, " ", res_path)
			continue
		var buff = load(res_path).new(config, game_manager)
		for t in timings:
			set_buff(t, buff, lifecycle)
		buff.restore_state(row.get("local_state", {}))

## 按 id 在 buff.json（buff_id）→ debuff.json（debuff_id）中查找配置行。
## 查找次序：战局运行时池 → 原始配置文件回退（reset-purchased-buff-vanish 修复）。
## 回退原因：重置路径下，购买时被移出 buff_json_data 的行若已不在当前货架
## （跨关购买后货架已刷新），重置分支的货架回填救不回来，仅查池必落空 →
## 此前按"跳过无配置的 buff"丢弃，快照中的已购实例从此消失（读档路径池为
## 全量配置故无此问题）。原始文件与池同源，仅作配置查询来源，SHALL NOT
## 回灌池（已购行不得重新刷出商店货架，池一致性由重置分支回填+镜像移除维护）。
func _find_save_config(buff_id: String) -> Dictionary:
	if game_manager and game_manager.get("buff_json_data") != null:
		for row in game_manager.buff_json_data:
			if str(row.get("buff_id", "")) == buff_id:
				return row
	if game_manager and game_manager.get("debuff_json_data") != null:
		for row in game_manager.debuff_json_data:
			if str(row.get("debuff_id", "")) == buff_id:
				return row
	for row in Tools.load_json_file("res://config/buff.json"):
		if str(row.get("buff_id", "")) == buff_id:
			## 回退命中行归一（seal-absorb-guard 任务 5.1，design D6）：原始文件行
			## 与池行同口径，buff_price 归一 int（tooltip/后续消费一致）
			if row.has("buff_price"):
				row["buff_price"] = int(row["buff_price"])
			return row
	for row in Tools.load_json_file("res://config/debuff.json"):
		if str(row.get("debuff_id", "")) == buff_id:
			return row
	return {}

func _lifecycle_int(key: String) -> int:
	match key:
		"ONCE":
			return buff_type.ONCE
		"STAGE":
			return buff_type.STAGE
		"ALWAYS":
			return buff_type.ALWAYS
		"ELITE":
			return buff_type.ELITE
	return buff_type.ALWAYS

## ============================================================
## 内部辅助
## ============================================================

## 家族累积入账（申报值驱动）：delta 为 declare_score_contribution() 提交的
## 有符号申报值。申报制改造前由 do_buff 差值测量调用（score_before 现值差），
## 现在仅在申报时刻调用——once_total_score 快照、total_score 中途读取者的
## 语义均不变（数值路径不动，见 design D1/D2/D5）。
func _track_family_contribution(buff: Buff, delta: int) -> void:
	if buff.family == "":
		return
	if delta > 0:
		if not _current_family_accumulation.has(buff.family):
			_current_family_accumulation[buff.family] = 0
		_current_family_accumulation[buff.family] += delta
		## 共鸣叠层：正向申报且共鸣系≥4时，resonance_ramp += 0.01（永久，无上限）
		## 领主buff(auto_activate)不叠加ramp，避免自身触发导致雪崩式增长
		if buff.family == "resonance" and get_family_count("resonance") >= 4 and not buff.buff_meta.get("auto_activate", false):
			resonance_ramp += 0.01

## 获取指定时序的所有buff数组（用于game_manager直接访问数组）
func _get_timing_arrays(timing: String) -> Array:
	if pipelines.has(timing):
		return [pipelines[timing]["ONCE"], pipelines[timing]["STAGE"], pipelines[timing]["ALWAYS"], pipelines[timing]["ELITE"]]
	return []

## 获取所有时序的所有buff数组（用于遍历全部buff）
func _get_all_buff_arrays() -> Array:
	var result: Array = []
	for timing in TIMINGS:
		for key in LIFECYCLE_KEYS:
			result.append(pipelines[timing][key])
	return result
