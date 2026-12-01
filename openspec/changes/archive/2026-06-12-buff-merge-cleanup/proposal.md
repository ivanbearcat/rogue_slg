## Why

当前buff系统存在功能重叠和冗余：swarm族有3个"史莱姆数量→攻击倍率"的线性buff（2%/3%/20%），2个"击杀→线性增强"buff（加法vs乘法），resonance族有2个epic骰型阈值buff（≥2种+40% vs ≥3种+60%），desperation族有几乎无用的sturdy和文档中存在但代码中不存在的deadline_walker幽灵buff。这些重叠增加了玩家理解成本、稀释了策略选择空间，且维护成本高。

## What Changes

- **BREAKING** 删除 `slime_attack_score_increase`（每史莱姆+2%攻击倍率），被 `slime_resonance`（+3%）完全覆盖
- **BREAKING** 合并 `slime_base_score_increase`（击杀+1点数分值）+ `slime_percent_score_increase`（击杀+2%倍率）→ 新buff `slime_kill_empower`（击杀同时+1%倍率，保留乘法设计的策略深度）
- **BREAKING** 合并 `dice_master`（≥2骰型+40%）+ `dice_harmony`（≥3骰型+60%）→ 新buff `dice_mastery`（阶梯式：≥2种+30%，≥3种+60%）
- **BREAKING** 删除 `sturdy`（防御不低于1，几乎无实际触发场景）
- 删除 `deadline_walker`（代码和配置中均不存在的幽灵buff，仅文档中有记录）
- 更新 `all_buffs_doc.md` 反映所有变更，修正文档与代码不一致项（blood_fury合并、combo_surge新增、chromatic_frenzy修正、debuff数值修正）

## Capabilities

### New Capabilities
- `slime-kill-empower`: 合并后的击杀增强buff，击杀史莱姆时同时提供倍率+1%加成（替代原slime_base_score_increase和slime_percent_score_increase）
- `dice-mastery`: 合并后的阶梯式骰型精通buff，≥2种骰型+30%，≥3种骰型+60%（替代原dice_master和dice_harmony）

### Modified Capabilities
- `buff-family-tags`: swarm族buff数量从15→13，resonance族从10→9，desperation族从11→9；族主激活条件不变（≥4），但可用buff池缩小
- `slime-resonance-buff`: 成为swarm族唯一的线性攻击倍率buff（原与slime_attack_score_increase并存）

## Impact

- `config/buff.json`: 删除4个buff定义，新增2个buff定义
- `scripts/buff/`: 删除5个.gd脚本+对应.uid，新增2个.gd脚本
- `all_buffs_doc.md`: 全面更新buff列表、统计数据、家族buff数量、稀有度分布
- `test/scripts/buff/`: 更新swarm/resonance/desperation族测试用例
- 商店系统：buff池变化影响随机刷新概率
- 族主激活：swarm族可用buff从15→13，resonance从10→9，desperation从11→9，但激活门槛仍为≥4，影响可控
