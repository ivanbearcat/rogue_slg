# Design: 卡牌效果浮动改为固定 ±2 绝对值

## Context

浮动逻辑集中在一个函数：`scripts/game_manager.gd` 的 `_fluctuate_card_effects()`（约 899-915 行），由 `_set_level_up_card()` 在每次生成三张升级卡牌时逐条调用。卡牌描述 `_generate_card_description()` 基于浮动后的值生成，改动自动传导到 UI 文案，无需额外修改。

现有配置 `config/card_level_up.json` 中 add/sub 基准值全集：2/3/4/5/6/7/8/10/12/20/25。

## Goals / Non-Goals

**Goals:**

- add/sub 效果值浮动区间改为 [value - 2, value + 2] 的均匀整数分布。
- 下限保底 0（不再钳制到 1）。
- 保持 mul 与不浮动类型（set/swap/copy_from/set_to_max/set_to_avg）行为原样。

**Non-Goals:**

- 不改配置文件（仅改运行时逻辑）。
- 不改 mul 增量浮动的 ±20% 规则。
- 不做按卡牌分档的差异化浮动（方案 B 已被否决）。
- 不处理"浮动到 0 后是否跳过该效果执行"——值 0 照常生效，减 0/加 0 即无实际影响，属可接受设计。

## Decisions

### D1: 绝对偏移 `[v-2, v+2]` 而非比例浮动

比例浮动在数学上不可能同时命中 7→[5,9]（±28.6%）与 2→[0,4]（±100%），两者共同形态是基准值 ±2。用户已确认方案 A（全卡统一 ±2），大值卡相对波动收窄（20→±10%，25→±8%）是设计预期：大值卡本应更稳。

代码改动（add/sub 分支）：

```gdscript
# 现在
var fluctuated_val = roundi(value * randf_range(0.8, 1.2))
new_effect["value"] = maxi(fluctuated_val, 1)

# 改为
var v := roundi(value)
new_effect["value"] = randi_range(maxi(v - 2, 0), v + 2)
```

替代方案对比：
- 调大百分比系数（如 ±30%）：2 依然浮[1,3]，命中不了 [0,4]，否决。
- 分档（小值 ±2 绝对、大值 ±20%）：规则分裂成两条且存在 9→10 处的相对波动陡变，用户选择统一规则，否决。

### D2: 下限 0，不再 `maxi(..., 1)`

`randi_range(maxi(v - 2, 0), v + 2)` 自带 0 下限；删除原 `maxi(fluctuated_val, 1)`。用户明确接受"减 0 点"/"加 0 点"出现在卡面上。

### D3: `roundi(value)` 防御性取整

`randi_range` 要求 int 参数。当前配置值均为整数，但用 `roundi` 保护未来可能的非整数配置来源（原代码同样先 `roundi`，习惯一致）。

### D4: 常量 2 内联，不提取配置项

±2 目前是单一全局设计决策，无可调需求；提取成常量或 Excel 列属于过度设计。未来若要按卡牌差异化浮动，再引入配置列。

## Risks / Trade-offs

- [大值卡（20/25）波动收窄，抽卡惊喜感下降] → 设计预期，proposal 已声明；若后续体验反馈不佳，可在新 change 中引入分档或加大大值偏移。
- [现有测试断言 ±20% 行为会失败] → 任务清单包含更新 `test/scripts/scene/level_up_card_select_test.gd` 中的浮动假设断言。
- [出现"加 0"卡被视为废卡] → 无实际数值影响，且概率低（2 值卡仅 1/5 出 0）；接受。

## Migration Plan

单函数行为变更，无数据迁移。回滚即还原 `_fluctuate_card_effects()` 的 add/sub 分支。

## Open Questions

无。
