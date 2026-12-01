## Why

两个BUG需要修复：
1. **生命史莱姆触发时机错误**：当前逻辑是"HP≤3时触发生命史莱姆"，但`_apply_hp_damage()`在每次扣血后都检查`player_hp <= 3`，导致即使只掉了1血（从4→3）也会立即触发生命史莱姆。设计意图是"残血保命"——玩家HP降到低值时给予回血机会，但当前实现让生命史莱姆出现得太容易、太频繁。
2. **精英/BOSS史莱姆骰型门槛计分BUG**：当前`skill_attack()`中，门槛未通过的精英/BOSS史莱姆的骰子被从`attack_slime_array_info`中移除，不参与计分。但正确行为应该是：精英/BOSS史莱姆可以和其他史莱姆一起参与骰型计分得分，只有当满足其门槛要求的骰型组合存在时才会死亡，否则继续存活且下次还可以和其他史莱姆组成骰型。

## What Changes

- 修改生命史莱姆触发条件：从"HP≤3"改为"HP扣血后比扣血前下降且HP≤3"，确保只在HP真正跌破阈值时触发，而非每次检查时HP恰好≤3就触发
- 修改精英/BOSS史莱姆的攻击结算逻辑：门槛未通过的精英/BOSS史莱姆的骰子**仍参与骰型计分**，只是该史莱姆不死亡，继续存活到下一回合

## Capabilities

### New Capabilities

- `elite-gate-scoring-fix`: 精英/BOSS史莱姆门槛未通过时骰子仍参与骰型计分的行为修正

### Modified Capabilities

- `dice-type-gate`: 门槛未通过的精英/BOSS骰子不再从计分数组中移除，改为仅标记不死亡
- `elite-slime`: 精英/BOSS史莱姆门槛未通过时继续存活，下次攻击仍可参与骰型组合

## Impact

- `scripts/game_manager.gd`：修改`_apply_hp_damage()`中生命史莱姆触发条件
- `scripts/skill_system.gd`：修改`skill_attack()`中精英/BOSS门槛未通过时的骰子处理逻辑（移除从计分数组中移除的代码，改为仅跳过死亡动画）
