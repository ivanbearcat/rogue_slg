## 1. 配置文件更新

- [x] 1.1 重写config/stage_info.json：12关全部按B+结构重写，包含新的stage_type分布、target_score、reward_coin、stage_type_icon，以及3个BOSS关的boss_id/boss_gate_type/boss_gate_count/boss_fixed_curses/boss_curse_count/boss_extra_elites字段
- [x] 1.2 移除stage_info.json中暴君BOSS(tyrant)的配置行

## 2. BOSS诅咒逻辑改造

- [x] 2.1 修改_spawn_boss_slime()：将硬编码的randi_range(1,2)诅咒逻辑替换为从stage_config读取boss_fixed_curses和boss_curse_count
- [x] 2.2 实现"先固定后随机"的诅咒施加顺序：先遍历boss_fixed_curses施加固定诅咒，再从debuff.json的severity="curse"池中（排除已施加的固定诅咒）随机抽取boss_curse_count个诅咒
- [x] 2.3 实现fallback逻辑：当stage_config缺少boss_fixed_curses时默认为[]，缺少boss_curse_count时默认为1
- [x] 2.4 实现随机去重：随机抽取诅咒时排除已在boss_fixed_curses中的debuff_id，且随机抽取的诅咒之间不重复

## 3. 验证与测试

- [ ] 3.1 手动测试3个BOSS关的诅咒施加：关4(1随机)、关8(2随机)、关12(1固定+2随机)
- [ ] 3.2 手动测试4个精英关(3/7/10/11)各施加1个随机诅咒，逻辑不变
- [ ] 3.3 验证普通关(1/2/5/6/9)不生成精英或BOSS
- [ ] 3.4 验证分数曲线合理性：每关目标分数可达成
- [ ] 3.5 验证金币经济：12关总收入68金，可购买足够buff应对诅咒

## 4. 文档同步

- [x] 4.1 更新GAMEPLAY_DESIGN_CURRENT.md中的关卡表(§十二)和游戏流程总览(§十七)
- [x] 4.2 更新openspec/specs/data-driven-stage-type/spec.md中的关卡类型分布
- [x] 4.3 更新openspec/specs/boss-differentiation/spec.md中的BOSS配置和分数曲线
