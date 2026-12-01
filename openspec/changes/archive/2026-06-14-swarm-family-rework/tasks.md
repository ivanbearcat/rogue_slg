## 1. 蜂群→潮涌 显示层替换

- [x] 1.1 修改 `scripts/tooltip_formatter.gd`：FAMILY_NAMES 中 `"swarm": "蜂群"` → `"swarm": "潮涌"`；OVERLORD_EFFECTS 中 `"swarm": "每有1个存活史莱姆，蜂群系得分额外+5%"` → `"swarm": "每有1个史莱姆存活，以这次得分为基础，额外增加3%倍率的分数"`
- [x] 1.2 修改 `config/buff.json`：swarm_overlord 条目的 `buff_tooltip` 中"蜂群系得分额外+5%"→"每有1个史莱姆存活，以这次得分为基础，额外增加3%倍率的分数"
- [x] 1.3 修改 `scripts/buff/swarm_overlord_buff.gd`：注释中"蜂群系得分额外+5%"→"潮涌系得分3%/只"
- [x] 1.4 修改 `test/scripts/buff/test_swarm_buffs.gd`：注释中"蜂群系"→"潮涌系"

## 2. 潮涌霸主效果重写

- [x] 2.1 重写 `scripts/buff/swarm_overlord_buff.gd` 的 `process_buff()`：将 `accumulated × slime_count × 0.05` 改为 `once_total_score × slime_count × 0.03`，移除对 `BuffSystem.get_family_accumulation("swarm")` 的依赖，直接使用 `Current.once_total_score` 和 `Current.all_enemy_array` 中的有效史莱姆数量
- [x] 2.2 更新 `config/buff.json` 中 swarm_overlord 的 `buff_tooltip` 为"潮涌系Buff≥4时自动激活，每有1个史莱姆存活，以这次得分为基础，额外增加3%倍率的分数"

## 3. 史莱姆共鸣效果重写（击杀增殖）

- [x] 3.1 在 `scripts/game_manager.gd` 中新增公开方法 `spawn_slime_at_random_grid(count: int)`：查找可用空位、clamp到可用数量、实例化史莱姆场景、add_child到enemys节点、await process_frame确保注册、触发骰子动画并await 1秒
- [x] 3.2 重写 `scripts/buff/slime_resonance_buff.gd` 的 `process_buff()`：读取 `Current.slime_die_sum`，逐只独立30%概率判定，累计成功数调用 `game_manager.spawn_slime_at_random_grid(spawn_count)`，die_sum为0时不执行任何操作
- [x] 3.3 更新 `config/buff.json` 中 slime_resonance 条目：`buff_name` → "击杀增殖"，`buff_tooltip` → "每击杀1个史莱姆，30%概率生成1个新史莱姆"，tags更新为 `["on_kill", "slime_count", "linear", "aggression", "common"]`

## 4. 测试验证

- [x] 4.1 更新 `test/scripts/buff/test_swarm_buffs.gd` 中 slime_resonance 和 swarm_overlord 的测试断言，匹配新效果逻辑
- [x] 4.2 运行buff测试套件，确认所有测试通过
