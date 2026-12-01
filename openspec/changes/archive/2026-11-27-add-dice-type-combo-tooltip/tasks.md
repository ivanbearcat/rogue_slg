## 1. 文案实现

- [x] 1.1 在 `scripts/ui/help_ui.gd` 的 `HELP_TOOLTIPS` 字典新增 `dice_type_desc` 条目：金色标题"骰型组合"+ 分隔线 + 五种骰型各一行（类型名 + 组合条件 + 内联小例子，对照设计 D2/D3 选取）+ 顺子/同顺去重说明 + 同组只取最高提示，BBCode 配色沿用现有风格；完成后检查 `_bind_tooltips()` 无需改动即自动注册

## 2. 测试更新

- [x] 2.1 更新 `test/scripts/scene/help_ui_tooltip_test.gd`：`EXPECTED_KEYS` 加入 `dice_type_desc`（注释 17 → 18），断言 `HELP_TOOLTIPS` key 数量为 18；验证：headless 运行该测试脚本
- [x] 2.2 参照 `dice_type` 的断言方式为 `dice_type_desc` 补充内容断言：五种骰型名（对子/顺子/同色/同对/同顺）齐全、含示例标记、含去重措辞、含同组取最高措辞；验证：headless 运行该测试脚本全部通过（含视口边界与角落定位既有检查）

## 3. 规格同步与验证

- [x] 3.1 运行 `openspec validate add-dice-type-combo-tooltip --strict`，确认 delta spec 通过校验
- [x] 3.2 实现完成后按 spec 场景人工核对：悬停"骰型组合"标注显示说明、移出隐藏、跨项移动不叠加、语言切换后文案重绑，现有帮助交互（布局/关闭/计分）不变
