## Why

`main.tscn` 的 `help_ui` 已用标注指出各游戏区域，但玩家无法进一步查看这些区域的规则说明。现有 BUFF、商店等界面已共用 `TooltipManager` 的 BBCode tooltip，本变更将同一能力复用到帮助界面，并以当前代码为准纠正说明中的歧义和错误。

## What Changes

- 为 `help_ui/Panel` 下 17 个帮助项增加与 BUFF 同款的富文本 hover tooltip，涵盖骰型、点数、口袋、分数预告、BUFF/DEBUFF、额外技能、血瓶、经验、护盾、能量、英雄技能、赋能、回合操作、撤回移动和关闭帮助。
- 新增 `help_ui` 专用脚本，用集中字典维护“帮助项 key → BBCode 文案”，并通过节点路径映射完成绑定，便于后续只改文案。
- 复用 `TooltipManager.set_tooltip()`，不新增浮窗实例，不改变现有帮助界面布局与交互。
- `close_help` 绑定到已重命名的 `Panel/close_help` 标注；实际关闭按钮 `Panel/help_button_close` 复用同一文案。
- 帮助界面隐藏时回收仍可能残留的 tooltip；语言切换时重新绑定当前语言文案。
- 依据实际实现修正文案：整次攻击可包含多个骰型而单个分组只取最高分骰型、每 5 级只增加生命上限、精英/BOSS DEBUFF 可提前清除、分数预告与血瓶进度不包含 BUFF 额外追加分数等。
- 默认不修改 `shorcut_key` 现有快捷键面板；其中英雄技能与额外技能的 Q/W/E、1/2/3 对应关系疑似标反，留待单独确认后处理。

## Capabilities

### New Capabilities

- `help-ui-tooltips`: 定义帮助界面各项的富文本 tooltip、集中文案维护、hover 行为、关闭回收及语言刷新行为。

### Modified Capabilities

无。共享 `bbcode-tooltip` / `bbcode-tooltip-system` 的现有行为不变，本变更只新增其消费者。

## Impact

- 新增 `scripts/ui/help_ui.gd`：集中保存帮助文案字典、节点映射及绑定/回收逻辑。
- 修改 `scenes/main.tscn`：仅给 `help_ui` 挂载上述脚本。
- 复用 `TooltipManager`、`RichTextLabel` BBCode 和现有翻译入口；不修改计分、BUFF、技能或回合逻辑。
- 新增帮助界面 tooltip 的场景测试，覆盖节点注册、映射完整性和关闭回收。
