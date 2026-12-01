# hero-select-3-classes 设计

## Context

场景侧已手动改完：`CenterContainer` 变为 HBoxContainer（scale 0.5），内含三张卡 `HeroCard/HeroCard2/HeroCard3`（VBox → `Panel`(PanelContainer, 共享黑边 StyleBoxFlat) → `hero_icon`(TextureRect) + `hero_name`(Label，三个共享同一 LabelSettings)），`confirm_button` 移到场景根节点，三张卡图标均预设为 soldier_icon.png。脚本侧 `hero_select.gd` 仍引用旧单卡路径，`_ready` 即 Node not found。

下游依赖（探索期已确认）：
- `game_manager._set_hero_properties`（game_manager.gd:1314）无条件 `load(properties.class_icon)`，仅 soldier 有该键 → mage/archer 确认后取键报错。
- `game_manager._set_hero_skill_scripts` 按 `<hero_name>_skill_<n>.gd` 路径 `set_script`；`SceneManager.create_scene(<hero_name>_skills)` 挂技能 UI → 仅 soldier 齐备；缺失时 `transition_to("skill_N")` 会把无脚本节点当状态调 `enter()` 崩溃。
- `skill_system.gd:46/57` 按职业名 `call("_show_<hero>_skill_<n>_range/_attack")` → 占位技能脚本不能发射 `show_skill_range`/`show_skill_attack`/`skill_attack` 信号。
- 共用技能 UI（skill_1_ui.gd）已处理"右键取消 → transition_to("move")"与回合复位，占位状态无需自带返回逻辑。
- `hero.tscn` 的 SpriteFrames 已含 archer/mage 的 idle/move/end 动画，`hero.gd` 按 `hero_name + "_idle"` 播放 → 角色本体就绪，缺的只有 class_icon 与技能层。
- `test/scripts/scene/scene_flow_test.gd:21` 直调 `hs._on_confirm_pressed()`（未先选人），splash_leak_regression 同样绕过选人直切场景。

## Goals / Non-Goals

**Goals:**
- 选人界面按方案 A（整卡为悬停/点击命中区）实现悬停临时高亮、点击持久选中、确认门控与既有确认流转。
- 视觉资源全预设：脚本零图片生成/赋值，样式切换只在预设资源间切换。
- 任一可选职业确认后进战局不崩溃（class_icon 键补齐 + 技能占位脚本/场景）。

**Non-Goals:**
- 法师/弓箭手真实技能逻辑、技能范围/攻击表现、技能能量/赋能适配。
- 正式职业图标与占位技能图标美术；选人/技能文案本地化迁移；`CenterContainer` 节点改名（名字已名不副实，但改名牵动场景与脚本路径，收益低）。

## Decisions

