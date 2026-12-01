## Context

当前游戏12关使用硬编码节奏：3/6/9关生成精英史莱姆+诅咒，12关生成BOSS史莱姆+BOSS诅咒。判断逻辑在 `game_manager.gd:1686` 使用 `if Current.count_stage in [3, 6, 9]` 硬编码。关卡数据在 `stage_info.json` 中，但3/6/9关的 `stage_type` 字段写的仍然是"普通"（只有12关写了"BOSS"），JSON和代码不一致。

分数曲线从9关5000跳到10关11250（2.25倍），远超玩家得分能力增长。骰型倍率在7+骰子时封顶（同对3200%、同顺2700%），单次攻击理论上限约5600分，实际稳定输出约8000-14000分/10回合，25k的最终目标需要完美build+运气。

## Goals / Non-Goals

**Goals:**
- 4个BOSS分布在3/6/9/12关，每3关一个节奏锚点
- 每个BOSS有不同的门槛骰型、专属debuff、额外精英数量
- 分数曲线平滑，Ante间~1.5x递增，Ante内 普:精:BOSS ≈ 1:1.4:2
- 关卡类型判断从硬编码改为数据驱动（读stage_info.json）
- 向后兼容：stage_info.json新增字段不影响旧逻辑

**Non-Goals:**
- 不实现BOSS阶段系统（半血/残血行为变化）
- 不修改商店频率（保持每关都有）
- 不引入路线选择/Skip/Tag系统
- 不修改骰型倍率表或基础分系统
- 不修改精英史莱姆的生成逻辑（_spawn_elite_slime保持不变）

## Decisions

### D1: 关卡类型从硬编码改为读JSON

**选择**：`stage_info.json` 新增 `stage_type` 值为 `"普通"/"精英"/"BOSS"`，代码根据JSON判断而非硬编码关卡号。

**理由**：当前3/6/9关JSON写"普通"但代码当精英处理，数据与逻辑矛盾。改为数据驱动后，调整节奏只需改JSON不改代码。

**替代方案**：继续硬编码但改为 `[2,5,8,10,11]` 和 `[3,6,9,12]` — 被否决，因为每次调整节奏都要改代码。

### D2: BOSS配置字段放在stage_info.json中

**选择**：在BOSS关的JSON行中新增 `boss_id`、`boss_gate_type`、`boss_gate_count`、`boss_debuff_ids`、`boss_extra_elites` 字段。

**理由**：所有关卡配置集中在一个文件，改动时一目了然。新增字段在非BOSS关的行中不存在，不影响现有解析逻辑。

**替代方案**：创建单独的 `boss_config.json` — 被否决，因为增加文件数量且需要额外的JSON加载逻辑，收益不大。

### D3: BOSS debuff从两个JSON合并查找

**选择**：`_spawn_boss_slime` 中根据 `boss_debuff_ids` 先查 `boss_debuff_json_data`，未找到则查 `debuff_json_data`。

**理由**：变色龙BOSS需要 `color_chaos`（在debuff.json中），暴君需要 `score_cap`（在debuff.json中），混沌王需要 `dice_decay`（在debuff.json中），这些都不在boss_debuff.json中。两种方案：a) 把它们复制到boss_debuff.json，b) 让代码同时查两个文件。选b，避免数据重复。

**替代方案**：将所有BOSS debuff移入boss_debuff.json — 可行但需要迁移现有条目，且color_chaos等本身也是普通debuff，双重归属不合理。

### D4: BOSS额外精英数量通过boss_extra_elites配置

**选择**：`_spawn_boss_slime` 在生成BOSS史莱姆后，根据 `boss_extra_elites` 调用 `_spawn_elite_slime()` N次。

**理由**：暴君(关9)需要1个额外精英同时在场，混沌王(关12)需要2个。这个机制通过复用现有 `_spawn_elite_slime` 即可实现，无需新代码。

### D5: 分数曲线设计

**选择**：200→300→450→650→900→1300→1900→2800→4000→5500→7500→11000

**理由**：基于骰型倍率封顶(7+骰子)反推玩家10回合稳定输出能力。Ante内比例约1:1.4:2，Ante间递增约1.5x。最大单关跳跃1.375x（9→10关），远好于当前的2.25x。最终目标11k在"好build+稳定发挥"下可达，但需要认真构建build。

## Risks / Trade-offs

- **[风险] BOSS频率从1变4，可能让前期太紧张** → 缓解：关3守门人是最简单的BOSS（对子3门槛+禁用1点数），且不增加额外精英。新手保护仍在。
- **[风险] 诅咒总数从4增至~11，可能过重** → 缓解：商店每关都有，玩家可以持续购买buff/药水调整。前期诅咒轻（禁点数），后期才加重。
- **[风险] 最终目标25k→11k，老玩家可能觉得太简单** → 缓解：混沌王有2个额外精英+2个BOSS debuff，综合压力不低。可通过后续迭代微调分数。
- **[风险] boss_debuff_ids引用的debuff在不同JSON文件中** → 缓解：代码同时查两个JSON，逻辑简单。
- **[取舍] 不实现BOSS阶段系统** → 牺牲了BOSS战的戏剧性（半血爆发），但大幅降低实现复杂度。可后续迭代添加。
