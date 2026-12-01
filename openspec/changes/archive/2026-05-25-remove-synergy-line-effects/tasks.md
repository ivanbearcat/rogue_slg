## 1. 移除连线核心函数

- [x] 1.1 删除 `buff_system.gd` 中的 `synergy_overlay` 变量声明（第 27 行 `var synergy_overlay: Control`）
- [x] 1.2 删除 `_setup_synergy_overlay()` 函数（第 40-46 行）及 `_ready()` 中的 `call_deferred("_setup_synergy_overlay")` 调用（第 38 行）
- [x] 1.3 删除 `_update_synergy_lines()` 函数（第 166-195 行）
- [x] 1.4 删除 `_draw_synergy_line()` 函数（第 198-208 行）
- [x] 1.5 删除 `_find_buff_by_id()` 函数（第 211-216 行）
- [x] 1.6 删除 `_apply_overlord_glow()` 函数（第 219-226 行）

## 2. 移除连线调用点

- [x] 2.1 移除 `set_pre_attack_buff()` 中的 `_update_synergy_lines()` 调用
- [x] 2.2 移除 `set_post_attack_buff()` 中的 `_update_synergy_lines()` 调用
- [x] 2.3 移除 `set_pre_enemy_turn_buff()` 中的 `_update_synergy_lines()` 调用
- [x] 2.4 移除 `set_pre_hero_turn_buff()` 中的 `_update_synergy_lines()` 调用
- [x] 2.5 移除 `set_post_hero_move_buff()` 中的 `_update_synergy_lines()` 调用
- [x] 2.6 移除 `clear_stage_buff()` 中的 `_update_synergy_lines()` 调用
- [x] 2.7 移除 `clear_elite_buff()` 中的 `_update_synergy_lines()` 调用

## 3. 验证

- [x] 3.1 运行 `godot_validate_script` 对 `buff_system.gd` 窌证无语法错误
- [x] 3.2 确认所有 BUFF 核心逻辑保留：family、requires、dormant/awaken、overlord multiplier
- [x] 3.3 在编辑器中运行场景，确认 Buff 注册/执行/清除流程正常
- [x] 3.4 确认场景树中不再出现 `synergy_overlay` Control 节点