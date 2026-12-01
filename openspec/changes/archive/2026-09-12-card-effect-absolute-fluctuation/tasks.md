# Tasks: 卡牌效果浮动改为固定 ±2 绝对值

## 1. 核心逻辑修改

- [x] 1.1 修改 `scripts/game_manager.gd` `_fluctuate_card_effects()` 的 add/sub 分支为 `randi_range(maxi(roundi(value) - 2, 0), roundi(value) + 2)`，删除 `maxi(fluctuated_val, 1)` 下限钳制；验证：`lsp_diagnostics` 无错误，mul 与不浮动类型分支逐字未动

## 2. 测试更新与验证

- [x] 2.1 检查 `test/scripts/scene/level_up_card_select_test.gd` 中依赖 ±20% 浮动/最小值 1 的断言并更新为新规则（含 7→[5,9]、2→[0,4]、0 可作为合法值、mul 行为不变）；验证：升级选卡相关测试全绿
- [x] 2.2 抽查极端值生成的实际分布：脚本化反复调用 `_fluctuate_card_effects()`，统计基准 25 应落在 [23,27]、基准 2 应落在 [0,4] 且能出现 0；验证：统计输出符合 spec 三条 Requirement
