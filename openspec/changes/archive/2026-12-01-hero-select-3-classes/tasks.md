# hero-select-3-classes 任务清单

## 1. 选人场景预设补齐（scenes/hero_select.tscn）

- [x] 1.1 三个 `hero_icon`（`CenterContainer/HeroCard*/Panel/hero_icon`）的 `mouse_filter` 预设为 Ignore（2），使整张 Panel 承接悬停/点击；保留既有 `unique_id` 等属性不动。验证：场景在编辑器中加载无报错，Inspector 中三处 mouse_filter 均为 Ignore。
- [x] 1.2 新增一个与 `StyleBoxFlat_1by0b` 同几何参数（8px 边宽、8px expand margin、白底）、仅边框色为绿色的 StyleBoxFlat sub-resource。验证：.tscn 中出现新 sub_resource 且三个 Panel 的黑框样式显示不变。
- [x] 1.3 根节点 `confirm_button` 预设 `disabled = true`。验证：运行选人场景，未点击任何卡片时按钮为禁用态（灰显、不可点击）。

## 2. 重写 hero_select.gd（scripts/ui/hero_select.gd）

- [x] 2.1 移除旧路径与死代码：删除 `UI_FONT`/`TITLE_FONT` preload、三处 `add_theme_font_override(_size)`、对 `$CenterContainer/HeroCard/confirm_button` 的全部引用；建立职业↔卡片常量表 `{ "soldier": "HeroCard", "mage": "HeroCard2", "archer": "HeroCard3" }` 与 `selected_hero_id: String = ""`。验证：脚本静态检查无旧路径引用，无 preload 字体。
- [x] 2.2 实现悬停临时高亮：`_ready` 循环给三张卡的 Panel 挂 `mouse_entered`/`mouse_exited`——未选中卡进入→该 Panel stylebox override 切到绿色资源，离开→切回黑色；已选中卡离开不回退（保持绿）。验证：运行场景，鼠标在三卡间移动时仅悬停卡变绿，移开未选中卡回黑，已选卡不回退。
- [x] 2.3 实现点击选中：Panel `gui_input` 判定左键按下→若点击的是新卡则先把旧卡复原（黑框、名称恢复默认色）再置新卡为选中（绿框 + 共享 LabelSettings `font_color` 改绿 + `confirm_button.disabled = false`）；点击已选卡为无操作（无反选）。在共享资源变更处加"至多一张选中"不变量注释。验证：依次点击三卡，选中态随点击切换且旧卡完全复原，重复点击已选卡无变化。
- [x] 2.4 确认流转适配：`confirm_button` 改用新节点路径（场景根子节点）接 `pressed`；`_on_confirm_pressed` 保留原结构（`_is_switching` 锁、`Current.selected_hero = selected_hero_id`、`run_start` 遥测、按钮禁用+“加载中...”、`await SceneTransition.transition_to(&"main", &"stage_start")`），且**不**新增"未选中即 return"守卫。验证：选中士兵后点确认能进入战局（见 4.1）。

## 3. 三职业战局就绪（宽口径）

- [x] 3.1 `scripts/game_manager.gd` 的 `hero_property` 为 `archer` 补 `"class_icon": "res://images/character/Archer-Green.png"`、为 `mage` 补 `"class_icon": "res://images/character/Mage-Cyan.png"`（占位，写法与 soldier 对齐）。验证：无头运行确认法师流程后 `_set_hero_properties` 无取键/加载报错，底部职业图标显示该纹理。
- [x] 3.2 新建六个占位技能状态脚本 `scripts/skills_state/{archer,mage}_skill_{1,2,3}.gd`：均 `extends HeroState`，全部方法保持基类空实现，不设 `Current.skill_num`、不发射 `show_skill_range`/`show_skill_attack`/`skill_attack` 信号、不处理输入。验证：`godot --headless --check-only` 或加载无语法错误；grep 确认占位脚本无上述信号调用。
- [x] 3.3 新建占位技能 UI 场景 `scenes/archer_skills.tscn`、`scenes/mage_skills.tscn`：复制 `soldier_skills.tscn` 结构（保留 GUI 九宫格框、按钮组、快捷键、对共用 `skill_N_ui.gd` 的引用与场景连接），仅把 `hero_ui_1/2/3` 的图标纹理换成对应职业占位图——用 `hero.tscn` SpriteFrames 中该职业 idle 首帧同款 character png + AtlasTexture region 作预设 sub-resource；新场景各自生成新 uid，不改共用脚本。验证：确认法师/弓箭手进入战局后技能容器下成功挂载对应场景实例，三个技能槽 UI 节点存在且无报错。

## 4. 验证与回归

- [x] 4.1 无头回归：运行 `test/scripts/scene/scene_flow_test.gd`（`godot --headless --script`，选人→战局全链路），确认在不新增确认守卫的前提下仍 PASS（英雄按 selected_hero 生成、Current.game_manager 自注册、Tools.game_manager 跟随）。
- [x] 4.2 交互手测（或 scene_flow_visual_test 截图辅助）：① 初始三卡黑框、确认按钮禁用；② 悬停变绿/移开未选回黑/已选不回退；③ 点击选中绿框绿名、切换选中旧卡复原；④ 选中后确认启用，确认法师/弓箭手可进入战局，转场期间重复点击被忽略。
- [x] 4.3 占位技能行为验证：确认法师（或弓箭手）进战局后点击技能图标进入占位状态（无技能范围格子、无攻击结算），右键取消可正常返回常规状态，回合结束/过关复位无报错；确认士兵时技能范围与攻击表现与改动前一致（soldier 行为回归）。
