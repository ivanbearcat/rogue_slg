## Context

现有 BUFF 文本 tooltip 体系：`TooltipManager`（autoload CanvasLayer，layer=100）持有唯一 popup `tooltip_popup.tscn`（PanelContainer + RichTextLabel，BBCode、fit_content 自动撑开），提供 `show_tooltip()`（鼠标旁出现后固定）/ `set_tooltip()`（为任意 Control 挂 tooltip）/ `update_text()`（hover 期间刷新）/ `hide_tooltip()`，视口边界自适应定位。英雄技能按钮在 `soldier_skills.tscn`（skill_1~3_button，TextureButton），hover 目前只做高亮，另有原生 `tooltip_text = "使用能量"`。

Godot 4 的 BBCode `[img]` 只支持静态图，AnimatedTexture 已弃用 → 帧动画必须以真正的动画节点放进 popup，无法走纯文本管线。动画素材为横平竖直的等帧网格 sheet（10列×4行，单帧 200×198），适合程序化切帧；视口 1280×720、stretch=viewport。

## Goals / Non-Goals

**Goals:**

- hover 英雄技能按钮 → 弹出与 BUFF tooltip 同款的技能 tooltip：名称/描述文本 + 循环播放的技能演示动画。
- 动画能力做成通用机制：换 sheet、调帧率/帧范围/缩放只改行数据，不改代码。
- 与现有 tooltip 体系共用同一套显隐纪律与边界定位逻辑。

**Non-Goals:**

- 不改 BUFF/coin 技能/商店等现有文本 tooltip 行为与布局。
- 不做 hover 期间跟随鼠标移动的 tooltip（维持"出现后固定"既有行为）。
- 暂不为 coin 技能/商店图标接入动画（机制预留，行数据字段天然可扩展）。
- 不做多语言/复杂排版变化（沿用 TooltipFormatter 的着色范式）。

## Decisions

**D1. 独立技能 popup，而不是扩展现有 tooltip_popup.tscn**

- 技能 tooltip 的内容模型是"整行技能数据（文本+动画参数）"，而现有 popup 的输入是一段 BBCode 字符串；扩展现 popup 需要把它重构成"文本/动画双模式"，触碰所有现有 tooltip 共用的场景文件（低风险但真实的回归面）。
- 做法：新增 `scenes/skill_tooltip_popup.tscn`，`TooltipManager` 持有第二个 popup 实例；其中不属于定位的部分（`_position_at_mouse`/`_position_at` 只操作传入的 popup）抽成私有公共函数供两个 popup 复用；`hide_tooltip()` 同时隐藏/结算两个 popup，`visible` 互斥语义不变。
- 否决的替代：扩展现 popup（内容模型拧巴+回归面）；每技能各建独立固定 popup（不可维护，数据驱动无从谈起）。

**D2. AnimatedSprite2D + 运行时切帧生成 SpriteFrames，按 sheet 路径缓存**

- 启动或首次 hover 时按行数据的网格参数把 sheet 切成逐帧 AtlasTexture（region=单元格矩形），装配 SpriteFrames 后交给 AnimatedSprite2D 播放；切帧结果以 sheet 路径为 key 存静态缓存字典，避免每次 hover 重复分配。
- 选择理由：播放语义全套现成——`animation_speed`（fps）、`loop_mode`、`play()/pause()/stop()`、`animation_finished`；TextureRect 换 region 的方案要手搓帧步进，Sprite2D+`hframes/vframes` 则把帧率/循环/重播逻辑全部手工化，均为劣选。切帧 helper 通用化后，后续任何 sheet 素材直接复用。
- AnimatedSprite2D 是 Node2D，放进 Control 布局需手动居中：动画区用固定 `custom_minimum_size` 的 Control 容器兜住（尺寸 = 单帧 × scale），sprite 定位在容器中心。这也正是 popup 定位依赖 `get_combined_minimum_size()` 的必要条件。

**D3. 播放语义：默认循环 + 帧范围可配**

