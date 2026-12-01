## MODIFIED Requirements

### Requirement: Overlord buff definition
系统 SHALL 定义族主 Buff，每个对应一个家族，稀有度为 legendary（价格≥9）：

| buff_id | 名称 | family | requires | 效果 |
|---------|------|--------|----------|------|
| swarm_overlord | 潮涌霸主 | swarm | 无 | 潮涌系Buff≥4时激活，对该族累积加成施加 ×1.5 |
| gold_empire | 金元帝国 | coin | 无 | 铸币系Buff≥4时激活，每有5个金币击杀获得10%加成 |
| resonance_overlord | 共鸣霸主 | resonance | 无 | 每次共鸣系buff正向贡献累加1%永久ramp，下次攻击额外获得 once×ramp 得分（详见 resonance-overlord-delayed 能力） |
| desperation_overlord | 绝境霸主 | desperation | 无 | 绝境系Buff≥4时激活，获得1次免死且每debuff绝境系+8% |

#### Scenario: Overlord buff registration
- **WHEN** swarm_overlord 从 buff.json 加载并注册到 buff_system
- **THEN** 其 `buff_meta["family"]` 为 `"swarm"`，`buff_meta["tags"]` 包含 `"multiplicative"`

#### Scenario: resonance_overlord 不再使用 ≥4 门槛与 ×1.5 乘法
- **WHEN** resonance_overlord 已注册，共鸣系 buff 数量 < 4
- **THEN** resonance_overlord SHALL 仍执行 `process_buff()`（若 ramp > 0 则加分），SHALL NOT 受 ≥4 门槛阻断
- **AND** SHALL NOT 对累积加成施加 ×1.5 乘法（resonance_overlord 豁免于通用 ×1.5 规则）
