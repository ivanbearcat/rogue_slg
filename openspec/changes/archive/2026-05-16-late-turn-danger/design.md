## Context

当前游戏每回合固定生成3只史莱姆（`Current.slime_create_num = 3`），10回合内节奏完全均匀。后期回合没有紧迫感，玩家缺乏"时间不够了"的压力。关卡提示系统已有 `stage_effect_label`（RichTextLabel）和 `stage_effect_ui`（Control）用于显示关卡切换效果。

## Goals / Non-Goals

**Goals:**
- 第8、9、10回合史莱姆生成数量翻倍（3→6），制造后期压力
- 第8回合开始显示"危险⚠️"提示，使用已有的 `stage_effect_label` 机制
- 提示在回合开始时触发，与关卡提示使用相同的视觉效果

**Non-Goals:**
- 不修改前期（1-7回合）的史莱姆生成数量
- 不修改目标分数或回合上限
- 不新增UI组件（复用已有的 `stage_effect_label`）

## Decisions

### Decision 1: 史莱姆翻倍的实现方式

**选择**: 在 `_pre_create_slime()` 中，根据 `Current.count_round` 动态调整 `slime_create_num`。当回合数为8、9、10时，将 `Current.slime_create_num` 临时设为6。

**理由**: `_pre_create_slime()` 已经使用 `Current.slime_create_num` 作为生成数量上限，只需在调用前根据回合数调整该值即可。`slime_plus_one_buff` 等buff仍然在此基础上叠加。

**替代方案**: 直接在 `_pre_create_slime()` 中硬编码翻倍逻辑——不够灵活，无法与buff叠加。

### Decision 2: 危险提示的触发时机

**选择**: 仅在第8回合开始时触发一次危险提示，不在9、10回合重复显示。

**理由**: 提示的目的是让玩家意识到"进入了危险阶段"，一次提示足够传达这个信息。每回合重复显示会干扰游戏节奏。第8回合是危险阶段的起点，在此触发最合理。

### Decision 3: 提示内容

**选择**: 显示"危险⚠️"文字，使用 `stage_effect_label` 的 typewriter 效果（与关卡提示相同的动画）。

**理由**: 简洁明了，与关卡提示风格一致，玩家一眼就能理解。

## Risks / Trade-offs

- **[后期难度大幅上升]** → 史莱姆翻倍后棋盘可能很快被填满，玩家需要更激进的击杀策略。这是预期效果——制造紧迫感。但需要实际测试确保不会导致必败局面。Mitigation: 先实现，测试后调整翻倍倍率。
- **[与buff叠加]** → `slime_plus_one_buff`（+1史莱姆）在翻倍基础上叠加，8回合可能生成7只史莱姆。这可能过于密集。Mitigation: 翻倍逻辑应修改 `slime_create_num` 的基础值，buff在此基础上+1是合理的。