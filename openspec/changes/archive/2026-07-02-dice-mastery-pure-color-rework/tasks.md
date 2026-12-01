## 1. 重写 dice_mastery_buff.gd 的 process_buff()

- [x] 1.1 将 `process_buff()` 的判定逻辑从读取 `Current.dice_type_count` 改为遍历 `Current.all_enemy_array`，筛选 `enemy_grid_index in Current.skill_attack_range` 的史莱姆，用颜色映射字典 `{"slime_small": "green", "slime_small_red": "red", "slime_small_yellow": "yellow", "slime_small_blue": "blue"}` 和 `Tools.fetch_slime_scene()` 按颜色统计数量，取最大同色组数量
- [x] 1.2 实现三档阶梯判定：最大同色数 ≥5 → bonus_percent = 0.50；≥4 → 0.30；≥3 → 0.15；否则不触发
- [x] 1.3 触发时计算 `add_num = int(Current.once_total_score * bonus_percent)`，追加 `Current.public_lock_array` 中 `"dice_mastery_buff"`，显示 `EffectManager.float_number_effect(add_num)` 和 `EffectManager.buff_pop_effect(buff_texture)`，`await Tools.time_sleep(1)` 后加到 `Current.total_score` 并从 `public_lock_array` 移除锁
- [x] 1.4 保留 `set_buff()` 和 `clear_buff()` 原有实现不变

## 2. 更新 config/buff.json

- [x] 2.1 将 `dice_mastery` 条目的 `buff_name` 从 `"骰型精通"` 改为 `"纯色精通"`
- [x] 2.2 将 `buff_tooltip` 从 `"一次攻击触发≥2种骰型+20%，≥3种+40%"` 改为 `"击杀的史莱姆中同色≥3只+15%，≥4只+30%，≥5只+50%"`

## 3. 重写测试 test_dice_mastery_buff

- [x] 3.1 在 `test/scripts/buff/test_resonance_buffs.gd` 中重写 `test_dice_mastery_buff` 用例：移除对 `Current.dice_type_count` 的 mock，改用 `add_slime_in_range` 设置攻击范围内的同色史莱姆
- [x] 3.2 添加场景：同色≥5只 → +50%（验证 `int(once * 0.50)`）
- [x] 3.3 添加场景：同色=4只 → +30%（验证 `int(once * 0.30)`）
- [x] 3.4 添加场景：同色=3只 → +15%（验证 `int(once * 0.15)`）
- [x] 3.5 添加场景：同色=2只 → 不触发（验证 `total_score` 不变）
- [x] 3.6 添加场景：混合色（3蓝+2绿）→ 取蓝色3只 → +15%
- [x] 3.7 添加场景：攻击范围内无史莱姆 → 不触发

## 4. 验证

- [x] 4.1 在 Godot 编辑器中运行 `test_resonance_buffs` 测试套件，确认 `test_dice_mastery_buff` 全部通过
- [x] 4.2 运行完整的 resonance 家族测试，确认其他 buff 测试未受影响
- [x] 4.3 检查 Godot 编辑器无脚本错误（`get_errors`）
