## Context

当前buff系统共有63个buff分布在6个家族中。经过全量代码审计，发现以下冗余问题：

1. **swarm族攻击倍率重叠**：`slime_attack_score_increase`（每史莱姆+2%）被`slime_resonance`（+3%）完全覆盖，后者在同场景下数值更优
2. **swarm族击杀加成重叠**：`slime_base_score_increase`（击杀+1点数分值）和`slime_percent_score_increase`（击杀+2%倍率）概念高度相似，玩家难以区分加法vs乘法的实际收益
3. **resonance族骰型阈值重叠**：`dice_master`（≥2种+40%）和`dice_harmony`（≥3种+60%）同为epic/9金，同时拥有时≥3种场景下叠加+100%过于强力，单独选时harmony几乎总优于master
4. **desperation族无效buff**：`sturdy`（防御不低于1）几乎无实际触发场景；`deadline_walker`在代码和配置中均不存在，仅文档有记录

当前buff.json中有57个可购买buff + 6个族主 = 63个总计。本变更将减少4个旧buff，新增2个合并buff，净减少2个。

## Goals / Non-Goals

**Goals:**
- 消除功能高度重叠的buff，降低玩家理解成本和选择困难
- 合并概念相似的buff为更优雅的单一设计
- 清除代码/配置中不存在的幽灵buff文档记录
- 更新all_buffs_doc.md反映所有代码与文档差异

**Non-Goals:**
- 不调整族主激活条件（仍为≥4）
- 不修改族主×1.5乘法机制
- 不新增跨家族联动buff（resonance/vitality与金币技能的联动问题另行处理）
- 不修改金币技能系统
- 不调整debuff系统

## Decisions

### 决策1：删除slime_attack_score_increase而非resonance

**选择**：删除`slime_attack_score_increase`（+2%），保留`slime_resonance`（+3%）

**理由**：两者同为post_attack线性史莱姆数量倍率，但resonance基于存活数（更直觉），attack_score_increase基于总数，且2%<3%导致attack_score_increase在任何场景下都不是最优选择。resonance已有完整spec和测试。

**替代方案**：将attack_score_increase改为不同缩放（如1%/史莱姆但基于击杀数），但这引入了与slime_explosion的重叠，不如直接删除。

### 决策2：合并击杀buff为slime_kill_empower（倍率+1%/击杀）

**选择**：合并为`slime_kill_empower`，击杀数×1%倍率（on_kill, linear）

**理由**：
- 保留乘法设计（倍率），因为乘法提供策略深度——后期大分时收益更高
- 1%/击杀（而非原2%）是因为合并后单一buff不应过强，且swarm族还有slime_explosion（5个+20%）和tide_crusher（≥8+50%）等高收益阈值buff
- 删除加法版（点数+1）因为"点数分值"概念对玩家不直观，倍率更好理解

**替代方案**：
- 合并为"击杀+1%倍率+0.5点数"（混合型）：设计复杂，理解成本反而更高
- 保留两个但降级价格：治标不治本，概念仍重叠

### 决策3：合并骰型buff为dice_mastery（阶梯式）

**选择**：合并为`dice_mastery`，≥2种骰型+30%，≥3种骰型+60%

**理由**：
- 阶梯式设计消除了"两个epic必选其一"的困境，一个buff覆盖两个阈值
- ≥2时+30%（低于原master的40%但不再需要买两个buff），≥3时+60%（与原harmony持平）
- 降为rare/7金，使它不再是epic独占，增加build多样性
- 单buff叠满+60%而非两个buff叠满+100%，防止过强

**替代方案**：
- 保留两个但降级master为rare：仍然概念重叠，两个buff做同一件事
- 删除master只保留harmony：≥2种骰型的需求场景被消灭，降低了骰型策略的梯度

### 决策4：删除sturdy和deadline_walker

**选择**：直接删除

**理由**：
- `sturdy`：防御不会低于1，在当前游戏机制中防御值几乎不会降至0以下（仅fragile debuff每回合-1，但起始防御通常≥2），触发概率极低
- `deadline_walker`：buff.json中无此条目，scripts/buff/中无此脚本，是纯幽灵buff

**替代方案**：重新设计sturdy为更有意义的防御buff（如"防御降至0时恢复1点，一次/关"），但当前绝境族已有足够防御选项（iron_wall, life_barrier, point_guard, type_guard, score_shield）

## Risks / Trade-offs

- **[Risk] swarm族buff数量从15→13** → 缓解：仍为6族中最多的，族主激活不受影响
- **[Risk] 删除已有玩家习惯的buff** → 缓解：slime_attack_score_increase被resonance完全覆盖，玩家无损失；sturdy极少被选择
- **[Risk] dice_mastery降为rare可能过强** → 缓解：阶梯式30%/60%对比原两个epic叠加100%已大幅降低，rare定位合理
- **[Risk] slime_kill_empower 1%/击杀可能偏弱** → 缓解：swarm族还有大量其他击杀/数量驱动buff（slime_resonance, slime_explosion, tide_crusher等），1%是合理的单buff贡献
- **[Trade-off] 删除加法版击杀buff失去'点数分值'设计维度** → 接受：点数分值概念不够直观，且仅1个buff使用，维护成本不值得
