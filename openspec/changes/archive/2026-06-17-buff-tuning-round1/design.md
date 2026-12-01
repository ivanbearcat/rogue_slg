## Context

当前buff系统采用数据驱动管线架构，buff配置在`config/buff.json`中，运行时通过`BuffSystem` autoload管理5个时序×4个生命周期的管线。每个buff脚本继承`Buff`基类，实现`set_buff()`/`process_buff()`/`clear_buff()`三个生命周期方法。

本次改动涉及4个buff的配置和代码调整，核心是修正族系归属和触发逻辑的精确性：

- `free_refresh_one_times`和`tax_collector`的family字段已为空，但tags仍含"coin"，造成tag查询与family查询结果不一致
- `drop_hunter`在`pre_attack`时序仅检查`Current.drop_slot_dice != null`，不区分掉落格子骰子是否实际参与了骰型计分
- `slime_explosion`归入hunt系但效果完全依赖史莱姆数量堆叠，与swarm系的定位更匹配

### 掉落格子骰子的当前流程

```
攻击前(pre_attack): drop_slot_dice 有值 → drop_hunter触发
攻击时: skill_system._collect_attack_slimes() 将 drop_slot_dice 追加到攻击骰子数组
计分时: 掉落格子骰子可能参与骰型计分(scored_dice)，也可能进入掉落(dropped_dice)
攻击后: _process_dropped_dice() 中 Current._drop_slot_dice = null (清空)
post_attack时: drop_slot_dice 已为null，无法判断之前是否被消耗
```

## Goals / Non-Goals

**Goals:**
- 让free_refresh_one_times和tax_collector的tag归属与family一致，彻底脱离金币系
- 让drop_hunter的触发条件精确到"掉落格子骰子参与了骰型计分"，并移至post_attack时序
- 将slime_explosion重定位到潮涌系，降低触发门槛（每3只vs每5只），匹配潮涌系堆史莱姆的玩法
- 新增`drop_slot_consumed_this_turn`标记，为后续可能有类似需求的buff提供基础设施

**Non-Goals:**
- 不调整任何overlord霸主buff的激活逻辑或效果
- 不调整coin系其他buff
- 不调整drop_hunter以外的pre_attack时序buff
- 不改动buff购买UI或商店刷新逻辑
- 不处理buff图标缺失问题（icon.svg占位）

## Decisions

### 1. drop_hunter消耗判定：新增Current标记 vs 攻击前快照

**选择**：在`Current`中新增`drop_slot_consumed_this_turn: bool`

**理由**：
- 快照方案需要在某处保存攻击前的`drop_slot_dice`值，增加了状态管理的复杂度
- 布尔标记方案更简单，由skill_system在确切知道消耗发生时设置，语义清晰
- 标记在`_process_dropped_dice`中设置最自然——该函数已有判断掉落格子骰子是否参与计分的完整逻辑

**替代方案**：在`drop_hunter_buff.gd`的`set_buff()`中保存`drop_slot_dice`快照，在`process_buff()`中比较。问题：set_buff在注册时调用，不在攻击时调用，快照时机不对。

### 2. drop_slot_consumed_this_turn的重置时机

**选择**：在`game_manager`的回合开始流程中重置为`false`（与`once_total_score`清零等重置操作同步）

**理由**：标记是per-turn的，应在回合切换时重置。game_manager是回合流程的管理者，所有回合级重置操作应集中于此。

**替代方案**：在`_process_dropped_dice`末尾重置。问题：如果同回合有多次攻击（连击场景），第二次攻击前标记已被错误重置。

### 3. slime_explosion的算法参数

**选择**：从`floor(史莱姆数/5) × 20%`改为`floor(史莱姆数/3) × 10%`

**理由**：
- 潮涌系核心玩法是堆史莱姆数量，3只触发起步更友好
- 每3只+10%使整体曲线更平滑，配合潮涌系的其他数量型buff（潮涌贡奉、潮涌之心）形成递进
- 对比：10只史莱姆时改前+40%、改后+30%；15只时改前+60%、改后+50%——改后数值略低但触发更早，符合"低门槛线性成长"的潮涌系定位

### 4. slime_explosion的族系迁移对overlord的影响

**选择**：直接迁移，不补偿hunt系

**理由**：hunt系移除slime_explosion后仍有5个buff（full_range_slime_double_score、attack_power_slime_score_increase、drop_hunter、position_master、hunt_overlord），≥4激活overlord的条件仍可达成。swarm系增至7个buff，激活overlord更容易，但这是合理的——潮涌系本身就以数量为核心。

## Risks / Trade-offs

- **[Risk] drop_hunter时序变更导致执行顺序变化** → post_attack时buff按ONCE→STAGE→ELITE→ALWAYS顺序执行，drop_hunter将与其他post_attack buff（如position_master、slime_explosion等）处于同一时序。需确认执行顺序是否影响得分计算。→ **Mitigation**: 当前post_attack buff都基于`Current.once_total_score`计算加分并加到`Current.total_score`，各buff之间互不依赖，顺序不影响结果。

- **[Risk] drop_slot_consumed_this_turn标记忘记重置** → 如果回合开始时未重置，上一回合的消耗状态可能错误延续。→ **Mitigation**: 重置逻辑放在game_manager的回合开始流程中，与其他per-turn重置操作并列，容易被后续维护者发现。

- **[Risk] 测试用例需要同步更新** → drop_hunter和slime_explosion的测试需要重写。→ **Mitigation**: 现有测试框架（test/scripts/buff/）已覆盖这两个buff，更新断言即可。

- **[Trade-off] slime_explosion改后同史莱姆数下总倍率略低** → 这是刻意的平衡选择，换来了更低的触发门槛和更契合潮涌系的定位。
