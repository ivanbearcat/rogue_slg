## 1. 技能 popup 场景与 TooltipManager 扩展

- [x] 1.1 新建 `scenes/skill_tooltip_popup.tscn`：样式沿用 `tooltip_popup.tscn`（PanelContainer+StyleBoxFlat），结构为 动画区 Control 容器（预留 `AnimatedSprite2D` 位置，`mouse_filter=IGNORE`）+ RichTextLabel（名称/描述）；动画区声明 `custom_minimum_size` 防止布局塌陷。验证：场景文件加载无错，节点树完整
- [x] 1.2 TooltipManager 实例化第二个 popup，并把 `_position_at_mouse`/`_position_at` 参数化为可操作任意 popup 的公共私有函数。验证：现有 BUFF/coin 技能/商店/精英BOSS tooltip 显示位置与边界钳制行为不变（hover 冒烟）
- [x] 1.3 新增 `show_skill_tooltip()`（鼠标旁显示、await 后定位）与 `set_skill_tooltip(button, skill_row)`（沿用防重连的 hover 挂接写法），`hide_tooltip()` 同时回收两个 popup 并互斥可见。验证：enter 显示技能 tooltip、exit 关闭，文本 tooltip 与技能 tooltip 不同屏叠加
- [x] 1.4 技能行文本装配：名称+描述生成 BBCode（复用 `TooltipFormatter` 数值着色范式），动画字段缺失时切为纯文本占位模式（隐藏动画区）。验证：无动画字段行 hover 仅显示文本、无报错

## 2. 帧动画切帧与播放

- [x] 2.1 实现切帧 helper：按 `anim_cols/anim_rows/anim_frame_begin/anim_frame_end` 从 sheet 生成逐帧 AtlasTexture → SpriteFrames（fps、loop 模式），以 sheet 路径为 key 静态缓存。验证：用 `soldier_skill1_sheet.png` 生成帧序列，单帧 region 为 200×198、帧数等于配置范围帧数
- [x] 2.2 动画节点接入：AnimatedSprite2D 居中于动画区容器；每次显示前重置到第 0 帧并播放，隐藏时暂停。验证：hover 期间循环播放，移出暂停，再次悬浮从头重播
- [x] 2.3 尺寸与鼠标穿透：动画区 minimum size = 单帧 × `anim_scale`（默认 1.0），动画节点与文本节点 `mouse_filter=IGNORE`。验证：popup 定位尺寸正确、动画区不拦截鼠标导致 tooltip 丢失

## 3. 行数据与按钮接入

- [x] 3.1 新建 `config/hero_skill.json`：士兵技能1 行含完整动画字段（sheet/网格/帧范围含排除第4行尾部 4 空帧/fps/loop/scale），技能2、3 行仅文本字段作为占位。验证：`Tools.load_json_file` 读取成功且行结构完整
- [x] 3.2 `soldier_skills.tscn`/`skill_1_ui.gd` 三按钮接入 `set_skill_tooltip`，并清空按钮原生 `tooltip_text`。验证：悬浮技能1弹出动画 tooltip，技能2/3 纯文本占位，无原生窗口双显
- [x] 3.3 集成回归：BUFF 图标 → 技能按钮切换时同屏仅一个 tooltip；hover 期间鼠标移动位置固定、边界翻转正常。验证：跨场景手动冒烟

## 4. 收尾验证

- [x] 4.1 运行 `openspec validate --change add-hero-skill-anim-tooltip` 通过；按 spec 场景逐条手动验证（循环播放、空帧排除、占位退化、互斥、暂停重播、无双显）
