## 1. HP系统核心变量

- [x] 1.1 在 `scripts/autoload/current.gd` 中新增 `player_hp: int = 5`、`max_hp: int = 5`、`life_slime_spawned_this_stage: bool = false` 变量
- [x] 1.2 在 `current.gd` 的 `player_hp` setter 中添加溢出处理（不超过max_hp）和UI更新逻辑
- [x] 1.3 在 `current.gd` 的 `max_hp` setter 中添加UI更新逻辑
- [x] 1.4 在 `current.gd` 的等级相关逻辑中，添加每5级max_hp+1和player_hp+1的成长机制

## 2. HP扣血逻辑

- [x] 2.1 在 `scripts/game_manager.gd` 中新增 `_apply_hp_damage()` 函数，根据场上史莱姆数量（排除生命史莱姆）按阶梯扣血
- [x] 2.2 在 `_turn_process()` 中，在攻击结算后、下一回合玩家行动前调用 `_apply_hp_damage()`
- [x] 2.3 修改 `_pre_hero_turn_begin()` 中的失败条件：将 `count_round > 10` 改为 `player_hp <= 0`
- [x] 2.4 修改 `_check_stage_clear()` 中的胜利条件：移除 `count_round <= 10` 限制，改为仅检查 `total_score >= target_score`
- [x] 2.5 在 `_apply_hp_damage()` 中，当HP扣减导致 `player_hp <= 3` 且 `life_slime_spawned_this_stage == false` 时，调用生命史莱姆生成逻辑

## 3. 生命史莱姆

- [x] 3.1 在 `scripts/slime_small.gd` 中新增 `is_life_slime: bool = false` 属性
- [x] 3.2 在 `scripts/game_manager.gd` 中新增 `_create_life_slime()` 函数，将1只普通史莱姆转化为生命史莱姆（设置粉色边框 `Color(1.0, 0.4, 0.7)`、`is_high_light=true`、`is_life_slime=true`）
- [x] 3.3 在史莱姆击杀逻辑中，当 `is_life_slime == true` 时，执行 `Current.player_hp += 3`（受max_hp限制）
- [x] 3.4 在关卡切换时重置 `Current.life_slime_spawned_this_stage = false`
- [x] 3.5 在HP扣血计数中排除生命史莱姆（`is_life_slime == true` 的史莱姆不计入场上数量）

## 4. 回合系统适配

- [x] 4.1 修改 `current.gd` 中 `count_round` 的 setter，移除回合数>10时的限制逻辑，允许回合数继续递增
- [x] 4.2 修改 `_turn_process()` 中的回合船动画逻辑，当 `count_round > 10` 时不触发船动画
- [x] 4.3 修改 `scripts/buff/turn_plus_one_buff.gd`，将"第一回合不增加回合数"改为"第一回合不扣血"
- [x] 4.4 保留 `late_bloom_buff.gd` 的"回合≥7时+25%"逻辑不变
- [x] 4.5 保留后期回合（8-10回合）史莱姆翻倍和危险提示逻辑不变

## 5. 过关奖励和商店

- [x] 5.1 修改 `_check_stage_clear()` 中的过关奖励计算：将 `10 - count_round` 金币改为 `Current.player_hp` 金币
- [x] 5.2 修改过关结算UI中对应的金币显示标签
- [x] 5.3 在商店中新增"生命药水"按钮：3金币→+2HP，复用现有商店按钮UI模式
- [x] 5.4 实现生命药水的购买逻辑和HP恢复效果

## 6. UI实现

- [x] 6.1 在游戏场景中隐藏回合船节点（`ship.visible = false`）
- [x] 6.2 在回合船位置新增心形血条控件，显示当前HP/max_hp的心形图标
- [x] 6.3 实现心形血条的动态更新：HP变化时刷新填充/空心状态
- [x] 6.4 实现HP变化的视觉反馈：扣血时红色闪烁/抖动，回血时绿色发光
- [x] 6.5 保留回合数标签 `turn_label` 的显示，移除 `turn_coin_label`（剩余回合金币显示）

## 7. 验证

- [ ] 7.1 运行游戏，验证初始HP为5，心形血条正确显示5颗心
- [ ] 7.2 验证回合结束时根据场上史莱姆数量正确扣血
- [ ] 7.3 验证HP≤0时游戏结束（不再因回合数>10结束）
- [ ] 7.4 验证HP≤3时生命史莱姆出现，击杀后+3HP
- [ ] 7.5 验证每关只触发1次生命史莱姆，过关后重置
- [ ] 7.6 验证升级时+1HP，每5级max_hp+1且HP+1
- [ ] 7.7 验证过关奖励使用剩余HP计算金币
- [ ] 7.8 验证商店生命药水购买和回血效果
- [ ] 7.9 验证回合数超过10后游戏正常继续
- [ ] 7.10 验证turn_plus_one_buff改为"第一回合不扣血"
