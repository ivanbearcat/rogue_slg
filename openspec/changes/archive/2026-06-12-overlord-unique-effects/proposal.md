## Why

当前6个家族的领主(Overlord)效果高度同质化——5个领主都是"所有XX系加成×1.5"，仅vitality领主是"回血×1.5"。这导致：1) 不管走哪个build路线，领主体验完全一样；2) 领主没有体现各家族的主题特色；3) vitality领主作为唯一异类，在得分维度天然弱势。此外，荆棘护甲(thorn_armor)在蜂群系（进攻家族）中作为防御buff与家族主题矛盾，其副作用"多生成1个史莱姆"对蜂群build反而是正面效果，设计自相矛盾。

## What Changes

- **BREAKING** 移除`buff_system._apply_overlord_multiplier()`中的统一×1.5乘法逻辑
- **BREAKING** 6个领主效果全部重新设计为各自独特的被动效果：
  - **潮涌霸主(swarm)**：每有1个存活史莱姆，蜂群系得分贡献额外+5%（无上限）
  - **金元帝国(coin)**：每回合+2金币，且每回合获得当前金币量20%的分数
  - **共鸣霸主(resonance)**：每有1个共鸣系buff成功触发得分，共鸣倍率+5%（叠层，每关上限50%，每关开始重置）
  - **连击霸主(combo)**：移动力+1，且每消耗1点移动力连击倍率+3%（叠层，每关上限50%，每关开始重置）
  - **绝境霸主(desperation)**：获得1次全局免死（整个run有效），每有1个debuff绝境系得分贡献额外+8%（无上限）
  - **生机霸主(vitality)**：每次回血时，最大生命值+2（移除回血×1.5）
- 删除荆棘护甲(thorn_armor)buff及其所有引用
- 更新6个领主buff脚本的process_buff()实现各自独特逻辑
- 更新buff.json中6个领主的tooltip描述
- 更新tooltip_formatter.gd中领主效果描述映射

## Capabilities

### New Capabilities
- `overlord-unique-effects`: 6个家族领主的独特被动效果实现（替代统一×1.5乘法）
- `overlord-ramp-mechanics`: 叠层/累积机制（共鸣叠层、连击叠层，每关重置，上限封顶）
- `global-death-immunity`: 全局免死机制（绝境霸主的run级1次免死）
- `hp-cap-growth`: HP上限成长机制（生机霸主每次回血HP上限+2）
- `gold-percent-score`: 金币百分比被动得分（金元帝国每回合金币量20%的分数）

### Modified Capabilities
- `buff-overlord`: 领主激活条件不变（同族≥4自动激活），但激活后的效果从统一×1.5改为家族独特效果
- `buff-family-tags`: 蜂群系移除thorn_armor条目

## Impact

- **核心逻辑**: `scripts/autoload/buff_system.gd`（移除_apply_overlord_multiplier统一乘法，新增各家族领主效果分发）
- **6个领主脚本**: swarm_overlord_buff.gd、gold_empire_buff.gd、resonance_overlord_buff.gd、combo_overlord_buff.gd、desperation_overlord_buff.gd、vitality_overlord_buff.gd（从空壳变为实现各自效果逻辑）
- **game_manager.gd**: 移除vitality领主回血×1.5检查逻辑，新增HP上限成长逻辑、全局免死逻辑、金币被动得分逻辑
- **数据文件**: `config/buff.json`（6个领主tooltip更新，删除thorn_armor条目）
- **删除文件**: `scripts/buff/thorn_armor_buff.gd`
- **Tooltip系统**: `scripts/tooltip_formatter.gd`（OVERLORD_EFFECTS映射更新）
- **文档**: `all_buffs_doc.md`（更新领主效果描述，移除thorn_armor）
- **测试**: test/scripts/buff/下领主相关测试需全面重写
