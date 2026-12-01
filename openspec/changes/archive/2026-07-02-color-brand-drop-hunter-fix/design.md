## Context

本变更解决两个独立问题，合并为一个 change 因为它们都在 resonance/hunt buff 体系内，且都涉及 post_attack buff 管线时序。

### 问题一：掉落猎手时序 bug

`skill_system.gd` 的 `skill_attack()` 执行流：
1. Line 119: `once_total_score = dice_type_point`（得分写入）
2. Line 133: `EventBus.emit("do_post_attack_buff")`（post_attack buff 运行）
3. Line 135: `await wait_for_buff_finish()`
4. Line 142: `await _process_dropped_dice(...)`（掉落格子消耗标志在此处才设置）

`drop_hunter_buff.process_buff()` 在步骤 2 执行时读取 `Current.drop_slot_consumed_this_turn`，但该标志在步骤 4 才被设置。标志每回合在 `_turn_clean()` (game_manager.gd Line 1286) 重置为 `false`，所以掉落猎手**永远读到 false**，永不触发。单元测试通过是因为测试手动设标志再调 `process_buff()`，绕过了时序。

### 问题二：同色共鸣效果重叠

`improve-resonance-buffs` 变更重做了 resonance 家族后，`color_resonance`（攻击范围≥2全同色→+35%）与 `dice_mastery`（击杀≥3/4/5同色→+15/30/50%）在"同色史莱姆→百分比加成"维度高度重叠。两者同时购买时体验同质化，缺乏策略区分度。

## Goals / Non-Goals

**Goals:**
- 将 `drop_slot_consumed_this_turn` 标志计算提前到 post_attack buff 管线之前，使掉落猎手 buff 能正确触发。
- 用"同色烙印"(color_brand) 替换"同色共鸣"(color_resonance)，引入跨回合颜色承诺机制，与纯色精通（单次数量阈值）和共鸣链（骰型叠层）形成维度差异化。
- 删除 color_resonance 脚本文件和 buff.json 条目，旧存档容错跳过。

**Non-Goals:**
- 不调整 resonance 家族其他 buff（dice_mastery, resonance_chain, four_color_resonance, chromatic_frenzy, rainbow_surge, resonance_overlord）。
- 不修改 post_attack buff 管线架构本身（5 时序 × 4 生命周期不变）。
- 不修改掉落猎手 buff 的效果逻辑（+20% once_total_score），只修标志时序。
- 不为 color_brand 添加 UI 可视化（烙印色显示等），后续可单独迭代。
- 不调整 `improve-resonance-buffs` 变更的任何内容。

## Decisions

### D1: 掉落猎手修复 — 提取标志计算到 post_attack 之前（方案 A）

**决策**：在 `skill_system.gd` 的 `skill_attack()` 中，将 `drop_slot_consumed_this_turn` 的计算逻辑从 `_process_dropped_dice()` 提取出来，在 `EventBus.emit("do_post_attack_buff")`（Line 133）之前执行。

提取的逻辑：读取 `Current.drop_slot_dice`，遍历 `dice_type_result[3]`（scored_dice_info）检查是否包含掉落格子骰子，设置 `Current.drop_slot_consumed_this_turn`。`_process_dropped_dice()` 中移除 168-175 行的重复逻辑。

**理由**：`scored_dice_info` 在 Line 119 之前已生成（它是 `dice_type_result` 的一部分），信息在提前调用时完全可用。方案最小改动，不改 buff 类型、不加新时序点。

**备选**：
- 方案 B（加 drop_bonus_trigger tag）：否——`_apply_drop_bonus()` 只在 `dropped_dice_count > 0` 时运行，若掉落格子骰子参与了计分（非掉落），count 可能为 0，不会触发。
- 方案 C（新增时序点）：否——改动过大，需修改 BuffSystem 管线架构。

### D2: color_brand 机制设计 — 跨回合颜色承诺

**决策**：color_brand buff 维护实例变量 `branded_color: String = ""`。`process_buff()` 流程：
1. 若 `branded_color != ""` 且 `branded_color` 存在于 `Current.killed_slime_colors` 中，则加 `int(once_total_score × 0.25)` 到 `total_score`，显示飘字效果。
2. 统计 `Current.killed_slime_colors` 的主色（出现次数最多的颜色）。若有唯一主色（无平票），更新 `branded_color`；若平票或击杀为空，保持原 `branded_color` 不变。
3. `clear_buff()` 重置 `branded_color = ""`。

**理由**：跨回合颜色承诺机制独占"时间维度 + 颜色维度"的组合空间，与 dice_mastery（单次数量阈值）和 resonance_chain（骰型叠层）无重叠。首次攻击无加成（setup 回合），持续攻击同色每回合 +25%，换色需付出 1 回合无收益成本。

**备选**：
- 方案①（同色溢出）：否——"超出骰型所需数量"概念复杂，玩家难以直观感知溢出量。
- 方案②（同色纯度滑动标尺）：否——与现版 color_resonance 的"全同色"过于接近，只是从二元变滑动。
- 方案④（共振波递增）：否——数值曲线与 dice_mastery 的阶梯模型仍然相似，区分度不足。

### D3: 文件策略 — 新建 + 删除

**决策**：新建 `scripts/buff/color_brand_buff.gd`，删除 `scripts/buff/color_resonance_buff.gd`。`config/buff.json` 移除 `color_resonance` 条目，新增 `color_brand` 条目。

**理由**：效果机制完全不同（即时判定 vs 跨回合状态），新建+删除比原地重命名更清晰。沿用 `improve-resonance-buffs` 变更 D3 的文件策略原则。

### D4: color_brand 定价 — 4 金币

**决策**：`color_brand` 价格定为 4 金币。

**理由**：
- 比旧版 color_resonance（5 金 / +35%）降 1 金：单次倍率更低（25% vs 35%），且有 1 回合 setup 成本。
- 与猎杀追击（4 金 / +35%）同价：猎杀追击即时 +35% 但条件更高（≥3 击杀）；color_brand +25% 但一旦建立后每回合稳定触发。
- 远低于共鸣链（9 金）：共鸣链叠层无上限，天花板远高于固定 +25%。

### D5: 旧存档容错

**决策**：`game_manager.gd` 已有 D6 容错机制（`improve-resonance-buffs` 变更引入）：加载 buff 时若脚本文件不存在则跳过并警告。color_resonance 脚本删除后旧存档自动被此机制覆盖，无需额外改动。

## Risks / Trade-offs

- **[掉落猎手修复后可能暴露其他依赖标志时序的 buff]** → 低风险：只有 drop_hunter 读取 `drop_slot_consumed_this_turn`，其他 buff 不受影响。`_apply_drop_bonus()` 中的 `drop_bonus_trigger` buff 读取的是 `dropped_dice_count`（在 `_process_dropped_dice` 中设置），不受此次改动影响。
- **[color_brand +25% 每回合触发可能数值膨胀]** → 监控：长期对局中若玩家持续找到同色史莱姆，+25% 每回合累加可观。但受限于盘面随机生成的颜色分布、换色 1 回合无收益成本。若 playtest 发现过强，可调至 +20% 或升价至 5 金。
- **[color_brand 首次攻击无收益可能让玩家困惑]** → 可接受：tooltip 明确说明"下回合"加成，setup 回合无飘字是合理反馈。与 resonance_chain 的"延迟叠层"设计一致。
- **[BREAKING 旧存档 color_resonance]** → 容错跳过：D5 方案已覆盖，旧存档加载 color_resonance 会被跳过并警告，不影响其他 buff。
