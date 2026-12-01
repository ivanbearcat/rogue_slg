## Why

Buff系统存在大量冗余：13个效果重叠/上位的buff占据设计空间却无策略深度，11个debuff脚本完全同质化只是变量名不同，buff_system.gd的382行中大量是5×4=20组数组的复制粘贴模板代码。这些冗余导致维护成本高、玩家体验单调、代码难以扩展。

## What Changes

### 问题1：删除冗余Buff（4个）
- **BREAKING** 删除 `slime_attack_score_increase` — 与slime_resonance核心逻辑相同（遍历all_enemy_array×once_total_score），仅系数不同且更弱更贵
- **BREAKING** 删除 `kill_combo` — 与kill_multiplier体验极度相似（击杀驱动加成），保留kill_multiplier的骰型倍率路线更有趣
- **BREAKING** 合并 `combo_storm` + `combo_frenzy` → 新buff `combo_surge`（连续得分回合每+1叠层+7%，上限30%），替代两个独立buff
- **BREAKING** 删除 `kill_multiplier` — 与slime_percent_score_increase代码几乎一模一样（唯一区别是家族归属），让"击杀驱动倍率"统一归swarm家族

### 问题2：优化复杂Buff（3个，chromatic_sacrifice不改）
- 简化 `chromatic_frenzy`：去掉变色副作用，改为"≥3色+20%，≤1色-10%"
- 合并 `blood_thirst` + `battle_fury` → 新buff `blood_fury`（得分回血阈值-5，超阈值部分每10分额外回1HP）
- **BREAKING** 删除 `deadline_walker` — 硬依赖iron_stomach，与battle_fury同样的依赖链问题

### 问题3：合并同质化Debuff（11个→2个）
- 合并 `disable_one~six`（6个）→ 1个参数化buff `disable_points`，data中存储禁用点数列表
- 合并 `disable_duizi/tongse/tongshun/tongdui/shunzi`（5个）→ 1个参数化buff `disable_dice_type`，data中存储禁用骰型列表

### 问题4：BuffSystem架构数据驱动化
- 将5时序×4持久度的20个独立数组+模板代码 → 统一为数据驱动的通用管线结构，382行压缩到~100行

## Capabilities

### New Capabilities
- `combo-surge-buff`: 连击叠层buff，替代combo_storm+combo_frenzy
- `blood-fury-buff`: 合并blood_thirst+battle_fury的生机回血buff
- `disable-points`: 参数化禁用点数debuff，替代6个独立脚本
- `disable-dice-type`: 参数化禁用骰型debuff，替代5个独立脚本
- `data-driven-buff-pipeline`: BuffSystem管线数据驱动架构

### Modified Capabilities
- `chromatic-frenzy`: 去掉变色副作用，改为≥3色+20%/≤1色-10%的双向条件
- `vitality-buffs`: 删除battle_fury和deadline_walker，合并blood_thirst为blood_fury
- `buff-family-tags`: 删除kill_combo和kill_multiplier后combo/swarm家族成员变化，族主激活条件不变
- `stage-debuff`: 禁用debuff改为参数化，debuff.json数据结构变化
- `pre-attack-buff`: 删除slime_attack_score_increase后swarm家族pre_attack管线变化

## Impact

- **脚本文件**：删除7个buff脚本、11个debuff脚本、新增5个脚本（combo_surge、blood_fury、disable_points、disable_dice_type、buff_system重构）
- **数据文件**：buff.json删除4条正面buff+2条combo条目、debuff.json重构11条为2条参数化条目、新增2条正面buff+2条参数化debuff
- **硬编码引用**：game_manager.gd需清理battle_fury/blood_thirst/deadline_walker引用、current.gd需清理deadline_walker_active/iron_stomach_reduction变量
- **图标资源**：删除7个buff图标+11个debuff图标、新增2个buff图标+2个debuff图标
- **测试文件**：test_combo_buffs/test_vitality_buffs/test_debuffs需更新
- **族主系统**：swarm/combo/vitality家族成员减少但族主>=4激活条件不变（家族仍有足够成员）