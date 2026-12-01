## Context

当前进化系(evolution)仅有4个buff（slime_kill_empower、drop_bonus、kill_base_score_up、evolution_overlord），领主激活门槛≥4极难达成。进化系只覆盖"基础分轴"（击杀/掉落增加点数基础分），缺少"倍率轴"和概率型增益，玩法单一。

同时，movement_plus_one（无条件移动力+1）已被疾风系多个条件移动力buff完全替代，属于冗余配置。

### 现有关键数据结构

- **基础点数分**：`Current.one_score` ~ `Current.six_score`（整数），按1-6索引
- **骰型倍率**：`Current.duizi_percent` / `shunzi_percent` / `tongse_percent` / `tongdui_percent` / `tongshun_percent`（整数，百分比制）
- **倍率同步**：修改 `_percent` 变量时需同步更新 `Current.dice_multiplier_dict`，通过 `game_manager._update_multiplier_dict()` 实现
- **掉落骰子数**：`Current.dropped_dice_count`
- **概率型参考**：`coin_storm_buff.gd` 使用 `randf() < 0.3` 实现30%概率

### 现有buff实现模式

每个buff脚本继承 `Buff`，实现三个方法：
- `set_buff()`：创建UI图标，注册tooltip
- `process_buff()`：执行效果逻辑（可await）
- `clear_buff()`：清理副作用

## Goals / Non-Goals

**Goals:**
- 进化系从4个扩至6个buff，降低领主激活门槛
- 为进化系增加"倍率轴"buff，形成基础分/倍率双轴体系
- 增加概率型增益buff，丰富进化系"看脸成长"的玩法主题
- 清理冗余的movement_plus_one
- 强化掉落策略为正收益路径

**Non-Goals:**
- 不修改其他家族的buff
- 不修改BuffSystem管线架构
- 不修改领主激活阈值（仍为≥4）
- 不调整buff价格平衡（drop_bonus+2维持原价5）

## Decisions

### D1: 30%概率buff为累积型

**决定**：每回合独立判定30%概率，中了则永久叠加到对应属性。

**理由**：进化系核心主题是"慢慢变强"。如果是单回合型，效果太弱无人选择；累积型让长局收益递增，符合"进化"主题。

**替代方案**：单回合型——放弃，因为30%概率+3基础分单回合期望值仅0.9，不值得7金币。

### D2: 骰型倍率修改使用 `_percent` 属性 + `_update_multiplier_dict`

**决定**：新增的倍率buff通过修改 `Current.{type}_percent` 并调用 `game_manager._update_multiplier_dict()` 同步 `dice_multiplier_dict`。

**理由**：与现有debuff `disable_dice_type_buff` 和 skill_system 的倍率修改保持一致。`_percent` 变量有 setter 自动更新UI。

### D3: "随机一项"的实现方式

**基础分随机**：复用 `drop_bonus_buff.gd` 的模式——`randi_range(1, 6)` + match 分支修改对应 `Current.{n}_score`。

**骰型倍率随机**：使用数组 `["duizi", "shunzi", "tongse", "tongdui", "tongshun"]` + `randi_range(0, 4)` 索引，修改对应 `_percent`。

### D4: evolution_overlord 改为双重累积

**决定**：每回合随机一项基础+1 + 随机一项倍率+1%，双重随机累积。

**理由**：原效果"所有基础分+1"是均匀增益，改为随机累积更符合进化系"不可预测的成长"主题，且与两个新30%概率buff形成配合。

### D5: drop_bonus 效果翻倍（+1→+2），不涨价

**决定**：价格维持5金币。

**理由**：掉落骰子本身就是代价（牺牲可用骰子），+1基础分偏弱。+2让掉落策略与 drop_multiplier_bonus 形成双重加成，是有意的正收益路径设计。

## Risks / Trade-offs

- **[掉落策略过强]** drop_bonus(+2基础分) + drop_multiplier_bonus(+2%倍率) 每掉1骰子双重加成 → 缓解：掉落本身减少可用骰子，且掉落数量受骰子总数限制，长局收益有限
- **[概率型buff方差大]** 30%概率可能连续不中，体验差 → 缓解：进化系本就是"赌运气成长"主题，方差大是feature不是bug；累积型保证长局不会完全白板
- **[evolution_overlord双重随机]** 随机+1基础分和+1%倍率可能加到不需要的属性上 → 缓解：这恰好是"进化"的味道——不可控但有总比没有强
