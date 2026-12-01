## 1. 配置文件更新

- [x] 1.1 更新 `config/buff.json` 中 `slime_plus_one` 条目：`buff_id` → `slime_tide`，`buff_name` → "史莱姆潮"，`buff_icon` → `res://images/buff_icon/slime_tide.png`，`buff_res` → `res://scripts/buff/slime_tide_buff.gd`，`buff_tooltip` → "生命上限+1，每回合多生成1个史莱姆"
- [x] 1.2 更新 `config/buff.json` 中 `slime_sum_score_increase` 条目：`buff_id` → `swarm_tithe`，`buff_name` → "潮涌贡奉"，`buff_icon` → `res://images/buff_icon/swarm_tithe.png`，`buff_res` → `res://scripts/buff/swarm_tithe_buff.gd`，`buff_tooltip` → "回合结束时，每有1个史莱姆，增加目标分数0.25%的分数"
- [x] 1.3 更新 `config/buff.json` 中 `slime_resonance` 条目：`buff_id` → `slime_rebirth`，`buff_name` → "史莱姆转生"，`buff_res` → `res://scripts/buff/slime_rebirth_buff.gd`，`buff_tooltip` → "每击杀1个史莱姆，30%概率生成1个新史莱姆（逐只独立判定）"

## 2. 图标文件重命名

- [x] 2.1 重命名 `images/buff_icon/slime_plus_one.png` → `images/buff_icon/slime_tide.png`（含对应 `.import` 文件）
- [x] 2.2 重命名 `images/buff_icon/slime_sum_score_increase.png` → `images/buff_icon/swarm_tithe.png`（含对应 `.import` 文件）
- [x] 2.3 执行 `godot_rescan_filesystem` 刷新Godot资源索引

## 3. Buff脚本文件重命名与内容更新

- [x] 3.1 重命名 `scripts/buff/slime_plus_one_buff.gd` → `scripts/buff/slime_tide_buff.gd`，内容不变（无内部字符串需修改）
- [x] 3.2 重命名 `scripts/buff/slime_sum_score_increase_buff.gd` → `scripts/buff/swarm_tithe_buff.gd`，更新内部字符串：`public_lock_array` 中的 `"slime_sum_score_increase_buff"` → `"swarm_tithe_buff"`
- [x] 3.3 重命名 `scripts/buff/slime_resonance_buff.gd` → `scripts/buff/slime_rebirth_buff.gd`，更新内部字符串：`public_lock_array` 中的 `"slime_resonance_buff"` → `"slime_rebirth_buff"`，注释 `"击杀增殖"` → `"史莱姆转生"`

## 4. 引用更新

- [x] 4.1 更新 `scripts/game_manager.gd` 第1003行：`buff_id` 匹配列表 `["slime_plus_one"]` → `["slime_tide"]`，注释同步更新

## 5. 测试文件更新

- [x] 5.1 更新 `test/scripts/buff/test_swarm_buffs.gd` 中的 `test_slime_plus_one_buff` 函数：函数名 → `test_slime_tide_buff`，buff_id → `slime_tide`，脚本路径 → `res://scripts/buff/slime_tide_buff.gd`，注释更新
- [x] 5.2 更新 `test/scripts/buff/test_swarm_buffs.gd` 中的 `test_slime_sum_score_increase_buff` 函数：函数名 → `test_swarm_tithe_buff`，buff_id → `swarm_tithe`，脚本路径 → `res://scripts/buff/swarm_tithe_buff.gd`，注释更新
- [x] 5.3 更新 `test/scripts/buff/test_swarm_buffs.gd` 中的 `test_slime_resonance_buff` 函数：函数名 → `test_slime_rebirth_buff`，buff_id → `slime_rebirth`，脚本路径 → `res://scripts/buff/slime_rebirth_buff.gd`，注释更新

## 6. 验证

- [x] 6.1 全局搜索旧名称 `slime_plus_one`（排除`power_slime_plus_one`）、`slime_sum_score_increase`、`slime_resonance`，确认无遗留引用
- [x] 6.2 运行swarm buff测试，确认全部通过
