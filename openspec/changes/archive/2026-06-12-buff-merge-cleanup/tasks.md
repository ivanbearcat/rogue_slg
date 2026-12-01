## 1. 删除冗余buff

- [x] 1.1 从 `config/buff.json` 中删除 `slime_attack_score_increase` 条目
- [x] 1.2 删除 `scripts/buff/slime_attack_score_increase_buff.gd` 及其 `.uid` 文件
- [x] 1.3 从 `config/buff.json` 中删除 `slime_base_score_increase` 条目
- [x] 1.4 删除 `scripts/buff/slime_base_score_increase_buff.gd` 及其 `.uid` 文件
- [x] 1.5 从 `config/buff.json` 中删除 `slime_percent_score_increase` 条目
- [x] 1.6 删除 `scripts/buff/slime_percent_score_increase_buff.gd` 及其 `.uid` 文件
- [x] 1.7 从 `config/buff.json` 中删除 `dice_master` 条目
- [x] 1.8 删除 `scripts/buff/dice_master_buff.gd` 及其 `.uid` 文件
- [x] 1.9 从 `config/buff.json` 中删除 `dice_harmony` 条目
- [x] 1.10 删除 `scripts/buff/dice_harmony_buff.gd` 及其 `.uid` 文件
- [x] 1.11 从 `config/buff.json` 中删除 `sturdy` 条目
- [x] 1.12 删除 `scripts/buff/sturdy_buff.gd` 及其 `.uid` 文件

## 2. 新增合并buff

- [x] 2.1 在 `config/buff.json` 中添加 `slime_kill_empower` 条目（price:7, rare, swarm, tags:["on_kill","slime_count","linear","aggression","rare"]）
- [x] 2.2 创建 `scripts/buff/slime_kill_empower_buff.gd`，实现击杀数×1%倍率加成逻辑
- [x] 2.3 在 `config/buff.json` 中添加 `dice_mastery` 条目（price:7, rare, resonance, tags:["on_attack","color","threshold","aggression","rare"]）
- [x] 2.4 创建 `scripts/buff/dice_mastery_buff.gd`，实现阶梯式骰型数量加成逻辑（≥2种+30%，≥3种+60%）

## 3. 更新文档

- [x] 3.1 更新 `all_buffs_doc.md` 潮涌系(swarm)表格：删除slime_attack_score_increase/slime_base_score_increase/slime_percent_score_increase，新增slime_kill_empower
- [x] 3.2 更新 `all_buffs_doc.md` 共鸣系(resonance)表格：删除dice_master/dice_harmony，新增dice_mastery
- [x] 3.3 更新 `all_buffs_doc.md` 绝境系(desperation)表格：删除sturdy
- [x] 3.4 修正 `all_buffs_doc.md` 中chromatic_frenzy描述（≥3色+20%/≤1色-10%，无变色副作用）
- [x] 3.5 修正 `all_buffs_doc.md` 中blood_thirst+battle_fury → blood_fury合并描述
- [x] 3.6 修正 `all_buffs_doc.md` 中combo_storm+combo_frenzy → combo_surge更新
- [x] 3.7 删除 `all_buffs_doc.md` 中deadline_walker条目（幽灵buff）
- [x] 3.8 修正debuff数值：score_cap(30%非40%)、attack_score_down(-20%非-15%)、fragile(每回合非偶数回合)
- [x] 3.9 更新 `all_buffs_doc.md` 统计数据：swarm 15→13, resonance 10→9, desperation 11→9, 总计调整
- [x] 3.10 更新稀有度分布：common 27→25, rare 26→27, epic 5→3

## 4. 更新测试

- [x] 4.1 更新swarm族测试，删除slime_attack_score_increase/slime_base_score_increase/slime_percent_score_increase相关测试，新增slime_kill_empower测试
- [x] 4.2 更新resonance族测试，删除dice_master/dice_harmony相关测试，新增dice_mastery测试
- [x] 4.3 更新desperation族测试，删除sturdy相关测试
- [x] 4.4 运行全部buff测试确认无回归

## 5. 验证

- [x] 5.1 在Godot编辑器中运行游戏，确认商店正常刷新不含已删除buff
- [x] 5.2 购买slime_kill_empower，验证击杀时正确计算1%/击杀倍率
- [x] 5.3 购买dice_mastery，验证≥2种+30%和≥3种+60%阶梯效果
- [x] 5.4 确认swarm/resonance/desperation族主在≥4 buff时正常激活
- [x] 5.5 确认无Lua错误或缺失脚本引用
