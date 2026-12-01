## 1. 基础设施：drop_slot_consumed_this_turn标记

- [x] 1.1 在`scripts/autoload/current.gd`中新增`_drop_slot_consumed_this_turn: bool = false`和对应的`drop_slot_consumed_this_turn`属性（getter/setter）
- [x] 1.2 在`scripts/skill_system.gd`的`_process_dropped_dice()`中，当掉落格子骰子参与计分时（在scored_dice中）设置`Current.drop_slot_consumed_this_turn = true`
- [x] 1.3 在`scripts/game_manager.gd`的回合开始流程中重置`Current.drop_slot_consumed_this_turn = false`（与其他per-turn重置操作并列）

## 2. free_refresh_one_times和tax_collector去掉coin tag

- [x] 2.1 修改`config/buff.json`中`free_refresh_one_times`的tags，从`["on_buy", "coin", "static", "economy", "common"]`改为`["on_buy", "static", "economy", "common"]`
- [x] 2.2 修改`config/buff.json`中`tax_collector`的tags，从`["on_buy", "coin", "ramping", "economy", "common"]`改为`["on_buy", "ramping", "economy", "common"]`

## 3. drop_hunter改为消耗触发

- [x] 3.1 修改`config/buff.json`中`drop_hunter`的`buff_type`从`"pre_attack_buff"`改为`"post_attack_buff"`
- [x] 3.2 修改`config/buff.json`中`drop_hunter`的`buff_tooltip`为"消耗了掉落格子的骰子，以这次得分为基础，额外增加20%倍率的分数"
- [x] 3.3 修改`config/buff.json`中`drop_hunter`的tags从`["on_attack", "movement", "threshold", "aggression", "common"]`改为`["on_attack", "drop_slot", "threshold", "aggression", "common"]`
- [x] 3.4 重写`scripts/buff/drop_hunter_buff.gd`：条件从`Current.drop_slot_dice != null`改为`Current.drop_slot_consumed_this_turn`，时序已通过buff.json配置自动切换

## 4. slime_explosion改到潮涌系并调整算法

- [x] 4.1 修改`config/buff.json`中`slime_explosion`的`family`从`"hunt"`改为`"swarm"`
- [x] 4.2 修改`config/buff.json`中`slime_explosion`的`buff_tooltip`为"攻击后，每有3只存活史莱姆，以这次得分为基础，额外增加10%倍率的分数"
- [x] 4.3 修改`config/buff.json`中`slime_explosion`的tags从`["on_attack", "slime_count", "threshold", "aggression", "rare"]`改为`["on_attack", "slime_count", "linear", "aggression", "rare"]`
- [x] 4.4 修改`scripts/buff/slime_explosion_buff.gd`：算法从`floor(slime_count/5) * 0.20`改为`floor(slime_count/3) * 0.10`

## 5. 测试更新

- [x] 5.1 更新`test/scripts/buff/test_combo_buffs.gd`中drop_hunter相关测试用例（时序和触发条件变更）
- [x] 5.2 更新`test/scripts/buff/test_swarm_buffs.gd`中slime_explosion相关测试用例（算法和族系变更）
- [x] 5.3 更新`test/scripts/buff/buff_test_helper.gd`和`test/scripts/buff/mock_current.gd`中添加`drop_slot_consumed_this_turn`字段
- [x] 5.4 运行buff测试套件确认全部通过
