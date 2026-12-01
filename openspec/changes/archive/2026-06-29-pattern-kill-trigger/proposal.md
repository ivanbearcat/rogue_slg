## Why

击杀增幅（kill_score_empower）和击杀强化（kill_base_boost）两个buff当前以"每击杀1个史莱姆"为触发条件，使用 `Current.slime_die_sum`（本回合击杀的史莱姆总数）来决定触发次数。这导致即使击杀的史莱姆没有凑成任何骰型（0分none骰子），也会触发buff效果，不符合"击杀+骰型"联动的策略深度。

## What Changes

- 新增 `Current.pattern_kill_sum` 变量，仅统计"被击杀且其骰子参与了骰型计分"的史莱姆数量
- 击杀增幅和击杀强化两个buff改为使用 `pattern_kill_sum` 替代 `slime_die_sum`
- buff.json 中两条buff的描述文本同步更新，明确"凑成骰型"条件
- 其他使用 `slime_die_sum` 的buff（mint_press、hunt_pursuit、mass_kill_heal、full_range_assault、slime_rebirth）不受影响

## Capabilities

### New Capabilities
- `pattern-kill-count`: 骰型击杀计数——只统计凑成骰型的史莱姆击杀数，供击杀增幅和击杀强化使用

### Modified Capabilities
（无已有spec需修改）

## Impact

- **代码**: `current.gd`（新增变量）、`skill_system.gd`（计算逻辑）、`kill_score_empower_buff.gd`（读取变量）、`kill_base_boost_buff.gd`（读取变量）、`buff.json`（描述文本）、`game_manager.gd`（重置变量）、测试mock（`mock_current.gd`、`buff_test_helper.gd`）
- **数据**: `Current.pattern_kill_sum` 是新变量，与 `slime_die_sum` 并存
- **平衡性**: 两个buff的触发频率降低（只有凑成骰型的击杀才触发），需要留意对游戏节奏的影响
