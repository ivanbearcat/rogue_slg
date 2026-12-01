## Why

帮助界面新增了"骰型组合"标注节点（`help_ui/Panel/dice_type_desc`），但 `help_ui.gd` 的 `HELP_TOOLTIPS` 字典尚无对应条目，悬停无任何反应。玩家只能从"骰型倍率"说明中间接推断五种骰型如何组成，缺少每种骰型的直接组合规则与示例。

## What Changes

- 在 `help_ui.gd` 的 `HELP_TOOLTIPS` 字典新增 `dice_type_desc` 条目：五种骰型（对子、顺子、同色、同对、同顺）各自的组合方式，每种骰型附一个小例子，沿用现有 BBCode 标题/配色/分隔线风格
- 更新 `test/scripts/scene/help_ui_tooltip_test.gd`：`EXPECTED_KEYS` 加入 `dice_type_desc`（17 → 18），并补充骰型组合文案的关键内容断言（含示例）
- 更新 `openspec/specs/help-ui-tooltips/spec.md`：帮助项枚举列表加入"骰型组合"，并新增需求约束骰型组合描述与结算规则一致（含去重、同组取最高等细节）

## Capabilities

### New Capabilities

（无）

### Modified Capabilities

- `help-ui-tooltips`: "帮助项富文本悬停提示"需求的帮助项枚举新增"骰型组合"；新增需求约束骰型组合说明与 `scoring_algorithm.gd` 结算行为一致（各骰型组合条件、顺子/同顺重复点数去重、同组同时满足多种骰型只取最高分）

## Impact

- `scripts/ui/help_ui.gd`：`HELP_TOOLTIPS` 字典加一个 key，无绑定逻辑改动
- `test/scripts/scene/help_ui_tooltip_test.gd`：期望 key 数量与内容断言更新
- `scenes/main.tscn`：节点已存在，无需改动
- 无计分、技能、回合结算逻辑影响（spec"现有帮助交互保持不变"继续适用）
