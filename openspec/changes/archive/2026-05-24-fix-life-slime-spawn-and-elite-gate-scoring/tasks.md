## 1. 修复生命史莱姆触发条件

- [x] 1.1 修改 `scripts/game_manager.gd` 的 `_apply_hp_damage()` 函数：在扣血前记录 `var hp_before = Current.player_hp`，将生命史莱姆触发条件从 `Current.player_hp <= 3 and not Current.life_slime_spawned_this_stage` 改为 `hp_before > 3 and Current.player_hp <= 3 and not Current.life_slime_spawned_this_stage`
- [x] 1.2 验证：HP从4→3时应触发生命史莱姆；HP从3→2时不应触发；HP从5→3时应触发

## 2. 修复精英/BOSS骰型门槛计分逻辑

- [x] 2.1 修改 `scripts/skill_system.gd` 的 `skill_attack()` 函数：删除从 `attack_slime_array_info` 中移除 `gate_failed_slimes` 骰子的代码块（约第77-88行，从 `if not gate_failed_slimes.is_empty():` 到 `attack_slime_array_info = filtered_info`）
- [x] 2.2 确认 `skill_attack()` 中史莱姆死亡步骤的 `if slime in gate_failed_slimes: continue` 逻辑保持不变（门槛未通过的不死亡）
- [x] 2.3 验证：攻击包含门槛未通过的精英史莱姆时，其骰子应参与计分、史莱姆不死亡、ELITE debuff不清除

## 3. 更新现有规格

- [x] 3.1 更新 `openspec/specs/scoring/spec.md`：修改"Gate check returns false"场景，将"its dice SHALL be excluded from scoring"改为"its dice SHALL still participate in scoring"
- [x] 3.2 更新 `openspec/specs/dice-type-gate/spec.md`：新增门槛未通过时骰子仍参与计分的要求场景