## Why

前序变更 `buff-effect-rebalance-and-resonance-tooltip` 完成后，运行游戏发现三个问题：

1. **黄金之手时序冲突（BUG）**：将 `/10` 金币结算逻辑放入 `process_buff()` 后，因 `golden_touch` 注册在 `post_attack` 时序，`process_buff()` 被管线在每回合攻击后调用，导致每回合都加金币（而非仅关卡结束）。原硬编码逻辑只在 `_on_stage_clear_button_pressed()` 中执行，不存在此问题。

2. **共鸣链叠层文案不直观**：当前格式 `当前叠层：N层(N%)`，其中 `N = int(chain_multiplier / 0.01)`，0.10 显示为"10层(10%)"。玩家心智中每 0.10 是"一层"，期望显示为 `1层（+10%）`。

3. **共鸣霸主叠层不可见**：共鸣霸主 `set_buff()` 为 `pass`（无 UI 图标），玩家无法 hover 霸主自身。共振行虽在共鸣系 buff tooltip 中集中处理，但条件 `resonance_ramp > 0` 导致无叠层时不显示，且文案不够醒目，玩家不知道去哪看霸主叠层状态。

## What Changes

- **黄金之手逻辑分离**：将 `/10` 结算逻辑从 `process_buff()` 移到新方法 `process_stage_clear()`；`process_buff()` 恢复为空 `pass`；`game_manager` 改为调用 `await inst.process_stage_clear()`。在 `Buff` 基类中添加 `process_stage_clear()` 虚方法（默认 `pass`），与 `process_buff()` / `clear_buff()` 模式一致。
- **共鸣链叠层文案改进**：层数计算改为 `N = int(chain_multiplier / 0.10)`（每 0.10 为一层），百分比改为 `M = int(chain_multiplier * 100)`，格式改为 `当前叠层：N层（+M%）`（全角括号、加号）。
- **共鸣霸主共振行格式与可见性改进**：格式同步改为 `共鸣霸主·当前共振：N层（+M%）`；去掉 `resonance_ramp > 0` 条件（共鸣系≥4时总是显示，即使叠层为0）；文案明确提到"共鸣霸主"让玩家知道这是霸主的叠层。

## Capabilities

### Modified Capabilities

- `coin-buff-effects`: 黄金之手结算逻辑从 `process_buff()` 移到 `process_stage_clear()`，避免 post_attack 管线误触发
- `resonance-chain-delayed`: 共鸣链 tooltip 叠层文案格式改为 `N层（+M%）`
- `resonance-overlord-delayed`: 共鸣霸主共振行格式同步改进，且去掉 ramp>0 条件改善可见性

## Impact

- **脚本**：`scripts/buff/buff.gd`（新增 `process_stage_clear()` 虚方法）、`scripts/buff/golden_touch_buff.gd`（逻辑分离）、`scripts/game_manager.gd`（调用改为 `process_stage_clear()`）、`scripts/buff/resonance_chain_buff.gd`（文案格式）、`scripts/tooltip_formatter.gd`（共振行格式与条件）
- **无新增依赖、无 API 破坏性变更**
- **回归风险**：黄金之手逻辑分离后需确认关卡结算时 `process_stage_clear()` 被正确调用；共振行去掉 ramp>0 条件后会显示"0层（+0%）"，需确认玩家不觉得冗余
