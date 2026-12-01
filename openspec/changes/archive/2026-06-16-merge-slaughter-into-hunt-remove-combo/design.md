## Context

当前buff系统有9个家族（swarm/coin/resonance/slaughter/desperation/vitality/hunt/swift/evolution）+ 1个独立combo系。杀戮系仅3个buff（走位大师、史莱姆爆破、屠戮盛宴），连击系仅1个buff（连击涌潮）。两个系都无法凑够4个激活霸主，且连击霸主代码已损坏（引用不存在的 `BuffSystem.combo_ramp`）。

buff的family字段是纯配置驱动——各buff脚本的代码逻辑不依赖family字符串，family仅在以下位置使用：
- `BuffSystem.get_family_count()` — 霸主激活判定
- `BuffSystem._track_family_contribution()` — 家族贡献追踪
- `TooltipFormatter` — UI显示家族颜色和名称
- `buff.gd` 的注释

## Goals / Non-Goals

**Goals:**
- 将杀戮系3个buff的family从 `slaughter` 改为 `hunt`，使其归入猎杀系
- 删除杀戮霸主(slaughter_overlord_buff.gd)及其相关基础设施（slaughter_ramp、increment_slaughter_ramp）
- 删除连击系：移除combo_surge_buff.gd、combo_overlord_buff.gd，从buff.json中删除combo_surge条目
- 清理所有slaughter/combo的UI映射、测试代码、注释
- 以代码为准同步buff.json

**Non-Goals:**
- 不修改走位大师/史莱姆爆破/屠戮盛宴的玩法逻辑（仅改family归属）
- 不重新设计猎杀霸主的机制（保留现有"猎杀系得分额外+15%"）
- 不调整buff价格或稀有度
- 不处理双系列buff `mass_kill_heal` 的 vitality 部分（仅将 slaughter 改为 hunt）

## Decisions

### D1: 杀戮霸主的叠层机制不迁移到猎杀霸主

**选择**: 直接删除 slaughter_ramp + increment_slaughter_ramp，不将"移动力消耗叠层"机制并入猎杀霸主。

**理由**: 猎杀霸主已有独立的"猎杀系得分额外+15%"机制，两者设计哲学不同。杀戮霸主的"移动力消耗叠层"与猎杀系的"针对性击杀"主题不匹配。强行合并会导致猎杀霸主过于复杂。

**替代方案**: 将杀戮霸主的叠层逻辑迁入猎杀霸主 → 拒绝，违反单一职责，增加维护成本。

### D2: 屠戮盛宴(mass_kill_heal)的双系列处理

**选择**: family从 `"vitality,slaughter"` 改为 `"vitality,hunt"`。

**理由**: 保持双系列buff模式不变，仅替换家族名。屠戮盛宴同时为生机系和猎杀系贡献霸主进度。

### D3: 连击涌潮(combo_surge)直接删除而非迁移

**选择**: 删除combo_surge及其脚本，不迁移到其他家族。

**理由**: 连击涌潮依赖 `Current.consecutive_score_turns`（连续得分回合数），这是combo系独有的概念，与任何现有家族的主题都不匹配。且该buff仅1个，无法支撑一个家族。

### D4: combo_overlord_buff.gd 中引用的 BuffSystem.combo_ramp 不存在

**选择**: 直接删除文件，无需在BuffSystem中清理combo_ramp（因为从未添加过）。

**理由**: combo_ramp从未在buff_system.gd中声明，说明combo霸主从未真正工作过。

## Risks / Trade-offs

- [猎杀系buff数量从4增至7] → 猎杀霸主更容易激活（4/7 vs 4/4），可能影响游戏平衡 → 可通过后续调整猎杀霸主激活阈值或效果来平衡
- [删除combo_surge后，依赖consecutive_score_turns的玩法消失] → 该机制本身使用率低，影响有限
- [存档兼容性] → 如果存档中保存了slaughter/combo系的buff实例，加载时可能出错 → 需要在存档加载逻辑中添加兼容处理（将slaughter映射为hunt，忽略combo系buff）
