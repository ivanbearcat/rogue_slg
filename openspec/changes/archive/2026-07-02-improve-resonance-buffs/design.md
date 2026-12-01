## Context

共鸣系 (resonance) 是 rogue_slg 中基于"颜色/骰型多样性"的 buff 家族，包含 6 个可购买 buff + 1 个 auto_activate 领主。当前实现存在三类问题：

1. **判定范围不一致**：`color_resonance`/`rainbow_surge` 用 `skill_attack_range`，`resonance_echo`/`chromatic_frenzy`/`resonance_chain` 用 `all_enemy_array`，玩家无法形成稳定策略预期。
2. **叠层机制失控/错位**：`resonance_chain` 条件过宽（全场任意同色≥2）且无上限；`resonance_overlord` 的 ramp 按"次"叠加（每次 +0.05），2-3 回合撞顶 0.50，与"每关 +5%"设计意图不符；且 overlord 能否吃到本轮累积取决于执行顺序（隐藏耦合）。
3. **定位混乱**：`resonance_echo` 是金币效果却归分数系，对 overlord 累积零贡献；`color_resonance` 单个史莱姆即触发违反"共鸣"语义。

`BuffSystem` 采用数据驱动管线（5 时序 × 4 生命周期），`_track_family_contribution` 在每个 buff 处理后追踪 `total_score` 增量到 `_last_family_accumulation`，并在此处累加 `resonance_ramp`。`Current.active_dice_types` 数组在 `skill_system.gd` 攻击结算时已赋值，post_attack buff 可直接读取骰型触发情况。

## Goals / Non-Goals

**Goals:**
- 统一所有共鸣系颜色 buff 的判定范围为 `skill_attack_range`，让玩家通过选择攻击位置控制颜色策略。
- 重做 `resonance_chain` 为基于"同色类骰型触发"的延迟叠层（方案 B），消除全场判定的失控增长。
- 重做 `resonance_overlord` 为永久 ramp（每次正向贡献 +1%，无上限），延迟至下次攻击应用，消除"每关 +5%/≥4 门槛/执行顺序耦合"三重问题。
- 用 `four_color_resonance`（4 色 +100%）替代 `resonance_echo`，使整个 resonance 家族都是分数加成 buff。
- 修正 `color_resonance` 触发条件为 ≥2 个同色，对齐"共鸣"语义。
- 缓存 `fetch_slime_scene` 正则，消除每次调用重新编译的性能开销。

**Non-Goals:**
- 不调整 `rainbow_surge`（已符合统一范围标准，效果保留）。
- 不调整 `dice_mastery`（基于骰型数量而非颜色，不在颜色判定统一范围内）。
- 不修改其他家族（swarm/coin/hunt 等）的 overlord 或判定逻辑。
- 不重构 `BuffSystem` 的管线架构（5 时序 × 4 生命周期保持不变）。
- 不处理 `chromatic-frenzy` spec 与代码间预先存在的百分比数值分歧（+30%/-5% vs spec 的 +20%/-10%）——本变更以代码现实为准对齐 spec，但不视为"修复数值平衡"。

## Decisions

### D1: 统一颜色判定范围 — 提取共享 helper
**决策**：在 `Tools` autoload 中新增 `get_colors_in_attack_range() -> Array`，返回攻击范围内史莱姆的颜色数组（去重或不去重由调用方决定）。各共鸣 buff 调用此 helper 而非各自内联遍历。

**理由**：当前 5 个 buff 各自重复 `slime_color_dict` + 遍历 + `fetch_slime_scene` 逻辑。统一后消除重复，且范围变更只需改一处。

**备选**：在每个 buff 内单独改 `all_enemy_array` 为带 `skill_attack_range` 过滤的遍历。被否——重复代码且未来易遗漏。

### D2: resonance_chain 延迟叠层状态管理
**决策**：`resonance_chain_buff.gd` 新增实例变量 `chain_multiplier: float = 0.0`。`process_buff()` 流程：
1. 先应用本次叠层效益：`add_num = int(once_total_score × chain_multiplier)`，若 `chain_multiplier > 0` 则加分 + 飘字。
2. 判定本次是否触发同色类骰型（读 `Current.active_dice_types` 是否含 `tongse`/`tongdui`/`tongshun`）。
3. 触发 → `chain_multiplier += 0.10`；未触发 → `chain_multiplier = max(0.0, chain_multiplier - 0.10)`。
4. `clear_buff()` 重置 `chain_multiplier = 0.0`。

**理由**：方案 B（延迟）要求"本次调整叠层、下次应用"。将"应用"放在 `process_buff` 开头、调整放在末尾，一次调用完成两件事：先用上次的叠层加分，再根据本次结果更新叠层。首次攻击 `chain_multiplier=0` 不加分，符合"延迟"语义。

**备选**：用 `Current` 全局变量存叠层。被否——叠层是 chain buff 的私有状态，放 buff 实例更内聚，且 `clear_buff` 自然清理。

