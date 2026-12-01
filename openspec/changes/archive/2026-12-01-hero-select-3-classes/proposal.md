# hero-select-3-classes

## Why

选人场景 UI 已手动改为三张职业卡（士兵/法师/弓箭手），但 `hero_select.gd` 仍按旧的"单英雄卡"节点树编写：`$CenterContainer/HeroCard/confirm_button` 路径已失效（确认按钮移到了场景根节点），`_ready` 首帧即报 Node not found，场景无法初始化。同时，三职业虽在选人界面可选，但确认法师/弓箭手进入战局会在 `game_manager._set_hero_properties` 处崩溃（`hero_property` 缺 `class_icon` 键、`*_skills` 技能场景与技能状态脚本不存在），选人 UI 的"三职业可选"是虚假承诺。

## What Changes

- **重写 `scripts/ui/hero_select.gd`**：适配新的三卡节点树，移除对旧路径的引用；脚本不再动态生成/赋值任何图片，图标等视觉资源全部使用场景预设（场景里已挂好的 TextureRect texture、LabelSettings、StyleBox）。
- **场景预设补齐（`scenes/hero_select.tscn`）**：
  - 三个 `hero_icon` 的 `mouse_filter` 设为 Ignore，让整张卡 Panel 承接悬停/点击（方案 A）；
  - 新增一个与现有黑色 StyleBox 同几何参数、绿色边框的 StyleBoxFlat sub-resource；
  - `confirm_button` 预设 `disabled = true`。
- **卡片交互（新行为）**：
  - 鼠标悬停在卡片上 → 该卡 Panel 边框变绿（临时）；移开且未选中 → 恢复黑色；
  - 点击卡片 → 选中该职业：边框固定为绿，下方名称字体颜色变绿（共享 LabelSettings 的 font_color）；点击另一张卡切换选中，旧卡自动退回黑框；无反选；
  - 未选中任何职业时 `confirm_button` 禁用；选中后启用。
- **确认流转（保留既有契约）**：`Current.selected_hero = selected_id` → `run_start` 遥测 → 帘幕转场进战局（`stage_start` 信号时序不变，见 `scene-transition-intro-performance` 规格）；沿用 `_is_switching` 防重复点击锁。
- **三职业战局就绪（宽口径）**：
  - `game_manager.hero_property` 为 `archer` / `mage` 补 `class_icon` 路径（占位复用 `images/character/` 下的角色图，后续可换正式图标）；
  - 新建 `archer_skills.tscn` / `mage_skills.tscn` 占位技能 UI 场景（复制 soldier_skills 结构，技能图标用占位图）；
  - 新建 `archer_skill_1/2/3.gd`、`mage_skill_1/2/3.gd` 占位技能状态脚本（纯空实现：不 emit `show_skill_range` / `skill_attack`，避免 `skill_system` 的 `call("_show_<hero>_skill_<n>_range")` 找不到方法而报错；右键取消等共用 UI 逻辑照常）。
- **不做**：法师/弓箭手真实技能逻辑、技能范围/攻击表现、正式职业图标美术、选人界面文案本地化迁移。

## Capabilities

### New Capabilities

- `hero-select`: 选人界面三职业卡片的交互与确认流转——悬停临时高亮、点击持久选中（边框+名称变色）、确认按钮随选中状态门控、确认后按既有转场契约进入战局。
- `hero-class-battle-readiness`: 选人界面展示的每个职业确认后进入战局的最低就绪底线——职业图标资源可加载、技能状态脚本与技能 UI 场景存在占位、占位技能为无范围无攻击的空状态且不破坏士兵既有行为。

### Modified Capabilities

（无——`scene-transition-intro-performance` 与 soldier 技能 UI 相关规格的需求均不变。）

## Impact

- **代码**：`scripts/ui/hero_select.gd`（重写）、`scripts/game_manager.gd`（仅 `hero_property` 常量表加两个键）。
- **场景**：`scenes/hero_select.tscn`（预设补齐）、新建 `scenes/archer_skills.tscn`、`scenes/mage_skills.tscn`。
- **脚本新增**：`scripts/skills_state/{archer,mage}_skill_{1,2,3}.gd` 六个占位脚本。
- **测试影响**：`test/scripts/scene/scene_flow_test.gd:21` 直调 `_on_confirm_pressed()`（未先选人）。确认入口不加"未选中即 return"守卫（UI 路径由 disabled 门控），该回归无需改动即应继续通过。
- **风险**：确认法师/弓箭手后可进战局，但技能为占位（点击技能图标进入空状态、右键/回合流转正常、无范围无攻击）；底部 UI 职业图标暂用角色整图占位，观感粗糙属预期。