- 默认 `loop` 循环播放（素材本身即是循环叙事：站立 → 施放 → 结算 → 回站立）；hover 期间一直播，`hide_tooltip()` 时 `pause()`（或 `stop()`），下次显示前重置到第 0 帧重播。
- 行数据提供 `anim_frame_begin` / `anim_frame_end`（默认覆盖全部有效帧），可裁掉素材首尾衔接不流畅的帧；空帧（该 sheet 右下 4 格）据此排除。

**D4. 数据驱动：新增 config/hero_skill.json 行数据**

- 行结构对齐 `config/coin_skill.json` 范式：`hero_id`、`skill_num`、`skill_name`、`skill_tooltip`，动画字段 `anim_sheet / anim_cols / anim_rows / anim_frame_begin / anim_frame_end / anim_fps / anim_loop / anim_scale`。
- 动画字段缺失 → tooltip 仅显示文本（占位模式）。士兵技能 2/3 先按此占位；日后补 sheet 只需补 JSON 行字段。
- 否决的替代：硬编码字典（不贴项目既有 config JSON 范式，扩展面差）。

**D5. 显示尺寸：默认 1.0×（200×198），scale 数据可调**

- 素材帧即游戏内渲染面的原生分辨率截图，1× 在 1280×720 视口内最锐利（避免缩放模糊），宽度恰好落在 250px 文本 tooltip 的常规宽度内；如视觉偏大/偏小，调 JSON 的 `anim_scale` 即可。
- 像素过滤：维持引擎默认（linear），在 ≤1× 缩小显示时比 nearest 少锯齿；若日后放大显示再切 `TEXTURE_FILTER_NEAREST`。

**D6. 接入方式：图标容器 hover 挂接 + 清理原生 tooltip**

- 悬停目标为整个技能图标框（`skill_1/2/3` MarginContainer，含图标主体），而非图标正下方的细条 TextureButton——按钮实体仅约 28×6.5px，实际无法悬停（真机矩形定位确认）；图标容器自带的 mouse_entered/mouse_exited 高亮连接与 tooltip 挂接并存（manager 防重连写法只管理本体系的连接）。
- 接入沿用 `TooltipManager.set_tooltip(shop_icon, ...)` 的既有 idiom：新增 `set_skill_tooltip(node, skill_row)`，内部连 `mouse_entered/mouse_exited`，enter → `show_skill_tooltip()`，exit → `hide_tooltip()`。
- 接入即清空按钮原生 `tooltip_text`，避免原生提示与自定义 popup 双显。

## Risks / Trade-offs

- [抽公共定位函数触碰现有文本 tooltip 路径] → 仅函数提取、行为不变；验证 buff/coin/商店 tooltip 与精英/Boss `show_tooltip_at` 两条路径定位不变。
- [动画 popup 顶住鼠标、hover 丢失致闪烁] → 动画节点与文本节点 `mouse_filter = IGNORE`（与现有 RichTextLabel 一致），popup 不拦截鼠标。
- [重复 hover 反复切帧造成开销] → SpriteFrames 静态缓存按 sheet 路径复用；隐藏时暂停动画节点。
- [循环首尾接缝跳变] → 帧范围数据可配，裁剪衔接不自然的帧。
- [双 tooltip 同屏] → 接入时清理原生 `tooltip_text`；`set_skill_tooltip` 断开旧连接再连接（沿用 manager 现有的防重连写法）。
- [popup 高度较大（约 300px）在较小窗口内容易顶边] → 沿用现有边界钳制逻辑（超界翻转到鼠标另一侧），1× 素材高度在 720 视口内余量充足。

## Migration Plan

纯增量功能：落地顺序为 技能 popup 场景 → TooltipManager 扩展（先抽公共定位并回归验证文本 tooltip 不变，再加载第二个 popup）→ 切帧 helper 与缓存 → JSON 行数据 → 按钮接入。回滚只需断开按钮接入并加载旧版 tooltip_manager/文本 popup 即可，不涉及存档或全局状态。

## Open Questions

- （无不安待决项。`anim_scale=1.0` 的视觉大小如不合意，属素材期可调数据，不阻塞方案与任务拆分。）
