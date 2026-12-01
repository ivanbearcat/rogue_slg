## 1. 修复 swarm_call 时序配置

- [x] 1.1 在 `config/buff.json` 中将 `swarm_call` 条目的 `buff_type` 从 `"pre_hero_turn_buff"` 改为 `"pre_enemy_turn_buff"`（1 行值变更）
- [x] 1.2 确认 `swarm_call_buff.gd` 的 `set_buff()` 中 `all_enemy_array.size() < 3` 立即 pending 逻辑保留不变（购买快捷路径）
- [x] 1.3 确认 `swarm_call_buff.gd` 的 `process_buff()` 中 `< 3` 检查 + `swarm_call_pending += 1` + `buff_pop_effect` 逻辑保留不变（时序变更后此逻辑现在在 `_turn_process` 之前执行）

## 2. 实现霸主 buff 自动注册

- [x] 2.1 在 `scripts/game_manager.gd` 的 `_set_buff()` 函数末尾（现有 `set_meta` 逻辑之后），追加同族霸主自动注册逻辑：取 `buff.family`，若非空则 `BuffSystem.get_family_count(family)` 检查是否 >= 4
- [x] 2.2 若 count >= 4，遍历 `buff_json_data` 查找 `family == buff.family` 且 `auto_activate == true` 的霸主条目
- [x] 2.3 对找到的霸主条目，先 `BuffSystem.is_buff_registered(buff_id)` 去重检查，已注册则跳过
- [x] 2.4 未注册则 `load(buff_row["buff_res"]).new(buff_row, self)` 实例化，`BuffSystem.set_post_attack_buff(overlord, BuffSystem.buff_type.ALWAYS)` 注册（内部自动调用 `overlord.set_buff()`）
- [x] 2.5 用 `godot_validate_script` 校验 `game_manager.gd` 无语法错误

## 3. BuffSystem 新增 get_family_buffs 方法

- [x] 3.1 在 `scripts/autoload/buff_system.gd` 的 `get_family_count` 方法之后，新增 `func get_family_buffs(family_name: String) -> Array:`，遍历所有时序和生命周期的 pipeline 数组，收集 `buff.family == family_name` 的实例到结果数组并返回
- [x] 3.2 用 `godot_validate_script` 校验 `buff_system.gd` 无语法错误

## 4. 霸主 buff 追加同族闪烁逻辑

- [x] 4.1 在 `scripts/buff/swarm_overlord_buff.gd` 的 `process_buff()` 中 `bonus > 0` 分支内，追加：`var family_buffs = BuffSystem.get_family_buffs("swarm")`，遍历取 `buff_texture`，对非 null 的调用 `EffectManager.buff_pop_effect(texture)`（不 await）
- [x] 4.2 在 `scripts/buff/resonance_overlord_buff.gd` 同上追加（family="resonance"）
- [x] 4.3 在 `scripts/buff/desperation_overlord_buff.gd` 同上追加（family="desperation"）
- [x] 4.4 在 `scripts/buff/hunt_overlord_buff.gd` 同上追加（family="hunt"）
- [x] 4.5 在 `scripts/buff/swift_overlord_buff.gd` 同上追加（family="swift"）
- [x] 4.6 在 `scripts/buff/evolution_overlord_buff.gd` 同上追加（family="evolution"）
- [x] 4.7 确认 `vitality_overlord_buff.gd`：若 `process_buff` 有 bonus 逻辑则同上追加；若 bonus 在 `_check_stage_clear` 中处理，则在该分支追加闪烁
- [x] 4.8 对修改的每个霸主 buff 文件用 `godot_validate_script` 校验无语法错误

## 5. 更新测试

- [x] 5.1 在 `test/scripts/buff/test_buff_system.gd` 中重写 `test_overlord_auto_activate`：注册 3 个 swarm buff → 确认 swarm_overlord 未注册 → 注册第 4 个 → 确认 swarm_overlord 已自动注册且 `is_buff_registered` 返回 true
- [x] 5.2 补充测试：注册第 5 个 swarm buff → 确认 swarm_overlord 不会重复注册（pipeline 中只有 1 个 swarm_overlord 实例）
- [x] 5.3 在 `test/scripts/buff/test_swarm_buffs.gd` 中补充 swarm_call 在 `pre_enemy_turn` 时序下的测试：攻击后 slime < 3 → pending += 1 → `_turn_process` 消耗 pending → slime_create_num 增加
- [x] 5.4 补充测试：slime >= 3 时 swarm_call.process_buff() 不增加 pending
- [x] 5.5 运行全部 buff 测试套件（`godot-ai_test_run` 或现有测试入口），确认无回归

## 6. 集成验证

- [x] 6.1 启动游戏场景，购买 4 个 swarm 系 buff，确认 swarm_overlord 自动注册（攻击后 `process_buff` 被调用，有 +3%/只 的飘字加分）
- [x] 6.2 确认霸主触发时同族图标联动闪烁（3 个 swarm buff 图标同时 modulate 闪烁）
- [x] 6.3 确认 swarm_call 在史莱姆 < 3 时，下回合（同一回合的 `_turn_process`）多生成 1 只史莱姆
- [x] 6.4 确认史莱姆 >= 3 时 swarm_call 不触发额外生成
- [x] 6.5 抽查其他霸主（如购买 4 个 hunt 系 buff），确认 hunt_overlord 自动注册并触发加分 + 闪烁
- [x] 6.6 确认 `desperation_overlord` 注册后 `Current.has_death_immunity` 为 true（绝境霸主免死修复）
- [x] 6.7 `godot_take_screenshot` 截图确认霸主触发时的闪烁视觉效果
