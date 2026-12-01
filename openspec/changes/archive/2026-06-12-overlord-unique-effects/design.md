## Context

当前领主系统通过`buff_system._apply_overlord_multiplier()`实现统一×1.5乘法：管线执行后遍历`family_accumulation`，对每个family_count≥4的家族追加`int(accumulated × 0.5)`额外得分。6个领主buff脚本（swarm_overlord_buff.gd等）的`process_buff()`全部为空，实际逻辑集中在buff_system中。vitality领主额外在game_manager回血流程中检查`get_family_count("vitality") >= 4`实现回血×1.5。

荆棘护甲(thorn_armor)是蜂群系中唯一的防御buff，副作用"多生成1个史莱姆"对蜂群build是正面效果，与家族进攻主题矛盾。

### 现有代码结构
- `buff_system.gd`: `_apply_overlord_multiplier(timing, family_accumulation)` — 统一×1.5乘法入口
- `buff_system.gd`: `_track_family_contribution(buff, score_before, family_accumulation)` — 跟踪每个家族的得分贡献
- `buff_system.gd`: `do_buff(timing)` — 管线执行入口，末尾调用`_apply_overlord_multiplier`
- 6个`*_overlord_buff.gd`: `process_buff()`为空，`set_buff()`/`clear_buff()`为空
- `game_manager.gd`: vitality领主回血×1.5检查（2处）
- `tooltip_formatter.gd`: `OVERLORD_EFFECTS`常量映射6个领主效果描述

## Goals / Non-Goals

**Goals:**
- 6个领主效果完全差异化，每个体现家族主题特色
- 移除统一×1.5乘法，改为各领主独立实现效果逻辑
- 删除荆棘护甲(thorn_armor)及其所有引用
- 保持领主激活条件不变（同族≥4自动激活）
- 保持领主自动注册机制不变（`_check_overlord_auto_activate`）
- 数值平衡：各领主在典型游戏场景下等效于旧×1.5

**Non-Goals:**
- 不改变领主激活条件（同族≥4）
- 不改变领主自动注册流程
- 不改变家族归属或标签体系
- 不新增家族
- 不修改非领主buff的效果

## Decisions

### D1: 领主效果实现位置 — 从buff_system集中式改为领主脚本分散式

**决策**: 移除`buff_system._apply_overlord_multiplier()`统一乘法，改为每个领主buff脚本在`process_buff()`中实现各自效果。

**理由**:
- 旧设计：6个领主的逻辑全部塞在1个函数中，无法差异化
- 新设计：每个领主脚本独立实现，自然差异化
- `do_buff()`管线中领主作为ALWAYS类型buff正常执行`process_buff()`，无需特殊入口

**替代方案**: 在`_apply_overlord_multiplier()`中按family_name分发到不同逻辑分支 — 可行但函数会膨胀，且违反开闭原则。

### D2: family_accumulation追踪机制保留但用途改变

**决策**: 保留`_track_family_contribution()`和`family_accumulation`，但不再用于统一×1.5乘法，而是供各领主查询本族accumulated值。

**理由**: swarm/coin/desperation领主需要知道本族accumulated来计算bonus。共鸣领主需要知道本族是否有buff成功触发得分来驱动叠层。

### D3: 叠层机制 — 存储在buff_system实例变量中

**决策**: 新增`resonance_ramp: float`和`combo_ramp: float`实例变量，每关开始时重置为0。

**理由**: 叠层是跨回合状态，需要持久化。每关重置符合"每关重新蓄力"的体验设计。放在buff_system中因为它是buff系统的状态。

### D4: 全局免死 — 存储在Current单例中

**决策**: 新增`Current.has_death_immunity: bool`和`Current.death_immunity_used: bool`。game_manager的死亡判定逻辑检查`has_death_immunity && !death_immunity_used`时消耗免死。

**理由**: Current是跨场景的全局状态，免死是run级效果，跨关持久。放在Current而非game_manager避免生命周期问题。

### D5: HP上限成长 — 在game_manager回血流程中实现

**决策**: 当vitality领主激活时，每次回血事件中`Current.hero_max_hp += 2`。

**理由**: HP上限是角色核心属性，修改需要在game_manager的生命值管理逻辑中进行。移除旧的回血×1.5检查，替换为HP上限+2逻辑。

### D6: 金币被动得分 — 在pre_enemy_turn时序中实现

**决策**: 金元帝国的`process_buff()`在pre_enemy_turn时序中：1) `Current.gold += 2`；2) `bonus = roundi(Current.gold × 0.20)`，追加到total_score。

**理由**: pre_enemy_turn = 玩家回合结束，是"每回合结算"的自然时机。金币增加和被动得分在同一时序中完成，避免时序依赖。

### D7: 连击叠层触发 — 移动事件驱动

**决策**: 连击霸主的叠层由game_manager在每次实际移动1格时调用`BuffSystem.increment_combo_ramp()`。`combo_ramp += 0.03`（3%），封顶0.50（50%）。

**理由**: "每消耗1点移动力"需要game_manager的移动逻辑作为触发源。buff_system提供increment方法，game_manager在移动时调用。

### D8: 共鸣叠层触发 — 得分贡献驱动

**决策**: 共鸣霸主的叠层由`_track_family_contribution()`驱动。当resonance族有buff贡献得分时，`resonance_ramp += 0.05`（5%），封顶0.50（50%）。

**理由**: "每有1个共鸣系buff成功触发得分"与family_accumulation追踪天然对齐。在`_track_family_contribution()`中增加resonance叠层逻辑。

### D9: 荆棘护甲删除策略

**决策**: 从`config/buff.json`中删除thorn_armor条目，删除`scripts/buff/thorn_armor_buff.gd`，搜索并移除所有引用（测试文件、文档等）。

**理由**: 荆棘护甲是蜂群系唯一的防御buff，与家族进攻主题矛盾。删除后蜂群系buff数从12降至11，领主激活阈值(≥4)不受影响。

## Risks / Trade-offs

- **[swarm领主依赖史莱姆数量]** → 早期(6史莱姆)领主效果弱于旧×1.5。缓解：蜂群build本就需要蓄力，这是合理的深度投入回报。
- **[coin领主前期弱]** → 金币少时被动得分低。缓解：+2金币/回合本身提供经济价值，且金币跨关累积。
- **[resonance/combo叠层ramp-up]** → 前2-3回合弱于旧×1.5。缓解：这是主题体验（共鸣汇聚/惯性加速），封顶后等价。
- **[desperation免死可能永不触发]** → 如果玩家不失误，免死=0价值。缓解：debuff增幅保证即使不触发免死也有得分价值；且免死是"保险"，保险不触发不意味着无价值。
- **[vitality HP上限可能过高]** → 12次回血后HP上限27。缓解：回血速度固定=1/次，HP上限增长>>>回血速度，"大血牛但恢复慢"，可被持续消耗磨死。
- **[叠层每关重置]** → 换关时共鸣/连击叠层归零。缓解：这是设计意图——每关重新蓄力，防止无限累积。
