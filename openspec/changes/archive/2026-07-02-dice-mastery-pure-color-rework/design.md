## Context

`dice_mastery` 是 resonance 家族中唯一不基于颜色的 buff。当前实现读取 `Current.dice_type_count`（骰型种类数），与家族其他成员（全部基于史莱姆颜色）叙事不一致。

攻击结算时序关键事实：`do_post_attack_buff`（`skill_system.gd:131`）在被击杀史莱姆 `queue_free` 之前触发——被击杀的史莱姆只播放了 `die` 动画，仍保留在 `Current.all_enemy_array` 中。因此 `post_attack_buff` 时序下可以遍历攻击范围内的史莱姆并按颜色统计。这一模式已被 `color_resonance`、`rainbow_surge`、`chromatic_frenzy` 等家族成员验证可用。

颜色映射复用现有模式：`{"slime_small": "green", "slime_small_red": "red", "slime_small_yellow": "yellow", "slime_small_blue": "blue"}`，通过 `Tools.fetch_slime_scene(slime)` 获取场景名。

## Goals / Non-Goals

**Goals:**
- 将 `dice_mastery` 判定维度从骰型种类数改为击杀同色史莱姆数量
- 实现三档阶梯加成（≥3/+15%、≥4/+30%、≥5/+50%），提供比原二档更高的天花板
- 保持与家族其他成员相同的颜色检测模式（遍历 `all_enemy_array` + `skill_attack_range`）
- 同步更新 `buff.json` 配置

**Non-Goals:**
- 不改变 `dice_mastery` 的 buff_id、价格（7）、时序（post_attack_buff）、生命周期（ALWAYS）、家族（resonance）
- 不新增 `Current` autoload 字段
- 不修改 `Buff` 基类或 `BuffSystem` 管线
- 不调整其他 resonance 家族成员的数值

## Decisions

### 决策 1："击杀范围内同色史莱姆"定义为"skill_attack_range 内的史莱姆按颜色统计"

**理由**：`post_attack_buff` 时序下，`skill_attack_range` 内的史莱姆绝大多数已被击杀（仅门槛未通过的精英/Boss例外，这是极少数情况）。现有家族成员（`color_resonance`、`rainbow_surge` 等）均采用此简化，不单独追踪 `gate_failed_slimes`。保持一致避免引入复杂度。

**替代方案**：在 `skill_system.gd` 中将 `gate_failed_slimes` 写入 `Current` 供 buff 读取——被否决，因为会增加 `Current` 字段且仅服务于单个 buff，收益不抵成本。

### 决策 2：取最大同色组而非所有同色组之和

**理由**：取最大值奖励"单色集中击杀"，与 `rainbow_surge`（奖励多色分散）形成对偶。若取总和则退化为"范围内史莱姆总数"判定，失去颜色维度意义。

### 决策 3：三档阶梯 +15%/+30%/+50%

**理由**：
- +15%（≥3档）低于 `hunt_pursuit`（+35%）和 `color_resonance`（+35%），因触发条件不同（同色击杀 vs 任意击杀 / 全同色），低档低收益合理
- +30%（≥4档）追平 `hunt_pursuit`/`color_resonance` 的 +35% 档位，作为中档目标
- +50%（≥5档）超越所有同类 buff，作为高难度（需大范围攻击+同色集中）的高天花板奖励
- 保留价格 7 金币：+50% 天花板支撑这个价位

### 决策 4：颜色映射字典内联在 buff 脚本中

**理由**：与 `color_resonance_buff.gd`、`rainbow_surge_buff.gd`、`chromatic_frenzy_buff.gd`、`resonance_echo_buff.gd`、`resonance_chain_buff.gd` 的现有模式一致（每个脚本各自内联同一份字典）。虽存在重复，但不引入跨文件依赖，符合现有代码风格。

## Risks / Trade-offs

- **[门槛未通过的精英/Boss史莱姆被计入]** → 现有家族成员均有此行为，属可接受的一致性偏差；精英/Boss占比低，影响可忽略
- **[颜色映射字典在 6 个 buff 脚本中重复]** → 属技术债，但本次改造不扩大此问题范围；未来可提取为公共常量，但非本次目标
- **[+50% 天花板与 resonance_overlord 叠加]** → 同色大范围攻击时，纯色精通(+50%) + color_resonance(+35%) + resonance_overlord 叠层可能产生高分；但需 ≥5 同色击杀（高难度条件），且均为单次百分比（不累积），风险可控
- **[现有 spec 的 +30%/+60% 与代码的 +20%/+40% 已不同步]** → 本次改造以代码为基准重写 spec，消除历史不同步
