## 1. 配置数据更新

- [x] 1.1 更新 `config/stage_info.json`：替换全部12行数据，包含新的stage_type（普通/精英/BOSS）、target_score（200→300→450→650→900→1300→1900→2800→4000→5500→7500→11000）、reward_coin（3/5/8/3/5/10/3/5/12/5/5/15），BOSS关新增boss_id/boss_gate_type/boss_gate_count/boss_debuff_ids/boss_extra_elites字段
- [x] 1.2 确认 `res://images/enemy_icon/elite.png` 存在（已确认存在）

## 2. 数据驱动关卡类型判断

- [x] 2.1 在 `_on_stage_clear_button_pressed()` 中（game_manager.gd约1685行），将硬编码的 `if Current.count_stage in [3, 6, 9]` 和 `if Current.count_stage == 12` 替换为：遍历stage_info_json_data找到当前关配置行，根据stage_type字段判断调用_spawn_elite_slime()或_spawn_boss_slime(current_stage_info)
- [x] 2.2 确保关卡切换时的配置查询逻辑与1665行的target_score/difficulty_icon设置共享同一个查找结果，避免重复遍历
- [x] 2.3 确保stage_type字段缺失时默认为"普通"，不生成精英或BOSS

## 3. BOSS差异化生成逻辑

- [x] 3.1 修改 `_spawn_boss_slime()` 函数签名，添加 `stage_config: Dictionary = {}` 参数
- [x] 3.2 在函数内部，将硬编码的BOSS门槛改为从stage_config读取：`boss_gate_type` 使用stage_config.get("boss_gate_type", Current.BOSS_GATE_TYPES.pick_random())，`boss_gate_count` 使用stage_config.get("boss_gate_count", Current.BOSS_GATE_COUNT)
- [x] 3.3 修改BOSS debuff应用逻辑：从boss_debuff_ids列表逐个查找，先查boss_debuff_json_data（按debuff_id匹配），未找到则查debuff_json_data（按debuff_id匹配），对boss_debuff_ids中的每个ID都应用1个debuff
- [x] 3.4 在BOSS史莱姆生成和debuff应用之后，根据boss_extra_elites值（stage_config.get("boss_extra_elites", 0)）调用_spawn_elite_slime()相应次数，每次await完成后再调用下一次

## 4. 验证与测试

- [x] 4.1 运行游戏，测试关1-3（Ante 1：普通→精英→守门人BOSS），确认关卡类型判断正确、守门人BOSS门槛为对子3、debuff为禁用随机1点数
- [x] 4.2 测试关4-6（Ante 2：普通→精英→变色龙BOSS），确认变色龙BOSS门槛为同色3、debuff为颜色混乱
- [x] 4.3 测试关7-9（Ante 3：普通→精英→暴君BOSS），确认暴君BOSS门槛为同对2、debuff为得分上限、额外1个精英史莱姆
- [x] 4.4 测试关10-12（Ante 4：精英→精英→混沌王BOSS），确认混沌王BOSS门槛为同顺3、2个BOSS debuff、2个额外精英史莱姆
- [x] 4.5 验证分数曲线：每关target_score正确设置，无2倍以上单关跳跃
- [x] 4.6 验证金币奖励：普通关3、精英关5、BOSS关8/10/12/15正确显示
- [x] 4.7 验证商店：每关结束后商店仍然正常出现
- [x] 4.8 验证UI：difficulty_icon显示正确的normal.png/elite.png/boss.png，tooltip显示"普通"/"精英"/"BOSS"