- **D1 命中区与信号挂点（方案 A）**：三个 `hero_icon` 的 `mouse_filter` 预设为 Ignore，悬停（`mouse_entered`/`mouse_exited`）与点击（`gui_input` 判定左键按下）全部挂在卡片的 `PanelContainer` 上。理由：命中区=整卡，鼠标在图标与白边间移动时绿框不闪烁；单点接线。备选"仅图标挂信号"（字面贴合原话但边框闪烁）被否。
- **D2 样式切换用共享资源引用切换**：黑框用现有 `StyleBoxFlat_1by0b`，场景新增一个同几何参数、绿边框的 sub-resource；悬停/选中统一用"该 Panel 的 stylebox override 在黑/绿两个共享资源间切换"实现。三个 `hero_name` 共享的 LabelSettings 直接改 `font_color`（绿/默认白）表达选中。正确性依赖不变量"任意时刻至多一张选中卡、且绿态视觉不分化"（悬停绿==选中绿、未悬停未选中==黑）。备选"每卡独立 StyleBox/LabelSettings"（支持未来多选/差异化高亮）被否——冗余且改动面大；若未来引入反选或多选，需先拆共享资源（见 Risks）。
- **D3 选中状态模型**：脚本仅一个 `selected_hero_id: String = ""`（空=未选）。职业↔卡片映射用常量表（`{"soldier": "HeroCard", "mage": "HeroCard2", "archer": "HeroCard3"}`，与 `hero_property` 键序、卡片文案一致），`_ready` 循环接线。点击已选卡为无操作；点击他卡先复原旧卡再置新卡。
- **D4 确认门控只靠按钮禁用态**：`_on_confirm_pressed` 不加"未选中即 return"守卫——`scene_flow_test` 直调该方法且未选人，加守卫会打破既有回归；UI 路径由场景预设 `disabled = true` + 选中后启用承担。确认流程其余保持原样（预加载、`Current.selected_hero` 赋值、`run_start` 遥测、禁用+文案"加载中..."、`await SceneTransition.transition_to(&"main", &"stage_start")`、`_is_switching` 锁）。
- **D5 脚本样式死代码清理**：删除 `UI_FONT`/`TITLE_FONT` preload 与三处 `add_theme_font_override(_size)`——LabelSettings 优先级高于 theme override，且 confirm_button 字体/字号已场景预设，这些代码现为无效代码；脚本不再 preload 任何字体。
- **D6 class_icon 占位**：`hero_property` 为 archer 补 `"res://images/character/Archer-Green.png"`、mage 补 `"res://images/character/Mage-Cyan.png"`（与 soldier 的写法对齐）。整图作为底部职业图标观感粗糙，属预期占位；后续出正式图标只换这两个路径，不影响契约。
- **D7 占位技能状态脚本**：六个新脚本 `extends HeroState`，全部方法保持基类空实现（不设 `Current.skill_num`、不发射任何信号、不处理输入）。这样：点击占位技能图标 → 进入空状态（无范围格子）；右键由共用 UI 转 `move`；回合结束/换关复位照常；`skill_system` 的职业名派发路径完全不被触发。备选"让占位脚本发范围信号+在 skill_system 补空方法"被否——无意义的耦合面。
- **D8 占位技能 UI 场景**：复制 `soldier_skills.tscn` 结构生成 `archer_skills.tscn`/`mage_skills.tscn`（保留 GUI 九宫格框、按钮组、快捷键与共用 `skill_N_ui.gd` 脚本引用），仅把 `hero_ui_N` 的图标纹理换成对应职业占位图：用 `hero.tscn` SpriteFrames 中该职业 idle 第一帧的同一张 character png + AtlasTexture region 作为占位图标（纯预设 sub-resource，认得出职业）。tooltip 走共用脚本的 `hero_id=="soldier"` 过滤，占位场景自然无 tooltip，无需改共用脚本。新场景 uid 用新建时编辑器生成值。
- **D9 交互接线不引入新机制**：不新增 autoload、事件或配置文件；全部改动收敛在 hero_select 脚本/场景 + hero_property 两键 + 六个占位脚本 + 两个占位场景。

## Risks / Trade-offs

- [共享 LabelSettings 的 font_color 是全组生效] → 依赖"至多一张选中"不变量，并在脚本处注释警示；未来引入反选/多选时必须先给三个 label 拆独立 LabelSettings。
- [占位技能可点进空状态，玩家可能困惑"技能没效果"] → 接受为宽口径的已知代价；tooltip 为空 + 无范围格子已是最小可感知差异；后续做真实技能时一并解决。
- [class_icon/占位技能图标观感粗糙] → 显式登记为占位（D6/D8），换正式美术不改行为。
- [整卡命中区使名称区域（Panel 外的 label）不触发悬停] → 名称在卡片视觉分组下方且默认字号大，实际不会产生歧义；如需覆盖可后续把信号上移到 VBox。
- [HBox scale 0.5 下的输入坐标] → 引擎按变换后坐标系派发 gui 事件，无需脚本补偿；用可视化回归（scene_flow_visual_test 截图）人工核验。
- [场景文件含编辑器私有 `unique_id` 属性] → 修改 `.tscn` 时保留既有属性、只增不改，避免用户编辑器加载异常。

## Migration Plan

单次落地，无数据/存档迁移（`selected_hero` 默认值 soldier 不变，存档读档路径不受影响）。回滚 = 还原 `hero_select.gd`、`hero_select.tscn`、`game_manager.gd` 三处 + 删除新增的六个占位脚本与两个占位场景，无顺序依赖。

## Open Questions

（无——悬停区域与收口口径已由用户拍板为 A/宽。）
