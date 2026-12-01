## Why

现有buff全部是"乘法加分"（让数字更大），缺乏"质变"（改变决策方式）。buff之间几乎没有联动——单独拿和组合拿效果一样。debuff也全是"扣数值"，没有"改规则"。概率类buff（颜色/点数概率上升）改变太小、感知弱。攻击数量类buff（击杀4/5/6个）阶梯太陡，3个史莱姆=0奖励。需要重新设计buff/debuff系统，引入质变型buff、联动build路线、以及对抗特定build的debuff。

## What Changes

### Buff修改
- **BREAKING** 合并 attack_over_four/five/six → kill_combo（击杀连击：每杀1个+5%）
- **BREAKING** 删除 attack_coin_slime_score_increase → 替换为 coin_resonance（金币共鸣：每存活1个金币史莱姆+3%）
- attack_power_slime_score_increase: +10%目标分 → +15%目标分
- power_attack_score_increase: +20% → +25%
- full_range_slime_double_score: +50% → +40%
- slime_attack_score_increase: +2%×史莱姆数 → +3%×史莱姆数
- slime_sum_score_increase: +0.1%×数×目标分 → +0.15%×数×目标分
- **BREAKING** slime_base_score_increase: 随机+1基础分 → 击杀特化（被杀骰子点数基础分+1）
- **BREAKING** slime_percent_score_increase: 随机+2%倍率(bug) → 被杀骰子颜色对应骰型+2%
- **BREAKING** green/red/blue/yellow_slime_probability_increase → 颜色锁定（保证≥1个该颜色史莱姆）
- **BREAKING** one~six_point_probability_increase → 点数锁定（保证≥1个该点数史莱姆）
- **BREAKING** 删除 move_current_score_increase → 替换为 position_master（走位大师）

### 新增Buff
- dice_master（骰型大师）：2种+骰型+50%
- drop_hunter（掉落猎手）：掉落格子有骰时攻击+15%（pre_attack_buff）
- combo_storm（连击风暴）：上回合攻击过+20%
- color_resonance（同色共鸣）：攻击范围全同色+30%
- late_bloom（残血收割）：回合≥7时+25%
- position_master（走位大师）：攻击范围内每覆盖1个史莱姆+3%
- drop_bonus（掉落奖励）：每掉落1个骰子，随机1个点数基础分+1

### Debuff修改
- current_score_down: -5% → -3%
- **BREAKING** 删除 move_current_score_down（太弱）
- slime_current_score_down: 每有1个史莱姆-1分 → 每有1个史莱姆-0.5%当前分

### 新增Debuff
- no_drop_slot（禁用掉落格子）：掉落格子无法使用，掉落骰子直接消失
- score_cap（得分上限）：单次攻击得分不超过目标分的30%
- color_chaos（颜色混乱）：每回合随机1种颜色权重×2，另1种权重=0
- dice_decay（骰子衰退）：每回合所有点数基础分-1（最低1）
- drop_penalty（掉落惩罚）：每掉落1个骰子，当前分-3%

### 新增buff/debuff图标全部使用 icon.svg 临时替代

## Capabilities

### New Capabilities
- `kill-combo`: 击杀连击buff，合并原attack_over_four/five/six，每杀1个史莱姆+5%倍率
- `dice-master`: 骰型大师buff，2种及以上骰型触发+50%倍率
- `drop-hunter`: 掉落猎手buff，掉落格子有骰子时攻击+15%
- `combo-storm`: 连击风暴buff，上回合攻击过时+20%
- `color-resonance`: 同色共鸣buff，攻击范围全同色时+30%
- `late-bloom`: 残血收割buff，回合≥7时+25%
- `position-master`: 走位大师buff，攻击范围内每覆盖1个史莱姆+3%
- `drop-bonus`: 掉落奖励buff，每掉落1个骰子随机+1基础分
- `coin-resonance`: 金币共鸣buff，每存活1个金币史莱姆+3%
- `color-lock`: 颜色锁定buff（4色），保证场上≥1个该颜色史莱姆
- `point-lock`: 点数锁定buff（6点），保证场上≥1个该点数史莱姆
- `no-drop-slot`: 禁用掉落格子debuff
- `score-cap`: 得分上限debuff，单次攻击不超过目标分30%
- `color-chaos`: 颜色混乱debuff，每回合随机1色权重×2另1色=0
- `dice-decay`: 骰子衰退debuff，每回合所有点数基础分-1
- `drop-penalty`: 掉落惩罚debuff，每掉落1个骰子当前分-3%

### Modified Capabilities
- `existing-buffs`: slime_base_score_increase改为击杀特化，slime_percent_score_increase修复bug并改为颜色对应骰型+2%，多个buff数值调整
- `existing-debuffs`: current_score_down从-5%改为-3%，slime_current_score_down改为-0.5%当前分，删除move_current_score_down

## Impact

- `config/buff.json`: 新增7个buff条目，修改多个现有buff，删除3个旧buff，颜色/点数概率buff改为锁定版
- `config/debuff.json`: 新增5个debuff条目，修改2个现有debuff，删除1个旧debuff
- `scripts/buff/`: 新增约12个buff/debuff脚本文件，修改2个现有脚本，删除约8个旧脚本
- `scripts/autoload/current.gd`: 新增 last_turn_attacked 变量（连击风暴追踪）
- `scripts/skill_system.gd`: skill_attack()中增加骰型数量检测（骰型大师）、掉落骰子数量检测（掉落奖励）、连击状态记录
- `scripts/game_manager.gd`: _pre_create_slime()中增加颜色锁定/点数锁定逻辑，_turn_process()中增加骰子衰退逻辑
- `scripts/class/scoring_algorithm.gd`: count_total_score返回值可能需要增加骰型数量信息