### D3: four_color_resonance 文件策略 — 新建文件 + 删除旧文件
**决策**：新建 `scripts/buff/four_color_resonance_buff.gd`，删除 `scripts/buff/resonance_echo_buff.gd`。`config/buff.json` 中移除 `resonance_echo` 条目，新增 `four_color_resonance` 条目（buff_type=`post_attack_buff`, family=`resonance`, price=5）。

**理由**：效果完全不同（金币 vs 分数、pre_enemy_turn vs post_attack、全场 vs 攻击范围），重命名会掩盖语义断裂。新建+删除更清晰。

**备选**：原地重命名文件。被否——GDScript 文件名与 class/resource 路径耦合，且 git 历史追踪重命名不如新建清晰。

### D4: resonance_overlord 永久 ramp — 改造 buff_system._track_family_contribution
**决策**：
- `buff_system.gd` 的 `_track_family_contribution` 中，对 `buff.family == "resonance"` 且 `delta > 0` 的情况，`resonance_ramp += 0.01`（移除 `get_family_count("resonance") >= 4` 门槛，移除 `min(..., 0.50)` 上限）。
- `clear_stage_buff()` 中移除 `resonance_ramp = 0.0` 这一行（保持永久）。
- `resonance_overlord_buff.gd` 的 `process_buff()` 改为：`bonus = roundi(Current.once_total_score × BuffSystem.resonance_ramp)`，移除 `get_family_count >= 4` 与 `get_family_accumulation` 依赖。

**理由**：ramp 累加点已在 `_track_family_contribution`，只需调整累加条件（+0.01 而非 +0.05，去门槛去上限）。overlord 自身改为直接用 ramp × once，不再依赖 `_last_family_accumulation`（消除执行顺序耦合）。

**备选**：把 ramp 累加移到 overlord 的 process_buff 里。被否——overlord 无法知道"其他 resonance buff 是否正向贡献"，只能在 `_track_family_contribution` 统一追踪。

### D5: fetch_slime_scene 正则缓存
**决策**：`tools.gd` 新增实例变量 `_slime_regex: RegEx`，`fetch_slime_scene` 首次调用时编译并缓存，后续复用。

**备选**：用 `const` 或静态初始化。被否——GDScript 的 `RegEx` 是对象，`@onready`/实例变量更稳妥。

### D6: 旧存档容错
**决策**：`game_manager.gd` 加载 buff 时，若 `buff_res` 指向的脚本文件不存在（如旧存档的 `resonance_echo_buff.gd` 被删除），SHALL 跳过该条目并打印警告，不崩溃。

**备选**：保留空的 `resonance_echo_buff.gd` 作为兼容垫片。被否——保留死代码增加维护负担。

## Risks / Trade-offs

- **[resonance_chain 首次攻击无收益] → 可接受**：方案 B 固有特性，首次 `chain_multiplier=0` 不加分。玩家需"先触发同色类骰型建立叠层"才有收益，符合"延迟奖励"设计意图。
- **[resonance_overlord ramp 永久无上限可能数值膨胀] → 监控**：长期对局 ramp 可能累加到很高（如 100 次正向贡献 = +100% once）。但每关攻击次数有限，且需"正向贡献"才累加，实际增长受对局长度约束。若发现失衡，可通过调低单次增量（如 0.005）或加软上限调整。
- **[four_color_resonance 触发条件苛刻（4 色全在攻击范围）] → 设计意图**：+100% 是强效果，苛刻条件是平衡。玩家可通过扩大攻击范围技能增加触发概率。
- **[chromatic_frenzy spec 百分比与代码预先不符] → 以代码为准**：本变更将 spec 对齐到代码现实（+30%/-5%），不视为数值平衡调整。若后续需调数值另开变更。
- **[BREAKING 旧存档] → 容错跳过**：`resonance_echo` 脚本删除后旧存档加载需容错。D6 方案已覆盖。
- **[resonance_overlord 移除 ≥4 门槛后早期过强] → 低风险**：ramp 初始 0，需多次正向贡献才累加，早期 ramp 极低（0.01-0.05），不会显著超模。

## Migration Plan

1. **代码改动顺序**：先改 `tools.gd`（正则缓存 + 颜色 helper）→ 改 `buff_system.gd`（ramp 逻辑）→ 改各 buff 脚本 → 改 `buff.json` → 改测试。
2. **存档兼容**：实现 D6 容错后，旧存档加载 `resonance_echo` 会被跳过并警告，不影响其他 buff。
3. **回滚策略**：所有改动集中在 resonance 相关文件 + buff_system + tools + buff.json + 测试。回滚只需 revert 这些文件（git checkout）。无数据库/外部依赖迁移。
4. **验证**：运行 `test/scripts/buff/test_resonance_buffs.gd` 全部用例 + 手动对局验证 chain 叠层与 overlord ramp 跨关保持。

## Open Questions

- `four_color_resonance` 的 price 定为 5（沿用原 echo 价格）。若 +100% 效果过强需调价，可在实施后通过 playtest 调整，不阻塞本变更。
- `resonance_chain` 的 `_chain_count` 变量名应改为 `chain_multiplier`（float）以匹配新语义——实施时一并重命名。
