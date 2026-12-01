## Context

当前debuff系统存在两个问题：

1. **分类语义不清晰**：debuff.json中使用`severity: "curse"`标记由精英/BOSS施加的debuff，但"curse（诅咒）"这个名称无法直观表达debuff的来源类型。实际使用中，curse debuff通过`BuffSystem.buff_type.ELITE`生命周期注册，在精英和BOSS生成时施加。代码中多处通过`debuff_row.get("severity", "normal") == "curse"`筛选curse debuff。

2. **文件组织混乱**：所有debuff脚本（17个）与buff脚本（60+个）混放在`scripts/buff/`目录下；debuff图标（15个）与敌人类型图标混放在`images/enemy_icon/`目录下。

### 当前debuff分类现状

| debuff_id | severity | 施加方式 |
|---|---|---|
| disable_points | normal | 精英/关卡随机 |
| disable_dice_type | normal | 精英/关卡随机 |
| target_score_up | normal | 关卡随机 |
| current_score_down (normal版) | normal | 关卡随机 |
| move_down | normal | 关卡随机 |
| no_power_slime | normal | 关卡随机 |
| power_current_score_down | normal | 关卡随机 |
| reroll_slime | normal | 关卡随机 |
| slime_current_score_down | normal | 关卡随机 |
| slime_move | normal | 关卡随机 |
| no_drop_slot | normal | 关卡随机 |
| score_cap | normal | 关卡随机 |
| color_chaos | normal | 关卡随机 |
| dice_decay (normal版) | normal | 关卡随机 |
| drop_penalty | normal | 关卡随机 |
| armor_break | normal | 关卡随机 |
| current_score_down (curse版) | curse | 精英/BOSS固定 |
| dice_decay_curse | curse | 精英/BOSS固定 |
| attack_score_down | curse | 精英/BOSS固定 |
| fragile | curse | 精英/BOSS固定 |

### 关键代码引用点

- `scripts/game_manager.gd`：3处通过`severity == "curse"`筛选curse debuff（精英生成、BOSS生成、关卡debuff设置）
- `config/debuff.json`：4条debuff的severity为"curse"
- `config/stage_info.json`：3个BOSS关卡使用`boss_fixed_curses`和`boss_curse_count`配置
- `scripts/buff/disable_points_buff.gd`：硬编码`res://images/enemy_icon/`图标路径
- `scripts/buff/disable_dice_type_buff.gd`：硬编码`res://images/enemy_icon/`图标路径

## Goals / Non-Goals

**Goals:**
- 将severity分类从"curse"改为"boss"，语义更清晰
- 将attack_score_down重新分类为normal类型（普通debuff）
- 将其余原curse debuff（current_score_down curse版、dice_decay_curse、fragile）分类为boss类型
- 将debuff脚本从`scripts/buff/`移动到`scripts/debuff/`
- 将debuff图标从`images/enemy_icon/`移动到`images/debuff_icon/`
- 更新所有路径引用，确保游戏正常运行

**Non-Goals:**
- 不改变BuffSystem的ELITE生命周期枚举名称（保持向后兼容）
- 不重构buff_type枚举本身（ONCE/STAGE/ALWAYS/ELITE保持不变）
- 不修改buff脚本的位置（仅移动debuff脚本）
- 不修改enemy_icon目录中非debuff的图标（normal.png、elite.png、boss.png、enemy.png等保留原位）
- 不修改stage_info.json中的boss_fixed_curses字段名（仅改值引用的debuff_id）

## Decisions

### Decision 1: severity值从"curse"改为"boss"

**选择**：将debuff.json中severity字段值从"curse"改为"boss"

**理由**："boss"直接表达了debuff的来源类型（BOSS敌人施加），比"curse"更直观。代码中所有`severity == "curse"`的判断改为`severity == "boss"`。

**替代方案**：保留"curse"名称仅改逻辑 → 拒绝，因为用户明确要求删除诅咒类型

### Decision 2: attack_score_down重新分类为normal

**选择**：将attack_score_down的severity从"curse"改为"normal"

**理由**：用户明确指定attack_score_down是普通类型debuff。这意味着attack_score_down将不再被精英/BOSS生成逻辑自动筛选施加，但仍可通过boss_fixed_curses配置手动指定。

**影响**：stage_info.json中第12关的`boss_fixed_curses: ["attack_score_down"]`仍可正常工作（因为fixed_curses通过debuff_id匹配，不依赖severity筛选）

### Decision 3: debuff脚本移动策略

**选择**：将以下17个debuff脚本从`scripts/buff/`移动到`scripts/debuff/`：
- attack_score_down_buff.gd, armor_break_buff.gd, color_chaos_buff.gd
- current_score_down_buff.gd, dice_decay_buff.gd, disable_dice_type_buff.gd
- disable_points_buff.gd, drop_penalty_buff.gd, fragile_buff.gd
- move_down_buff.gd, no_drop_slot_buff.gd, no_power_slime_buff.gd
- power_current_score_down_buff.gd, reroll_slime_buff.gd, score_cap_buff.gd
- slime_current_score_down_buff.gd, slime_move_buff.gd, target_score_up_buff.gd

**理由**：这些脚本在debuff.json中被引用为debuff_res，逻辑上属于debuff而非buff。

**不移动**：buff.gd基类保留在scripts/buff/（它是buff和debuff的公共基类）

### Decision 4: debuff图标移动策略

**选择**：将以下图标从`images/enemy_icon/`移动到`images/debuff_icon/`：
- attack_score_down.png, current_score_down.png, move_down.png
- no_power_slime.png, power_current_score_down.png, reroll_slime.png
- slime_current_score_down.png, slime_move.png, target_score_up.png
- disable_points.png, disable_dice_type.png
- disable_one.png ~ disable_six.png (6个)
- disable_duizi.png, disable_shunzi.png, disable_tongse.png, disable_tongdui.png, disable_tongshun.png (5个)

**不移动**：normal.png、elite.png、boss.png、enemy.png、target_score_down.png、move_current_score_down.png（这些是敌人类型图标或非debuff配置引用的图标）

**理由**：target_score_down.png和move_current_score_down.png在debuff.json中未被引用，保留在enemy_icon中。

### Decision 5: stage_info.json配置字段名

**选择**：保留`boss_fixed_curses`和`boss_curse_count`字段名不变

**理由**：这些字段名已经表达"BOSS的诅咒"含义，与新的"boss" severity语义一致。改字段名收益低、风险高。仅将筛选逻辑中的"curse"改为"boss"即可。

## Risks / Trade-offs

- **[风险] boss_fixed_curses中指定attack_score_down**：attack_score_down改为normal后，BOSS生成逻辑通过`severity == "boss"`筛选debuff池时不再包含attack_score_down。但boss_fixed_curses通过debuff_id直接匹配，不经过severity筛选，所以仍可正常施加。→ **缓解**：确认fixed_curses匹配逻辑不依赖severity筛选

- **[风险] 路径引用遗漏**：移动文件后可能有遗漏的路径引用导致运行时错误。→ **缓解**：全面搜索所有`res://scripts/buff/`和`res://images/enemy_icon/`引用，逐一更新

- **[风险] 测试文件路径引用**：测试文件中硬编码了debuff脚本路径。→ **缓解**：更新test_debuffs.gd等测试文件中的路径引用

- **[权衡] buff.gd基类位置**：debuff脚本extends Buff，基类仍在scripts/buff/中。debuff脚本需要用相对或绝对路径引用基类。→ **可接受**：GDScript的extends使用class_name，不依赖路径
