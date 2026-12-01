## Why

当前buff系统的EVP（期望值/价格）严重失衡：得分型buff的EVP差距达11.7倍（resonance_chain=12.9 vs slime_kill_empower=1.1），经济型buff回本期普遍超过8回合，同价格buff收益差距悬殊（价格7的buff EVP差距达8.6倍）。这导致玩家策略选择被压缩，大量buff无人购买，族系协同体验不均衡。

## What Changes

- **25个buff价格调整**：弱buff降价提升EVP，强buff提价压制EVP，价格档位从4档(3/5/7/9)扩展为6档(2/3/4/5/7/9)
- **19个buff数值调整**：线性缩放型倍率下调（resonance_chain 15%→10%、swarm_heart 15%→10%等），阈值触发型倍率上调（crisis_power 50%→70%、hunt_pursuit 25%→35%等）
- **rainbow_surge机制重构**：从"4色各1→+35%"改为渐进式奖励"每缺少1色+10%（4色=+40%）"，降低触发门槛的同时保留稀有度激励
- **5个条件放宽**：mint_press杀≥4→≥3、coin_storm概率30%→50%、comeback_king HP=1→≤2、chromatic_frenzy负收益-10%→-5%、resonance_echo负收益-2金→-1金
- **2个经济数值增强**：triple_round_toll +2金→+3金、golden_touch每5金→每3金
- **coin_mirror_score机制重做**：加金币数→加金币数×3
- **所有修改buff的tooltip同步更新**

## Capabilities

### New Capabilities
- `rainbow-surge-progressive`: rainbow_surge渐进式奖励机制，替代原来的全有全无4色判定

### Modified Capabilities
- `buff-pricing`: 25个buff的价格重新分配，从4档价格扩展为6档
- `buff-score-scaling`: 得分型buff的倍率系数调整，归一化EVP到3.0-5.0区间
- `buff-economy-scaling`: 经济型buff的收益和触发条件调整，回本期归一化到2-5回合
- `buff-negative-risk`: 有负收益风险的buff（chromatic_frenzy、resonance_echo）减半惩罚

## Impact

- **配置文件**: `res://config/buff.json` — 25个价格字段 + 多个tooltip字段
- **代码文件**: 19个buff实现脚本（`res://scripts/buff/*.gd`）中的数值常量
- **测试文件**: `res://test/scripts/buff/` 下对应的测试用例需同步更新断言值
- **UI**: buff商店购买按钮的价格显示自动跟随buff_price变化，无需额外修改
- **族系平衡**: 价格下降使凑齐4个同族buff更容易，可能间接增强领主激活率
