## Context

前序变更 `buff-effect-rebalance-and-resonance-tooltip` 将黄金之手 `/10` 结算逻辑从 `game_manager` 硬编码迁移到 `golden_touch_buff.gd` 的 `process_buff()`，采用委托调用路径。但运行后发现 bug：`golden_touch` 注册在 `post_attack` 时序（`buff.json` line 339），`skill_system.gd:142` 每次攻击结算后触发 `do_post_attack_buff`，管线遍历调用 `process_buff()`，导致每回合都加金币。

共鸣链叠层文案当前为 `当前叠层：N层(N%)`（N = chain_multiplier / 0.01），0.10 显示为"10层(10%)"，与玩家心智"每 0.10 一层"不符。

共鸣霸主无 UI 图标（`set_buff()` 为 `pass`），玩家无法 hover 霸主自身查看叠层。共振行虽在共鸣系 buff tooltip 集中处理，但条件 `resonance_ramp > 0` 在无叠层时隐藏，且文案未明确提到"霸主"，可见性不足。

## Goals / Non-Goals

**Goals:**
- 黄金之手：逻辑分离到 `process_stage_clear()`，`process_buff()` 恢复空，避免 post_attack 管线误触发
- 共鸣链叠层文案：改为 `当前叠层：N层（+M%）`，N = chain_multiplier / 0.10，M = chain_multiplier * 100
- 共鸣霸主共振行：格式同步改进，去掉 ramp>0 条件，文案提到"共鸣霸主"

**Non-Goals:**
- 不为共鸣霸主创建 UI 图标（方案B：改善共鸣系 buff tooltip 中共振行的可见性）
- 不改共鸣链 / 共鸣霸主的叠层积累逻辑（chain_multiplier ±0.10、resonance_ramp += 0.01 不变）
- 不改黄金之手的数值阈值（仍是 /10）
- 不改其他领主或 buff 的 tooltip

## Decisions

### 决策 1：黄金之手采用独立方法 `process_stage_clear()` 而非 `process_buff()`

**选择**：在 `Buff` 基类新增 `process_stage_clear()` 虚方法（默认 `pass`），`golden_touch_buff.gd` 覆写该方法实现 `/10` 结算逻辑；`process_buff()` 恢复为空 `pass`；`game_manager._on_stage_clear_button_pressed()` 改为 `await inst.process_stage_clear()`。

**理由**：golden_touch 注册在 `post_attack` 时序，`process_buff()` 会被管线在每回合攻击后调用。分离到 `process_stage_clear()` 后，管线调用 `process_buff()` 不再触发结算逻辑，只有 `game_manager` 显式委托调用 `process_stage_clear()` 时才执行。这符合"buff 拥有效果所有权"的设计初衷——方法定义在 buff 类上，只是名字反映触发时机不同。

**备选（否决）**：
- 标记守护（`_stage_clearing` 布尔值）：状态管理复杂，容易出错
- 改 `buff_type` 到不存在的时序：`set_buff()` 不会被调用，UI 不创建

### 决策 2：共鸣链叠层文案改为 `N层（+M%）`

**选择**：
- 层数 `N = int(chain_multiplier / 0.10)`（每 0.10 为一层）
- 百分比 `M = int(chain_multiplier * 100)`
- 格式：`当前叠层：N层（+M%）`（全角括号、加号）

**对齐后的显示**：
| chain_multiplier | 旧显示          | 新显示             |
|------------------|-----------------|--------------------|
| 0.0              | 0层(0%)         | 0层（+0%）         |
| 0.10             | 10层(10%)       | 1层（+10%）        |
| 0.20             | 20层(20%)       | 2层（+20%）        |
| 0.30             | 30层(30%)       | 3层（+30%）        |

**理由**：玩家心智中"层"对应每次触发（+0.10），而非每个百分点。`+10%` 比单独的 `10%` 更明确表示"增益"。

### 决策 3：共鸣霸主共振行格式同步改进且去掉 ramp>0 条件

**选择**：
- 格式：`共鸣霸主·当前共振：N层（+M%）`，其中 `N = int(resonance_ramp / 0.01)`，`M = int(resonance_ramp * 100)`
- 条件：仅 `family == "resonance" AND BuffSystem.get_family_count("resonance") >= 4`（去掉 `resonance_ramp > 0`）
- 共鸣系≥4 时总是显示共振行，即使 ramp=0 显示"0层（+0%）"

**理由**：
1. **文案提到"共鸣霸主"**：让玩家明确这是霸主的叠层状态，而非某个共鸣 buff 自身的状态。与共鸣链的"当前叠层"区分。
2. **去掉 ramp>0 条件**：前序变更的设计担心"0层(0%)无意义"，但实际运行发现玩家"没看到霸主叠层"正是因为条件隐藏了它。共鸣系≥4 但尚未产生正向得分时，显示"0层（+0%）"让玩家知道霸主已激活但尚未积累，比完全不显示更有信息量。

**与共鸣链叠层行的并存**：
- 共鸣链：`当前叠层：N层（+M%）`（实例级，N = chain_multiplier / 0.10）
- 共鸣霸主：`共鸣霸主·当前共振：N层（+M%）`（全局级，N = resonance_ramp / 0.01）
- 两行前缀不同（"当前叠层" vs "共鸣霸主·当前共振"），来源不同，在 tooltip 中并存清晰可辨。

**注意**：resonance_ramp 的增量为 0.01（每正向贡献+1%），所以 `N = int(resonance_ramp / 0.01)` 保持不变。而 chain_multiplier 的增量为 0.10，所以共鸣链的 `N` 改为 `/ 0.10`。两者增量单位不同，层数计算方式不同是正确的。

## Risks / Trade-offs

- **[黄金之手逻辑分离]** `process_stage_clear()` 是新虚方法，目前仅 golden_touch 覆写。未来若有其他关卡结算 buff 可复用。→ **Mitigation**：基类默认 `pass`，不影响其他 buff。
- **[共振行显示"0层（+0%）"]** 共鸣系≥4 但无叠层时显示"0层（+0%）"，可能让玩家困惑"为什么是0"。→ **Mitigation**：文案 `共鸣霸主·当前共振：0层（+0%）` 已明确这是霸主状态，0 表示尚未积累，是合理初始状态。
- **[共鸣链层数计算变更]** 从 `/0.01` 改为 `/0.10`，显示数值变化（0.30 从"30层"变"3层"）。→ **Mitigation**：新格式更符合玩家心智，且加了 `+10%` 百分比辅助理解。

## Migration Plan

无数据迁移，纯代码改动。回滚策略：还原 5 个文件（`buff.gd` / `golden_touch_buff.gd` / `game_manager.gd` / `resonance_chain_buff.gd` / `tooltip_formatter.gd`），无残留状态。

## Open Questions

无。三个问题的修复方案均已确认。
