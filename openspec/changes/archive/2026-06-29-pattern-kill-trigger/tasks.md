## 1. 新增 Current.pattern_kill_sum 变量

- [x] 1.1 `current.gd`: 在 `slime_die_sum` 旁新增 `var pattern_kill_sum: int`，注释"凑成骰型的史莱姆击杀数"
- [x] 1.2 `game_manager.gd`: 在 `Current.slime_die_sum = 0`（line 403）旁新增 `Current.pattern_kill_sum = 0`

## 2. skill_system.gd 计算逻辑

- [x] 2.1 将 `slime_color_dict` 从精英门槛检查的局部作用域提取到 `skill_attack()` 函数开头
- [x] 2.2 在史莱姆死亡循环中新增 `Current.pattern_kill_sum = 0` 初始化
- [x] 2.3 在史莱姆死亡循环中新增消耗匹配逻辑：对每个被击杀的史莱姆，构建 `[slime_color, slime_point]`，在 `scored_dice_info` 副本中查找并消耗，匹配到则 `pattern_kill_sum += 1`

## 3. Buff 脚本修改

- [x] 3.1 `kill_score_empower_buff.gd`: 将 `Current.slime_die_sum` 替换为 `Current.pattern_kill_sum`
- [x] 3.2 `kill_base_boost_buff.gd`: 将 `Current.slime_die_sum` 替换为 `Current.pattern_kill_sum`

## 4. buff.json 描述更新

- [x] 4.1 击杀增幅 tooltip: `"每击杀1个史莱姆，随机骰型倍率+3%"` → `"每击杀1个凑成骰型的史莱姆，随机骰型倍率+3%"`
- [x] 4.2 击杀强化 tooltip: `"每击杀1个史莱姆，随机1个点数基础分+1"` → `"每击杀1个凑成骰型的史莱姆，随机1个点数基础分+1"`

## 5. 测试同步

- [x] 5.1 `mock_current.gd`: 新增 `var pattern_kill_sum: int = 0`，并在 `reset()` 中清零
- [x] 5.2 `buff_test_helper.gd`: 新增 `var pattern_kill_sum: int = 0`，并在 reset 中清零
- [x] 5.3 `buff_test_runner.gd`: 在状态保存/恢复中增加 `pattern_kill_sum`
