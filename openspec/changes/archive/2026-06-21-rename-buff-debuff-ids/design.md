## Context

当前buff/debuff的ID命名存在两类问题：
1. **过度描述性**：如`full_range_slime_double_score`、`attack_power_slime_score_increase`，ID过长且直接描述实现而非概念
2. **缺乏风格化**：如`disable_points`、`move_down`，与游戏中其他buff的诗意命名不统一

游戏已有成熟的命名范式：简洁、2-4字的中文+对应英文ID（如"狂潮碾压/tide_crusher"、"铁壁/iron_wall"）。本次变更为6个buff和13个debuff重新设计ID和名称，使其符合既有风格。

## Goals / Non-Goals

**Goals:**
- 为19个buff/debuff设计新的`ID`和`中文名称`，使其简洁、有辨识度、风格一致
- 在所有引用点（JSON配置、脚本文件名、脚本内部引用、图标路径、测试文件）同步更新
- 确保重命名后游戏功能不受影响

**Non-Goals:**
- 不改变任何buff/debuff的效果逻辑、数值、触发条件
- 不改变family/tags等元数据
- 不涉及其他已命名良好的buff/debuff
- 不涉及UI布局或视觉变更

## Decisions

### 1. 命名原则

**决策**: 新ID采用`概念名`而非`功能描述`，2-3个英文单词；中文名采用2-4字意象化命名。

**理由**: 与现有命名一致（如`iron_wall`而非`defense_plus_one`，`tide_crusher`而非`slime_count_eight_score_boost`）。

**替代方案**: 保持功能描述式命名 → 排除，因为与已有风格冲突且冗长。

### 2. 重命名范围

**决策**: 仅改ID和名称，不改family/tags/buff_type等字段。

**理由**: 这些字段是逻辑标识，与命名风格无关。改ID已足以解决辨识度问题。

### 3. 脚本文件重命名策略

**决策**: 脚本文件名从`旧ID_buff.gd`改为`新ID_buff.gd`，同时更新JSON中的`buff_res`/`debuff_res`路径。

**理由**: 文件名与ID保持一致是项目的既定惯例，便于查找和维护。

**替代方案**: 保留旧文件名仅改JSON中的ID → 排除，会导致文件名与ID不一致，增加维护混乱。

### 4. 图标文件处理

**决策**:
- 已有专属图标（非`res://icon.svg`）的buff：重命名图标PNG文件以匹配新ID，更新JSON中的`buff_icon`路径
- 使用通用`res://icon.svg`的buff/debuff：无需处理图标

**理由**: 图标文件名与ID对齐是既有惯例。

### 5. 全局引用搜索策略

**决策**: 对每个旧ID执行全项目grep搜索，确保所有引用点（game_manager.gd、buff_system.gd、测试文件等）都被更新。

**理由**: 避免遗漏引用导致运行时找不到buff/debuff。

## Risks / Trade-offs

- **[遗漏引用]** → 缓解：每个旧ID执行全项目搜索，确认所有引用点
- **[存档兼容性]** → 缓解：此游戏无持久化存档依赖buff_id，无兼容问题
- **[git历史追踪]** → 缓解：文件重命名可能使git blame追踪变难，但影响有限
- **[测试文件更新量]** → 缓解：测试文件中有大量旧ID引用，需逐一更新；但属于机械性替换
