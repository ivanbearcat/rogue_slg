## 1. 配置文件修改 (buff.json / debuff.json)

- [x] 1.1 在buff.json中删除crisis_power条目
- [x] 1.2 在buff.json中将swarm_heart条目替换为slime_split（buff_id: "slime_split", buff_name: "史莱姆分裂", buff_res: "res://scripts/buff/slime_split_buff.gd", buff_tooltip: "每关史莱姆出生后，每个都有15%的概率分裂出一个新的史莱姆", buff_type: "pre_hero_turn_buff", family: "swarm"）
- [x] 1.3 在buff.json中新增swarm_call条目（buff_id: "swarm_call", buff_name: "潮涌呼唤", buff_res: "res://scripts/buff/swarm_call_buff.gd", buff_type: "pre_hero_turn_buff", family: "swarm", buff_price: 4）
- [x] 1.4 在buff.json中修改slime_tide条目的buff_tooltip为"生命>50%时，下回合多生成1个史莱姆"
- [x] 1.5 在buff.json中新增drop_type_boost条目（buff_id: "drop_type_boost", buff_name: "掉落进化", buff_res: "res://scripts/buff/drop_type_boost_buff.gd", buff_type: "post_attack_buff", family: "evolution", buff_price: 4）
- [x] 1.6 在buff.json中新增random_base_boost条目（buff_id: "random_base_boost", buff_name: "随机强化", buff_res: "res://scripts/buff/random_base_boost_buff.gd", buff_type: "pre_hero_turn_buff", family: "evolution", buff_price: 3）
- [x] 1.7 在buff.json中新增random_type_boost条目（buff_id: "random_type_boost", buff_name: "随机蜕变", buff_res: "res://scripts/buff/random_type_boost_buff.gd", buff_type: "pre_hero_turn_buff", family: "evolution", buff_price: 3）
- [x] 1.8 在buff.json中将slime_kill_empower重命名为kill_score_empower（buff_id: "kill_score_empower", buff_name: "击杀增幅", buff_res: "res://scripts/buff/kill_score_empower_buff.gd"）
- [x] 1.9 在buff.json中将drop_bonus重命名为drop_base_boost（buff_id: "drop_base_boost", buff_name: "掉落强化", buff_res: "res://scripts/buff/drop_base_boost_buff.gd"）
- [x] 1.10 在buff.json中将kill_base_score_up重命名为kill_base_boost（buff_id: "kill_base_boost", buff_name: "击杀强化", buff_res: "res://scripts/buff/kill_base_boost_buff.gd"）
- [x] 1.11 在debuff.json中删除current_score_down的pre_hero_turn时序版本条目（保留pre_enemy_turn版本）

## 2. 新增脚本文件

- [x] 2.1 创建scripts/buff/slime_split_buff.gd — 继承Buff，pre_hero_turn时序，process_buff中遍历Current.all_enemy_array，每个史莱姆15%概率调用game_manager.spawn_slime_at_random_grid(1)
- [x] 2.2 创建scripts/buff/swarm_call_buff.gd — 继承Buff，pre_hero_turn时序，process_buff中检测Current.all_enemy_array.size() < 3时Current.swarm_call_pending += 1
- [x] 2.3 创建scripts/buff/drop_type_boost_buff.gd — 继承Buff，post_attack时序，process_buff中根据Current.dropped_dice_count，每掉落1个骰子随机1个骰型倍率+6%，调用game_manager._update_multiplier_dict同步
- [x] 2.4 创建scripts/buff/random_base_boost_buff.gd — 继承Buff，pre_hero_turn时序，process_buff中30%概率随机1个点数基础分+2
- [x] 2.5 创建scripts/buff/random_type_boost_buff.gd — 继承Buff，pre_hero_turn时序，process_buff中30%概率随机1个骰型倍率+4%，调用game_manager._update_multiplier_dict同步
- [x] 2.6 创建scripts/buff/kill_score_empower_buff.gd — 复制slime_kill_empower_buff.gd逻辑，更新public_lock_array中的锁名为"kill_score_empower_buff"
- [x] 2.7 创建scripts/buff/drop_base_boost_buff.gd — 复制drop_bonus_buff.gd逻辑，更新public_lock_array中的锁名为"drop_base_boost_buff"
- [x] 2.8 创建scripts/buff/kill_base_boost_buff.gd — 复制kill_base_score_up_buff.gd逻辑，更新public_lock_array中的锁名为"kill_base_boost_buff"

## 3. 修改现有脚本

- [x] 3.1 修改scripts/buff/slime_tide_buff.gd — set_buff中移除Current.max_hp += 1和Current.player_hp += 1；新增process_buff检测Current.player_hp > Current.max_hp * 0.5时Current.slime_tide_pending += 1
- [x] 3.2 修改game_manager.gd — 在Current autoload或game_manager初始化中新增Current.slime_tide_pending = 0和Current.swarm_call_pending = 0变量；在史莱姆生成流程中读取并消耗slime_tide_pending和swarm_call_pending标记；在关卡初始化时重置这两个变量

## 4. 删除旧文件

- [x] 4.1 删除scripts/buff/crisis_power_buff.gd
- [x] 4.2 删除scripts/buff/swarm_heart_buff.gd
- [x] 4.3 删除scripts/buff/slime_kill_empower_buff.gd
- [x] 4.4 删除scripts/buff/drop_bonus_buff.gd
- [x] 4.5 删除scripts/buff/kill_base_score_up_buff.gd
- [x] 4.6 删除对应的.uid文件（如有）

## 5. Current变量新增与初始化

- [x] 5.1 在Current autoload中新增变量: slime_tide_pending: int = 0, swarm_call_pending: int = 0
- [x] 5.2 在game_manager的关卡初始化流程中重置slime_tide_pending和swarm_call_pending为0
- [x] 5.3 在game_manager的史莱姆生成流程中，读取slime_tide_pending和swarm_call_pending值，额外生成对应数量史莱姆后重置为0

## 6. 验证

- [x] 6.1 运行游戏，确认所有新增buff可在商店正常购买和注册
- [x] 6.2 验证slime_split效果：场上史莱姆15%概率分裂
- [x] 6.3 验证swarm_call效果：史莱姆<3时下回合多生成1个
- [x] 6.4 验证slime_tide效果：HP>50%时下回合多生成1个，不再增加生命上限
- [x] 6.5 验证drop_type_boost效果：掉落骰子时骰型倍率+6%
- [x] 6.6 验证random_base_boost效果：30%概率基础分+2
- [x] 6.7 验证random_type_boost效果：30%概率骰型倍率+4%
- [x] 6.8 验证重命名buff功能正常（kill_score_empower/drop_base_boost/kill_base_boost）
- [x] 6.9 验证crisis_power已完全删除
- [x] 6.10 验证current_score_down仅保留pre_enemy_turn时序
- [x] 6.11 验证tax_collector无派系（不影响任何家族计数）
