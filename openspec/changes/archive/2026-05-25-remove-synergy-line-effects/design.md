## Context

`buff_system.gd` 是 BuffSystem 全局 autoload，管理所有 Buff 的注册、执行和清理。当前代码中"联动视觉"（synergy visual）与 BUFF 核心逻辑耦合在同一文件中：

- **连线系统**：`synergy_overlay` Control 层 + `_update_synergy_lines()` + `_draw_synergy_line()` + `_find_buff_by_id()`，在每次 `set_*_buff()` / `clear_*_buff()` 时触发全量重绘（清除所有 Line2D 子节点后重新创建）
- **族主光环**：`_apply_overlord_glow()` 函数，对族主家族的 buff_texture 施加 modulate 脉冲 tween，但当前**无任何调用点**
- **核心逻辑**：family/tags/requires 数据模型、`is_requires_satisfied()` / `_try_awaken_dormant_buffs()` 沉睡唤醒、`_apply_overlord_multiplier()` 族主×1.5 乘法、`get_family_count()` / `get_buffs_by_tag()` 查询 API

连线系统的性能问题：每次 Buff 变更都全量销毁+重建所有 Line2D，而非增量更新。移除后消除了这一开销。

## Goals / Non-Goals

**Goals:**
- 从 `buff_system.gd` 中彻底移除连线绘制代码和族主光环代码
- 移除所有 `_update_synergy_lines()` 调用点，使 set/clear 方法不再触发连线重绘
- 确保 BUFF 核心机制（family、requires、dormant、overlord 乘法）零影响
- 更新 `buff-synergy-visual` spec 反映移除状态

**Non-Goals:**
- 不替换连线为其他视觉方案（如高亮边框、分组背景色等）——留给后续 change
- 不重构 BuffSystem 架构（如将视觉层拆分为独立 autoload）
- 不修改 `buff.json` / `debuff.json` 配置
- 不修改任何 `scripts/buff/*.gd` 个别 Buff 脚本

## Decisions

### Decision 1: 直接删除而非条件开关

**选择**: 硬删除连线代码，不保留 feature flag 或配置开关。

**理由**: 连线系统与核心逻辑的耦合点仅在 `_update_synergy_lines()` 调用上，删除后无残留依赖。保留开关增加代码复杂度且无实际用途——如果未来需要新视觉方案，应重新设计而非复用旧连线代码。

**备选**: 添加 `var show_synergy_lines: bool = false` 开关 → 拒绝，因为保留死代码增加维护负担。

### Decision 2: 删除 `_find_buff_by_id()` 辅助函数

**选择**: 删除 `_find_buff_by_id()`，因为它仅被 `_update_synergy_lines()` 的依赖连线逻辑调用。

**理由**: grep 确认无其他调用点。删除后无破坏性影响。

### Decision 3: 删除 `_apply_overlord_glow()` 死代码

**选择**: 删除 `_apply_overlord_glow()` 函数。

**理由**: 该函数当前无任何调用点（grep 确认仅定义处出现），属于未启用的死代码。族主激活的视觉反馈已通过 `_apply_overlord_multiplier()` 中的飘字效果实现。

### Decision 4: spec 使用 REMOVED 而非 MODIFIED

**选择**: 对 `buff-synergy-visual` spec 中的连线渲染、线外观、overlay 节点需求使用 `## REMOVED Requirements`；对族主光环需求使用 `## REMOVED Requirements`。

**理由**: 这些需求被彻底移除，不是修改行为。保留 spec 文件本身作为占位，以便未来在此 spec 下定义新的联动视觉方案。

## Risks / Trade-offs

- **[视觉信息丢失]** → 同族关系和依赖关系不再有视觉指示。缓解：Buff tooltip 中已包含 family 和 requires 信息，玩家可通过悬停查看。未来 change 可添加替代视觉方案。
- **[spec REMOVED 后归档冲突]** → `openspec archive` 会将 REMOVED 需求从正式 spec 中删除。这是预期行为——正式 spec 应反映当前真实状态。
- **[无运行时风险]** → 移除的是纯视觉装饰层，不影响任何游戏逻辑或数据流。