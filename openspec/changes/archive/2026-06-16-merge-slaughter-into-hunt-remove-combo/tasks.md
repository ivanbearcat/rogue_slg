## 1. 配置文件更新

- [x] 1.1 在 config/buff.json 中将 position_master 的 family 从 "slaughter" 改为 "hunt"
- [x] 1.2 在 config/buff.json 中将 slime_explosion 的 family 从 "slaughter" 改为 "hunt"
- [x] 1.3 在 config/buff.json 中将 mass_kill_heal 的 family 从 "vitality,slaughter" 改为 "vitality,hunt"
- [x] 1.4 在 config/buff.json 中删除 combo_surge 条目（buff_id: "combo_surge"）
- [x] 1.5 在 config/buff.json 中删除 slime_explosion 条目（已属于swarm系重复概念，检查确认是否与slaughter系slime_explosion为同一buff）— 注意：slime_explosion在buff.json中family为slaughter，代码逻辑依赖all_enemy_array.size()/5，归入hunt后仅改family即可

## 2. 删除脚本文件

- [x] 2.1 删除 res://scripts/buff/slaughter_overlord_buff.gd（及其 .uid 文件）
- [x] 2.2 删除 res://scripts/buff/combo_overlord_buff.gd（及其 .uid 文件）
- [x] 2.3 删除 res://scripts/buff/combo_surge_buff.gd（及其 .uid 文件）

## 3. BuffSystem 核心代码清理

- [x] 3.1 从 scripts/autoload/buff_system.gd 中移除 `var slaughter_ramp: float = 0.0` 变量
- [x] 3.2 从 scripts/autoload/buff_system.gd 中移除 `increment_slaughter_ramp()` 方法
- [x] 3.3 从 scripts/autoload/buff_system.gd 的 `clear_stage_buff()` 中移除 `slaughter_ramp = 0.0` 重置行

## 4. GameManager 调用清理

- [x] 4.1 从 scripts/game_manager.gd 中移除 `BuffSystem.increment_slaughter_ramp()` 调用（约第968-969行）

## 5. TooltipFormatter UI映射清理

- [x] 5.1 从 scripts/tooltip_formatter.gd 的 FAMILY_COLORS 中移除 "slaughter" 条目
- [x] 5.2 从 scripts/tooltip_formatter.gd 的 FAMILY_NAMES 中移除 "slaughter" 条目
- [x] 5.3 从 scripts/tooltip_formatter.gd 的 OVERLORD_NAMES 中移除 "slaughter" 条目
- [x] 5.4 从 scripts/tooltip_formatter.gd 的 OVERLORD_EFFECTS 中移除 "slaughter" 条目

## 6. 基类注释更新

- [x] 6.1 更新 scripts/buff/buff.gd 中家族注释，移除 "slaughter"：从 "swarm/coin/resonance/slaughter/desperation/vitality/hunt/swift/evolution" 改为 "swarm/coin/resonance/desperation/vitality/hunt/swift/evolution"

## 7. 测试代码更新

- [x] 7.1 更新 test/scripts/buff/test_combo_buffs.gd 中引用 "slaughter" family 的测试用例，改为 "hunt"
- [x] 7.2 删除 test_combo_buffs.gd 中 test_slaughter_overlord_buff 测试用例
- [x] 7.3 删除 test_combo_buffs.gd 中 combo_surge 和 combo_overlord 相关测试用例
- [x] 7.4 更新 test/scripts/buff/test_buff_system.gd 中 slaughter_ramp 相关测试
- [x] 7.5 更新 test/scripts/buff/mock_buff_system.gd 中 slaughter_ramp 和 increment_slaughter_ramp 的mock

## 8. 验证

- [x] 8.1 运行buff测试确认所有测试通过
- [x] 8.2 在Godot编辑器中验证无脚本错误
- [x] 8.3 确认buff.json与代码完全同步（无孤立配置、无缺失脚本引用）
