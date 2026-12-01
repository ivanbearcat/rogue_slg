## Context

金币史莱姆机制已被半删除——生成调用 `_create_coin_slime()` 在 game_manager.gd L1011 处仅保留注释无调用，但相关状态变量（`coin_slime_array`、`coin_slime_num`、`killed_coin_slime`）、击杀逻辑（slime_small.gd）、两个buff（`coin_slime_plus_one`、`coin_resonance`）仍残留在代码库中。两个buff实际已失效：`coin_slime_plus_one` 增加的 `coin_slime_num` 无消费者，`coin_resonance` 读取的 `coin_slime_array` 永远为空数组。

过关结算UI第二行仍显示"剩余回合奖励"，但实际逻辑已改为按剩余HP奖励金币（L1228: `var hp_add_coin = Current.player_hp`），UI文字与逻辑不匹配。

## Goals / Non-Goals

**Goals:**
- 彻底清除金币史莱姆所有死代码和相关buff
- 用基于场上总史莱姆数的"史莱姆共鸣"替代失效的"金币共鸣"
- 修复过关结算UI文字与实际逻辑的 mismatch

**Non-Goals:**
- 不修改过关奖励计算逻辑（保留HP×1=金币）
- 不修改金币经济平衡（初始金币15、商店价格不变）
- 不修改能量史莱姆逻辑（完全独立系统）
- 不清理 `.TMP` 文件（不在本次scope内）

## Decisions

### Decision 1: coin_resonance → slime_resonance 改名+改逻辑

**选择**: 将 `coin_resonance` buff 替换为 `slime_resonance`，从 `coin_slime_array.size()` 改为 `all_enemy_array.size()` × 3%。

**替代方案**:
1. 直接删除 coin_resonance 不替换 → 拒绝，丢失了一个有策略价值的buff
2. 改为基于 count_round 的迟发加成 → 拒绝，与已有的 `late_bloom` buff 重复
3. 改为基于 total_coins 数量 → 拒绝，`coin_attack_score_increase` 已覆盖此逻辑

**理由**: `all_enemy_array.size()` 是场上史莱姆总数的即时状态，与核心循环直接关联。史莱姆越多=加分越多=扣血越重，创造"赌命"式风险/回报抉择，比金币史莱姆的单一策略（留着不杀）更普适、更有趣。3%倍率在数值上与 `slime_attack_score_increase`（2%×场上史莱姆）形成梯度（3%更高但price更低=高风险高回报）。

### Decision 2: buff_id 命名和配置

**选择**: 新buff的 `buff_id` 为 `slime_resonance`，`buff_type` 为 `post_attack_buff`，`buff_price` 为 5（继承原 coin_resonance 的价格），`buff_icon` 暂用 `res://icon.svg`（同原 coin_resonance），tooltip 改为"每有1个史莱姆存活，以这次得分为基础，额外增加3%倍率的分数"。

**理由**: 价格和生命周期完全继承原buff，最小化变更。icon 后续可替换为正式美术资源。

### Decision 3: UI文字修改

**选择**: 将 `stage_clear_label_2` 的 text 从"剩余回合奖励"改为"剩余生命奖励"。

**理由**: 当前逻辑是 `hp_add_coin = Current.player_hp`，"剩余生命奖励"最直觉地描述了"HP越高=奖励越多"的规则。

## Risks / Trade-offs

- **[slime_resonance 与 slime_attack_score_increase 功能重叠]** → 两者都基于场上史莱姆数×百分比加分，但 slime_resonance 用 once_total_score × 3% 且 price 5，slime_attack_score_increase 用 once_total_score × 2% 且 price 9。3% 更高但更不稳定（史莱姆数波动大）。缓解：保持价格差异让玩家自行权衡。
- **[删除 coin_slime_plus_one 后 buff 池减少1个]** → buff池总量从约40减为约39，对随机抽取的影响可忽略。
- **[击杀金币史莱姆逻辑删除可能影响 normal_slime_array 分类]** → `normal_slime_array` 的getter通过 `is_high_light == false` 判断，删除金币史莱姆后此getter不受影响（金币史莱姆本就不生成，`is_high_light` 不会被设为 true）。无风险。