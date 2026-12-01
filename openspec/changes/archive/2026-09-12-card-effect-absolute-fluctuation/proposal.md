# Proposal: 卡牌效果浮动改为固定 ±2 绝对值

## Why

升级后选择卡牌时，卡牌效果值基于基准值按比例浮动（±20%），导致小基准值卡牌实际波动为零或被下限截断：基准值 2 的卡浮动后恒为 2（无变化），基准值 1 的卡也被 `maxi(..., 1)` 保底压平。设计意图是让每次升级抽到同一张卡时有真实的数值差异感。

## What Changes

- **BREAKING**：升级卡牌 add/sub 类效果的浮动规则从「基准值 × [0.8, 1.2]（四舍五入、最小 1）」改为「基准值 ± 2 的整数区间 [value-2, value+2]（保底 0）」。
- 浮动下限从 1 放宽到 0：基准值 2 的卡可在 [0, 4] 浮动，允许出现"减 0 点"/"加 0 点"的效果值，卡牌描述照实显示。
- mul 类（倍率）及其他 operate 类型（set、swap、copy_from、set_to_max、set_to_avg）的浮动/无浮动行为保持不变。
- 影响范围覆盖现有全部 add/sub 配置值（2/3/4/5/6/7/8/10/12/20/25），大值卡（20/25）的相对波动相应收窄（±10%、±8%），属设计预期。

## Capabilities

### New Capabilities

- `card-effect-fluctuation`: 升级卡牌效果值生成时的随机浮动规则（区间、分布、下限、各操作类型差异）。

### Modified Capabilities

（无——`level-up-cards` 现有 spec 为空壳无要求，不作为修改目标。）

## Impact

- 代码：`scripts/game_manager.gd` 中 `_fluctuate_card_effects()`（约 899-915 行）的 add/sub 分支；调用方 `_set_level_up_card()` 无需改动。
- 数据：`config/card_level_up.json` 无需改动（仅改运行时浮动逻辑）。
- 行为：三张升级卡牌的展示数值（`card_description` 由浮动后值生成，自动随之变化）。
- 测试：`test/scripts/scene/level_up_card_select_test.gd` 及相关卡牌测试需核对浮动假设。
