## Context

当前 buff 系统的 family 字段支持逗号分隔的多派系（如 `"vitality,hunt"`），但全游戏仅 `mass_kill_heal` 一个 buff 使用此特性。双派系支持代码散布在 3 个核心位置：

1. `BuffSystem.get_family_count()` — 用 `split(",")` 遍历匹配
2. `BuffSystem._track_family_contribution()` — 用 `split(",")` 分别累加
3. `TooltipFormatter.format_buff()` — 用 `split(",")` 渲染多色标和领主进度

mass_kill_heal 的机制是"单次击杀>3只史莱姆回1HP"，其回血效果天然属于 vitality 派系。之前被设为双派系是因为它从 slaughter 系迁移而来时保留了 vitality 归属，但 hunt 归属并不合理——击杀数量只是触发条件，效果本质是回血。

## Goals / Non-Goals

**Goals:**
- 将 mass_kill_heal 的 family 从 `"vitality,hunt"` 改为 `"vitality"`
- 删除所有双派系支持代码（split(",") 逻辑），简化为直接字符串比较
- 同步更新测试 mock 和规格文档

**Non-Goals:**
- 不修改 mass_kill_heal 的玩法逻辑（击杀>3回1HP 不变）
- 不修改 mass_kill_heal 的价格、稀有度、时序
- 不调整 hunt/vitality 霸主的激活阈值或效果
- 不修改其他 buff 的 family 归属

## Decisions

### D1: mass_kill_heal 归入 vitality 而非 hunt

**选择**: family 改为 `"vitality"`

**理由**: 屠戮盛宴的效果是回血（`player_hp += 1`），这是 vitality 派系的核心主题。击杀数量只是触发条件，不是效果本身。hunt 派系的核心是"击杀加分"，而 mass_kill_heal 不加分只回血。

**替代方案**: 归入 hunt → 拒绝，效果与 hunt 派系主题不匹配。

### D2: 删除而非保留双派系基础设施

**选择**: 彻底删除 split(",") 逻辑，改为直接 `buff.family == family_name` 比较

**理由**: 当前无任何 buff 需要双派系。保留无用基础设施违反 YAGNI 原则，且增加代码理解成本。如果未来需要双派系，可以重新引入。

**替代方案**: 保留双派系代码但无调用者 → 拒绝，死代码增加维护负担。

### D3: TooltipFormatter 家族行渲染简化

**选择**: 从 split(",") 循环改为直接单族系渲染

**理由**: 删除双族系后，所有 buff 的 family 都是单字符串或空字符串，无需循环处理。

## Risks / Trade-offs

- [hunt 派系 buff 计数从 6 降为 5] → 猎杀霸主激活难度略微增加，但 5 个 buff 仍远超 4 个阈值，影响极小 → 无需调整
- [存档兼容性] → 如果存档中保存了 mass_kill_heal 的 family 为 `"vitality,hunt"`，加载后 family 字段会从 buff.json 重新读取而非从存档恢复，因此无兼容性问题
