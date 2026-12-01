## 1. 移除旧统一×1.5乘法系统

- [x] 1.1 移除buff_system.gd中`_apply_overlord_multiplier()`方法
- [x] 1.2 移除buff_system.gd中`do_buff()`末尾对`_apply_overlord_multiplier()`的调用
- [x] 1.3 移除game_manager.gd中vitality领主回血×1.5检查逻辑（2处：_on_potion_button_pressed和_check_stage_clear sustain）
- [x] 1.4 保留`_track_family_contribution()`和`family_accumulation`，供新领主效果查询

## 2. 新增叠层状态管理

- [x] 2.1 buff_system.gd新增`resonance_ramp: float = 0.0`实例变量
- [x] 2.2 buff_system.gd新增`combo_ramp: float = 0.0`实例变量
- [x] 2.3 buff_system.gd新增`increment_combo_ramp()`公共方法：若combo领主激活(连击系≥4)则combo_ramp=min(combo_ramp+0.03, 0.50)
- [x] 2.4 buff_system.gd在`_track_family_contribution()`中增加resonance叠层逻辑：若resonance领主激活且有正向贡献则resonance_ramp=min(resonance_ramp+0.05, 0.50)
- [x] 2.5 buff_system.gd在关卡重置逻辑中重置resonance_ramp和combo_ramp为0.0

## 3. 新增全局免死状态

- [x] 3.1 Current单例新增`has_death_immunity: bool = false`
- [x] 3.2 Current单例新增`death_immunity_used: bool = false`
- [x] 3.3 game_manager.gd死亡判定逻辑增加免死检查：若has_death_immunity且!death_immunity_used则消耗免死、HP=1、不死亡

## 4. 实现潮涌霸主(swarm_overlord) — 数量压制

- [x] 4.1 修改swarm_overlord_buff.gd的process_buff()：检查蜂群系≥4，计算bonus=roundi(accumulated × slime_count × 0.05)，追加到total_score
- [x] 4.2 swarm领主需要查询family_accumulation["swarm"]和Current中存活史莱姆数量

## 5. 实现金元帝国(gold_empire) — 金元洪流

- [x] 5.1 修改gold_empire_buff.gd的process_buff()：检查铸币系≥4，计算bonus=roundi(Current.gold × 0.20)，追加total_score，然后Current.gold += 2
- [x] 5.2 金元帝国buff时序从post_attack改为pre_enemy_turn（每回合结算时机）
- [x] 5.3 更新buff.json中gold_empire的buff_type从post_attack_buff改为pre_enemy_turn_buff

## 6. 实现共鸣霸主(resonance_overlord) — 共鸣叠加

- [x] 6.1 修改resonance_overlord_buff.gd的process_buff()：检查共鸣系≥4，计算bonus=roundi(accumulated × BuffSystem.resonance_ramp)，追加到total_score
- [x] 6.2 验证_track_family_contribution()中的resonance叠层增量逻辑正常工作

## 7. 实现连击霸主(combo_overlord) — 连击惯性

- [x] 7.1 修改combo_overlord_buff.gd的process_buff()：检查连击系≥4，计算bonus=roundi(accumulated × BuffSystem.combo_ramp)，追加到total_score
- [x] 7.2 combo_overlord_buff.gd的set_buff()中增加移动力+1逻辑
- [x] 7.3 combo_overlord_buff.gd的clear_buff()中增加移动力-1恢复逻辑
- [x] 7.4 game_manager.gd在玩家实际移动时调用BuffSystem.increment_combo_ramp()
- [x] 7.5 验证combo_ramp叠层正常累积和封顶

## 8. 实现绝境霸主(desperation_overlord) — 绝境求生

- [x] 8.1 修改desperation_overlord_buff.gd的process_buff()：检查绝境系≥4，计算bonus=roundi(accumulated × debuff_count × 0.08)，追加到total_score
- [x] 8.2 desperation_overlord_buff.gd的set_buff()中增加：若!Current.has_death_immunity则设置Current.has_death_immunity=true, Current.death_immunity_used=false
- [x] 8.3 需要获取当前debuff数量的方法（查询buff_system或Current中debuff计数）

## 9. 实现生机霸主(vitality_overlord) — 生机繁衍

- [x] 9.1 修改vitality_overlord_buff.gd的process_buff()为空（生机领主不参与得分维度）
- [x] 9.2 game_manager.gd回血流程中：检查vitality领主激活(get_family_count("vitality")>=4)，若激活则hero_max_hp += 2
- [x] 9.3 确认移除旧回血×1.5逻辑（已在1.3完成）

## 10. 删除荆棘护甲(thorn_armor)

- [x] 10.1 从config/buff.json中删除thorn_armor条目
- [x] 10.2 删除scripts/buff/thorn_armor_buff.gd文件
- [x] 10.3 搜索并移除所有thorn_armor引用（测试文件、文档等）

## 11. 更新数据与UI

- [x] 11.1 更新buff.json中6个领主的buff_tooltip描述为新的效果文本
- [x] 11.2 更新tooltip_formatter.gd中OVERLORD_EFFECTS常量为新效果描述
- [x] 11.3 更新all_buffs_doc.md中领主效果描述和荆棘护甲删除

## 12. 领主效果需要family_accumulation查询

- [x] 12.1 为使领主buff脚本能查询family_accumulation，需要在do_buff()中将family_accumulation作为参数传递给领主process_buff()，或提供公共查询方法
- [x] 12.2 设计方案：buff_system新增`get_family_accumulation(family: String) -> int`方法，返回最近一次do_buff()中该族的accumulated值

## 13. 测试更新

- [x] 13.1 重写test_buff_system.gd中领主乘法测试（移除_apply_overlord_multiplier测试）
- [x] 13.2 新增潮涌霸主数量压制测试（不同史莱姆数量的bonus计算）
- [x] 13.3 新增金元帝国金元洪流测试（金币增长+被动得分）
- [x] 13.4 新增共鸣叠层测试（叠层增量、封顶、重置）
- [x] 13.5 新增连击叠层测试（移动驱动增量、封顶、重置、移动力+1）
- [x] 13.6 新增绝境求生测试（免死授予与消耗、debuff增幅）
- [x] 13.7 新增生机繁衍测试（HP上限增长、无回血×1.5）
- [x] 13.8 更新各家族领主测试文件（test_swarm_buffs.gd等）

## 14. 集成验证

- [x] 14.1 验证6个领主在游戏内正常激活和生效
- [x] 14.2 验证叠层在新关卡开始时正确重置
- [x] 14.3 验证全局免死在跨关时正确消耗
- [x] 14.4 验证荆棘护甲删除后蜂群系领主激活不受影响
- [x] 14.5 验证所有领主tooltip显示正确
