## 1. 文案与目标映射

- [x] 1.1 新增 `scripts/ui/help_ui.gd`，按 design D5 建立覆盖 17 个 key 的 `HELP_TOOLTIPS` BBCode 字典；用脚本或编辑器搜索确认所有 key 存在、无占位文案、无重复 key
- [x] 1.2 在 `help_ui.gd` 实现默认 `Panel/<key>` 目标解析，并为 `close_help` 指定 `Panel/close_help` 与 `Panel/help_button_close` 两个目标；用测试或调试打印确认每个 key 至少解析到一个 `Control`，且只有 `close_help` 是双目标

## 2. 绑定与生命周期

- [x] 2.1 在 `help_ui.gd` 的 `_ready()` 中遍历字典，以 `tr()` 取当前语言文案并调用 `TooltipManager.set_tooltip()`；运行场景后检查 `TooltipManager._tooltip_data`，确认全部帮助项已注册且文案非空
- [x] 2.2 连接 `help_ui.visibility_changed`，界面隐藏时调用 `TooltipManager.hide_tooltip()`；触发显示中的帮助 tooltip 后隐藏 `help_ui`，确认两个 tooltip popup 均不可见
- [x] 2.3 处理 `NOTIFICATION_TRANSLATION_CHANGED`，重新遍历并绑定文案；切换 TranslationServer locale 后检查已注册文本更新为目标语言，节点映射保持不变
- [x] 2.4 在 `scenes/main.tscn` 为 `help_ui` 挂载 `scripts/ui/help_ui.gd`；headless 加载 `main.tscn`，确认脚本实例化、无解析错误且帮助界面布局节点数量不变

## 3. 集成验证

- [x] 3.1 新增 `test/scripts/scene/help_ui_tooltip_test.gd` 与测试场景，断言 17 个 key 均有目标、`close_help` 同时注册 `close_help` 和 `help_button_close`、所有注册文本非空；运行 headless 测试并确认全部 PASS
- [x] 3.2 在测试中断言关键文案口径：多骰型组合相加且同分组不重复叠加、每 5 级仅生命上限 +1、分数预告排除 BUFF 追加分、DEBUFF 可提前清除、英雄技能 1/2/3、额外技能 Q/W/E；运行 headless 测试并确认对应断言通过
- [x] 3.3 在窗口模式悬停帮助界面顶部、底部和左右边缘条目，确认 tooltip 不超出视口、长文案可完整阅读；记录检查结果
- [x] 3.4 检查最终差异只包含 `scripts/ui/help_ui.gd`、`scenes/main.tscn` 的脚本挂载和新增测试；确认未改动 `shorcut_key` 面板、`game_manager.gd` 或任何计分/技能/回合逻辑
