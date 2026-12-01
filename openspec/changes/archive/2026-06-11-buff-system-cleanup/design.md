## Context

当前Buff系统存在4类冗余问题：

1. **效果重叠buff**：slime_attack_score_increase与slime_resonance逻辑相同仅系数不同；kill_combo与kill_multiplier都是击杀驱动加成；combo_storm与combo_frenzy是严格上位关系；slime_percent_score_increase与kill_multiplier代码几乎一模一样
2. **复杂度不当buff**：chromatic_frenzy的变色副作用体验差且代码复杂；battle_fury/deadline_walker硬依赖其他buff
3. **同质化debuff**：11个disable脚本只是目标值/目标骰型不同，代码完全一样
4. **架构冗余**：buff_system.gd的382行中5×4=20组数组+do/set函数是复制粘贴模板

关键约束：
- buff.json/debuff.json是唯一数据源，game_manager动态load脚本
- 硬编码引用集中在game_manager.gd(7处)、current.gd(4个变量)、skill_system.gd(2处)
- 族主(overlord)激活条件是家族内>=4个buff，删buff需确保家族仍有足够成员
- chromatic_sacrifice不改（用户明确要求）

## Goals / Non-Goals

**Goals:**
- 删除4个冗余buff（slime_attack_score_increase、kill_combo、kill_multiplier、combo_storm+combo_frenzy→combo_surge）
- 简化chromatic_frenzy去掉变色副作用
- 合并blood_thirst+battle_fury→blood_fury，删除deadline_walker
- 合并11个disable debuff→2个参数化脚本
- 重构buff_system.gd为数据驱动管线，382行→~100行

**Non-Goals:**
- 不修改chromatic_sacrifice（用户明确要求保留原设计）
- 不修改其他未提及的buff
- 不修改商店UI/购买流程的交互逻辑
- 不修改族主激活条件（仍为>=4）
- 不修改score_shield标签检测机制

## Decisions

### D1: 删除slime_attack_score_increase，保留slime_resonance
**理由**：两者核心逻辑完全相同（遍历all_enemy_array×once_total_score），slime_resonance更便宜更强，slime_attack_score_increase无存在意义。保留slime_resonance作为swarm家族"史莱姆数量驱动攻击"的唯一代表。

### D2: 删除kill_combo，保留kill_multiplier（但随后也删kill_multiplier）
**理由**：用户要求删kill_combo。kill_multiplier的骰型倍率路线与骰型系统有互动，比kill_combo的总分倍率更有趣。但kill_multiplier与slime_percent_score_increase代码几乎一模一样，所以最终两个都删（kill_combo直接删，kill_multiplier因与slime_percent_score_increase冗余而删）。

### D3: 合并combo_storm+combo_frenzy→combo_surge
**设计**：新buff `combo_surge`（连击涌潮），连续得分回合每+1叠层+7%，上限30%。1回合=+7%，2回合=+14%，3回合=+21%，4回合=+28%，5+回合=+30%。替代原来combo_storm(1回合+10%)和combo_frenzy(3回合+20%)的模糊定位。
**价格**：8（原combo_storm=5, combo_frenzy=10的中间值）
**家族**：combo
**时序**：post_hero_move_buff

### D4: 删除kill_multiplier，保留slime_percent_score_increase
**理由**：两者代码几乎一模一样（for dice_type in type_array: Current.set(...)），唯一区别是家族归属。删除kill_multiplier后，"击杀驱动倍率"统一归swarm家族的slime_percent_score_increase。

### D5: 简化chromatic_frenzy去掉变色副作用
**设计**：改为"≥3色+20%，≤1色-10%"，去掉每回合随机变史莱姆色的副作用。resonance_echo已占据"颜色数量判断"的设计空间，chromatic_frenzy改为纯条件加成不与其冲突。

### D6: 合并blood_thirst+battle_fury→blood_fury
**设计**：新buff `blood_fury`（嗜血战意），得分回血阈值-5，超阈值部分溢出保留到新阈值条（而非清零）。合并后消除硬依赖链，一个buff同时提供阈值降低+溢出保留。
**价格**：10（原blood_thirst=6, battle_fury=8的中间值）
**家族**：vitality
**时序**：post_hero_move_buff

### D7: 删除deadline_walker
**理由**：硬依赖iron_stomach，与battle_fury同样的依赖链问题。删除后current.gd的deadline_walker_active变量可清理。

### D8: 合并6个disable_point→1个参数化脚本
**设计**：新脚本 `disable_points_buff.gd`，buff_meta.data中存储禁用的点数列表（如`{"disabled_points": [1, 3, 6]}`）。debuff.json中改为少数几个参数化条目（如disable_points_1_2禁用1-2种、disable_points_2_3禁用2-3种），severity区分normal/curse。

### D9: 合并5个disable_dice_type→1个参数化脚本
**设计**：新脚本 `disable_dice_type_buff.gd`，buff_meta.data中存储禁用的骰型列表（如`{"disabled_types": ["duizi", "tongse"]}`）。debuff.json中改为少数几个参数化条目。

### D10: BuffSystem数据驱动重构
**设计**：将5时序×4持久度的20个独立数组+10个set/do函数 → 统一为：
```gdscript
var pipelines: Dictionary = {}  # key: timing_name, value: {ONCE: [], STAGE: [], ALWAYS: [], ELITE: []}

func set_buff(timing: String, buff, lifecycle: int):
    var key = _lifecycle_key(lifecycle)
    pipelines[timing][key].append(buff)
    buff.set_buff()

func do_buff(timing: String):
    _process_pipeline(pipelines[timing])

func _process_pipeline(pipeline: Dictionary):
    # once: process + clear + remove
    # stage/always/elite: process only
    # 族主乘法统一处理
```
保留原有public API（set_pre_attack_buff等）作为向后兼容的wrapper，内部委托到通用方法。

## Risks / Trade-offs

- **[族主激活风险]** 删除buff后家族成员减少，可能影响族主>=4激活条件 → 经验证：swarm删1个仍有8个、combo删3个仍有6个、vitality删2个仍有5个，均>=4，风险可控
- **[存档兼容风险]** 删除的buff在旧存档中可能仍被引用 → 迁移方案：game_manager加载时忽略buff_json_data中找不到的buff_res，已注册的旧buff在clear时自然失效
- **[combo_surge平衡性风险]** 新buff的+7%/叠层需要测试验证 → 可在实现后通过调试面板快速验证数值
- **[参数化debuff的debuff.json迁移]** 旧debuff_id被stage_info.json的boss_fixed_curses引用 → 需同步更新stage_info.json中的引用
- **[BuffSystem重构回归风险]** 20个数组→1个Dictionary的大重构 → 保留public API wrapper确保向后兼容，通过现有test suite验证
