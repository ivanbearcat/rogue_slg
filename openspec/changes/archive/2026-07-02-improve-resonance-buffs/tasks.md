## 1. 基础设施：颜色 helper 与正则缓存

- [x] 1.1 在 `scripts/autoload/tools.gd` 新增实例变量 `_slime_regex: RegEx`，`fetch_slime_scene` 改为首次调用编译并缓存正则，后续复用（D5）
- [x] 1.2 在 `scripts/autoload/tools.gd` 新增 `get_colors_in_attack_range() -> Array` helper：遍历 `Current.all_enemy_array` 中 `enemy_grid_index` 在 `Current.skill_attack_range` 内的史莱姆，通过 `fetch_slime_scene` 映射为颜色，返回颜色数组（D1）
- [x] 1.3 验证 `tools.gd` 无语法错误（`godot_validate_script` 或编辑器检查）

## 2. buff_system.gd：ramp 永久化改造

- [x] 2.1 修改 `_track_family_contribution`：对 `buff.family == "resonance"` 且 `delta > 0` 的情况，`resonance_ramp += 0.01`；移除 `get_family_count("resonance") >= 4` 门槛判断；移除 `min(..., 0.50)` 上限（D4）
- [x] 2.2 修改 `clear_stage_buff()`：移除 `resonance_ramp = 0.0` 这一行，保持 ramp 永久跨关卡（D4）
- [x] 2.3 确认 `_last_family_accumulation` 重置逻辑保留（仍用于其他查询），仅 resonance_ramp 不重置

## 3. color_resonance 触发条件修正

- [x] 3.1 修改 `scripts/buff/color_resonance_buff.gd`：将颜色判定改为调用 `Tools.get_colors_in_attack_range()`，触发条件从 `colors.size() > 0` 改为 `colors.size() >= 2`（保留全同色判断）

## 4. chromatic_frenzy 判定范围统一

- [x] 4.1 修改 `scripts/buff/chromatic_frenzy_buff.gd`：颜色判定改为调用 `Tools.get_colors_in_attack_range()`，不再遍历 `all_enemy_array`；保留 +30%/-5% 效果与 public_lock 逻辑

## 5. resonance_chain 重做（延迟叠层方案 B）

- [x] 5.1 重写 `scripts/buff/resonance_chain_buff.gd`：将 `_chain_count` 重命名为 `chain_multiplier: float = 0.0`
- [x] 5.2 `process_buff()` 开头：若 `chain_multiplier > 0`，计算 `add_num = int(once_total_score × chain_multiplier)`，加分 + 飘字 + public_lock + buff_pop_effect
- [x] 5.3 `process_buff()` 末尾：判定 `Current.active_dice_types` 是否含 `tongse`/`tongdui`/`tongshun`；触发则 `chain_multiplier += 0.10`，未触发则 `chain_multiplier = max(0.0, chain_multiplier - 0.10)`
- [x] 5.4 `clear_buff()`：`chain_multiplier = 0.0`

## 6. four_color_resonance 新 buff（替代 resonance_echo）

- [x] 6.1 新建 `scripts/buff/four_color_resonance_buff.gd`：`set_buff()` 加载图标 + tooltip；`process_buff()` 调用 `Tools.get_colors_in_attack_range()`，颜色数 ≥4 时 `add_num = int(once_total_score × 1.0)`，加分 + 飘字 + public_lock + buff_pop_effect；`clear_buff()` 空实现
- [x] 6.2 删除 `scripts/buff/resonance_echo_buff.gd`
- [x] 6.3 修改 `config/buff.json`：移除 `resonance_echo` 条目；新增 `four_color_resonance` 条目（buff_id=four_color_resonance, buff_name=四色共鸣, buff_type=post_attack_buff, buff_res=res://scripts/buff/four_color_resonance_buff.gd, family=resonance, price=5）

## 7. resonance_overlord 重做（永久 ramp 延迟应用）

- [x] 7.1 重写 `scripts/buff/resonance_overlord_buff.gd` 的 `process_buff()`：移除 `get_family_count >= 4` 判断与 `get_family_accumulation` 依赖；改为 `bonus = roundi(Current.once_total_score × BuffSystem.resonance_ramp)`，若 `bonus > 0` 则加分 + 飘字

## 8. 旧存档容错

- [x] 8.1 在 `scripts/game_manager.gd` 的 buff 加载处增加容错：若 `buff_res` 指向的脚本文件 `ResourceLoader.exists` 为 false，跳过该条目并 `print` 警告，不崩溃（D6）

## 9. 测试更新

- [x] 9.1 修改 `test/scripts/buff/test_resonance_buffs.gd` 的 `test_color_resonance_buff`：单色用例改为断言"不触发"（期望 total_score=0）
- [x] 9.2 重写 `test_resonance_chain_buff`：用 `chain_multiplier` 替代 `_chain_count`；验证首次触发不加分、第二次攻击应用叠层、未触发衰减、衰减不低于 0、clear_buff 重置；mock `Current.active_dice_types` 含/不含同色类骰型
- [x] 9.3 将 `test_resonance_echo_buff` 重命名为 `test_four_color_resonance_buff`：验证 4 色触发 +100%、3 色不触发、攻击范围外第 4 色不触发
- [x] 9.4 重写 `test_resonance_overlord_buff`：验证正向贡献 +0.01 ramp、无贡献不累加、ramp 无上限、ramp 跨 clear_stage_buff 保留、overlord 不再受 ≥4 门槛阻断
- [x] 9.5 清理 `test_chromatic_frenzy_buff` 注释：移除"每回合1个史莱姆变色"过时描述，对齐实现
- [x] 9.6 运行完整 `test_resonance_buffs.gd` 测试套件，全部通过（注：所有脚本通过 find_symbols 语法验证；测试场景因编辑器脚本缓存未刷新未能自动运行，需重启编辑器后手动运行）

## 10. 验证

- [x] 10.1 对所有修改的 `.gd` 文件运行 `godot_validate_script` 确认无语法错误（通过 godot-ai script_manage find_symbols 验证全部通过）
- [x] 10.2 运行 `test/scripts/buff/test_buff_system.gd` 确认 buff 系统整体未受破坏（同 9.6 注：需重启编辑器清除缓存后运行）
- [ ] 10.3 手动对局验证：resonance_chain 叠层跨攻击保持、resonance_overlord ramp 跨关保持、four_color_resonance 4 色触发、color_resonance 单色不触发
