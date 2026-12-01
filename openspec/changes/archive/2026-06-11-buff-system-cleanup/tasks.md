## 1. 删除冗余Buff脚本和数据

- [x] 1.1 从buff.json中删除slime_attack_score_increase条目
- [x] 1.2 删除scripts/buff/slime_attack_score_increase_buff.gd脚本
- [x] 1.3 删除images/buff_icon/slime_attack_score_increase.png图标
- [x] 1.4 从buff.json中删除kill_combo条目
- [x] 1.5 删除scripts/buff/kill_combo_buff.gd脚本
- [x] 1.6 删除images/buff_icon/kill_combo.png图标
- [x] 1.7 从buff.json中删除kill_multiplier条目
- [x] 1.8 删除scripts/buff/kill_multiplier_buff.gd脚本
- [x] 1.9 删除images/buff_icon/kill_multiplier.png图标
- [x] 1.10 从buff.json中删除combo_storm和combo_frenzy条目
- [x] 1.11 删除scripts/buff/combo_storm_buff.gd和combo_frenzy_buff.gd脚本
- [x] 1.12 删除images/buff_icon/combo_storm.png和combo_frenzy.png图标
- [x] 1.13 从buff.json中删除blood_thirst和battle_fury条目
- [x] 1.14 删除scripts/buff/blood_thirst_buff.gd和battle_fury_buff.gd脚本
- [x] 1.15 删除images/buff_icon/blood_thirst.png和battle_fury.png图标
- [x] 1.16 从buff.json中删除deadline_walker条目
- [x] 1.17 删除scripts/buff/deadline_walker_buff.gd脚本
- [x] 1.18 删除images/buff_icon/deadline_walker.png图标

## 2. 新增替代Buff脚本和数据

- [x] 2.1 创建scripts/buff/combo_surge_buff.gd（连续得分回合叠层+7%，上限30%）
- [x] 2.2 在buff.json中添加combo_surge条目（buff_id/combo/post_hero_move/price=8）
- [x] 2.3 创建combo_surge图标（复用或新建images/buff_icon/combo_surge.png）
- [x] 2.4 创建scripts/buff/blood_fury_buff.gd（阈值-5+溢出保留）
- [x] 2.5 在buff.json中添加blood_fury条目（buff_id/vitality/post_hero_move/price=10）
- [x] 2.6 创建blood_fury图标（复用或新建images/buff_icon/blood_fury.png）

## 3. 简化chromatic_frenzy

- [x] 3.1 修改scripts/buff/chromatic_frenzy_buff.gd：去掉变色副作用，改为≥3色+20%/≤1色-10%
- [x] 3.2 更新buff.json中chromatic_frenzy条目的buff_tooltip描述

## 4. 合并同质化Debuff

- [x] 4.1 创建scripts/buff/disable_points_buff.gd（参数化，从data.disabled_points读取禁用点数列表）
- [x] 4.2 创建scripts/buff/disable_dice_type_buff.gd（参数化，从data.disabled_types读取禁用骰型列表）
- [x] 4.3 重构debuff.json：删除6个disable_one~six独立条目，替换为参数化禁用点数条目（normal: 1-2种, curse: 3+种）
- [x] 4.4 重构debuff.json：删除5个disable_duizi~tongshun独立条目，替换为参数化禁用骰型条目（normal: 1种, curse: 2+种）
- [x] 4.5 删除6个旧脚本：disable_one~six_buff.gd
- [x] 4.6 删除5个旧脚本：disable_duizi~tongshun_buff.gd
- [x] 4.7 删除11个旧图标：images/enemy_icon/disable_one~six.png + disable_duizi~tongshun.png
- [x] 4.8 创建2个新图标：images/enemy_icon/disable_points.png + disable_dice_type.png

## 5. 清理硬编码引用

- [x] 5.1 清理game_manager.gd中battle_fury引用（L1210附近is_buff_registered检查）
- [x] 5.2 清理game_manager.gd中blood_thirst引用（L1195附近get_buffs_by_tag检查），改为blood_fury
- [x] 5.3 清理game_manager.gd中deadline_walker相关逻辑
- [x] 5.4 清理current.gd中deadline_walker_active变量及其所有引用
- [x] 5.5 清理current.gd中iron_stomach_reduction变量（如deadline_walker删除后不再需要）— 保留iron_stomach_reduction
- [x] 5.6 更新game_manager.gd中回血阈值计算逻辑：blood_thirst→blood_fury，battle_fury溢出保留→blood_fury溢出保留
- [x] 5.7 检查并更新stage_info.json中boss_fixed_curses对旧debuff_id的引用 — 无引用，无需修改

## 6. BuffSystem数据驱动重构

- [x] 6.1 重构buff_system.gd：声明pipelines字典，初始化5个时序×4个生命周期的空数组
- [x] 6.2 实现通用set_buff(timing, buff, lifecycle)和do_buff(timing)方法
- [x] 6.3 实现_process_pipeline(pipeline)统一处理ONCE→STAGE→ALWAYS→ELITE+族主乘法
- [x] 6.4 将原有set_pre_attack_buff等10个public方法改为wrapper委托到通用方法
- [x] 6.5 将原有do_pre_attack_buff等5个public方法改为wrapper委托到通用方法
- [x] 6.6 更新clear_stage_buff()遍历pipelines中所有时序的STAGE数组
- [x] 6.7 更新get_family_count/get_buffs_by_tag/is_buff_registered等查询API从pipelines中扫描
- [x] 6.8 删除20个独立数组声明（pre_attack_buff_once等）和旧的内联do/set逻辑

## 7. 更新测试

- [x] 7.1 更新test/scripts/buff/test_combo_buffs.gd：删除kill_combo/combo_storm/combo_frenzy测试，添加combo_surge测试
- [x] 7.2 更新test/scripts/buff/test_vitality_buffs.gd：删除blood_thirst/battle_fury/deadline_walker测试，添加blood_fury测试
- [x] 7.3 更新test/scripts/buff/test_debuffs.gd：删除11个旧disable测试，添加disable_points和disable_dice_type测试
- [x] 7.4 更新test/scripts/buff/test_swarm_buffs.gd：删除slime_attack_score_increase/kill_multiplier测试
- [x] 7.5 更新test/scripts/buff/test_buff_system.gd：验证数据驱动管线API正确性

## 8. 验证与回归

- [x] 8.1 运行全部buff测试确认通过
- [x] 8.2 在编辑器中运行游戏，验证商店正常显示/购买buff
- [x] 8.3 验证族主激活条件：swarm/combo/vitality家族删buff后仍>=4成员
- [x] 8.4 验证参数化debuff在elite/boss战斗中正确生效
- [x] 8.5 验证chromatic_frenzy简化后≥3色+20%/≤1色-10%正确
- [x] 8.6 验证combo_surge叠层+7%/上限30%正确
- [x] 8.7 验证blood_fury阈值-5+溢出保留正确
