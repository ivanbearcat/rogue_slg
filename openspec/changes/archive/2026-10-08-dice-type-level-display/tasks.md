# Tasks

## 1. 等级颜色字典

- [x] 1.1 在 `scripts/skill_system.gd` 顶部新增 `const LEVEL_COLORS`（lv1-4 字体+描边 hex、lv5 rainbow 串），值取自 main.tscn 静态范例的 theme_override 精确值。验证：脚本无解析错误（godot --headless --check-only 或编辑器加载无报错）。

## 2. 动态渲染

- [x] 2.1 在 `skill_system.gd` 新增渲染辅助函数：给定 (骰型名, 骰子数) 生成 bbcode 文本（wave 包裹 + level=clamp(count-1,1,5) 的 lv 文本颜色 + count 个 分隔与图标拼接）。验证：与静态范例逐字符对比 lv1-4 结构一致、lv5 含 [rainbow]。
- [x] 2.2 修改 `_show_dice_panel(dice_type_point)`：渲染前先把 5 行 RichTextLabel 全部清空，再对每个命中骰型（dice_type != "none"）写入动态文本，沿用与倍率相同下标取 `dice_type_point[2][index]`。验证：运行游戏框选触发双骰型时，各按自身骰子数定级且未命中行空白。

## 3. 重置行为

- [x] 3.1 修改 `_reset_dice_panel()`：清空 5 行 RichTextLabel 文本（连同现有框线/倍率重置一起）。验证：攻击结算后 5 行全部空白，再次框选显示正常（幂等）。

## 4. 集成验证

- [ ] 4.1 手动 QA：一次攻击同时触发对子+同色（数量不同），确认两行各自显示各自等级颜色、图标数、未触发行空白；7/8 骰骰型显示 lv5+7 或 8 图标；结算后全部清空。
