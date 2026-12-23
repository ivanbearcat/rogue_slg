# Design

## Context

- 主菜单按钮已在 `splash.tscn`（`history_button2`，文案「制作人员 / 关于」），`splash_menu.gd` 未接线。
- 项目内面板先例：`history_ui`（splash 内嵌 CanvasLayer：全屏遮罩 + 羊皮纸贴图 + ScrollContainer + 关闭按钮，EventBus `history_ui` show/hide 自订阅收敛）；`setting_ui`（独立场景实例 + EventBus show）。ESC 契约见 platform-meta「设置面板」需求。
- 正文数据已有雏形：根目录 `thanks_list.txt`（世界地图 CC0、骰子、UI 包、图标、音效 5 条）。
- `export_presets.cfg` 当前 `include_filter=""`：`.txt` 等非资源文件默认不进导出包，运行时读取会落空。
- 翻译 key「制作人员 / 关于」「关闭」已存在于 `locale/translations.csv`（10 语言全覆盖），界面文案本地化零成本。
- 导出元信息：产品名 Dice Slime、公司 BearCat、版本 1.0.0。

## Goals / Non-Goals

**Goals:**

- 主菜单可打开「制作人员 / 关于」面板，正文以 RichTextLabel 富文本渲染。
- 内容后续微调门槛最低：改一个文本文件、下次打开即生效，不进编辑器。
- 版式与开合行为与现有面板族一致（羊皮纸、EventBus 收敛、ESC 规则）。

**Non-Goals:**

- 滚动字幕动画、多页签、点击/按键跳过（名单体量不需要）。
- 正文多语言化（署名与许可以来源原文呈现；后续如需，再把内容搬回翻译表）。
- 版本号动态读取（`application/config/version` 目前不存在；正文里静态写版本行，后续可选优化）。
- 面板间互斥逻辑（现有面板均为全屏遮罩，鼠标路径上不可叠加，维持现状）。

## Decisions

**D1 形态与版式：复用 history_ui 羊皮纸版式，独立场景实例挂载。**
新增 `scenes/credits_ui.tscn`（CanvasLayer，`visible=false`）+ `scripts/ui/credits_ui.gd`，在 `splash.tscn` 以实例挂载——对齐 `setting_ui` 的独立场景先例，避免本已臃肿的 `splash.tscn` 再内嵌百行节点；版式（全屏黑遮罩、居中羊皮纸、标题条、ScrollContainer 区域、关闭按钮位置）逐项照搬 history_ui，视觉语言统一。
备选：内嵌进 `splash.tscn`（与 history_ui 一致）——否，splash.tscn 已是全项目最大场景且带大量 .tmp 杂物，独立场景更好维护。

**D2 正文单一真值源 = `thanks_list.txt`，运行时读取。**
每次打开面板用 `FileAccess` 读 `res://thanks_list.txt` 填入 RichTextLabel（`bbcode_enabled = true`）。
理由：用户明确「做完自己微调」——改 txt 是最低摩擦路径（任意编辑器、dev 下重开面板即生效），且署名数据与代码天然分离。
备选：正文内嵌 tscn 的 `text` 属性（打包零顾虑、能进翻译表）——否：多行 bbcode 在检查器里编辑体验差，且与「自己微调」诉求相悖；后续若要本地化正文，届时再把内容迁入翻译表（帮助页已有多行 bbcode 进 CSV 的先例）。

**D3 打包与降级。**
`export_presets.cfg` 的 `include_filter` 设为 `*.txt`，保证导出包内可读。读取失败（文件缺失/打开失败）静默降级：`push_warning` 一次、正文置空、面板照常开合——对齐遥测「写盘失败静默降级不阻塞」先例。

**D4 本地化范围：界面文案翻译、正文豁免。**
面板标题 Label 文本 = `制作人员 / 关于`、关闭按钮 = `关闭`，均为既有翻译 key（场景源文本即 KEY 的既有机制自动生效）。正文经代码赋值，RichTextLabel 设 `auto_translate_mode = DISABLED`：署名/许可/URL 是数据型文本，与「语言下拉等专有名词数据不参与翻译」先例同构，同时避免自动翻译破坏 bbcode 标签。语言热切换时面板无需重建任何动态行（`NOTIFICATION_TRANSLATION_CHANGED` 分支不需要）。

**D5 链接交互。**
正文内链接用 `[url=...]` 标签，`meta_clicked` 信号 → `OS.shell_open`；链接文字在正文中用 `[color]` 显式着色（不依赖 RichTextLabel 主题项是否可配）。打开失败仅控制台警告，不影响面板状态。

**D6 关闭收敛与 ESC。**
事件名 `credits_ui`，`show` 先重读正文再显示、`hide` 收敛出口（对齐 history_ui D6 模式）。关闭按钮与 ESC 都只 `event_emit('credits_ui', ['hide'])`；`_unhandled_input` 捕获 `ui_cancel` 时面板可见才响应，并 `set_input_as_handled`，满足「本次 ESC 不再触发其他 ESC 行为」契约。

**D7 正文排版。**
ScrollContainer（区域照搬 history_scroll 偏移，`horizontal_scroll_mode = 0`）内放 `fit_content = true` 的 RichTextLabel（`size_flags_horizontal = 3`）；normal_font 用融合像素 12px（与面板族一致）、字号 20、深棕正文色，节标题用 bbcode 加大字号/变色。正文四节：制作人员（BearCat / 引擎署名）、素材鸣谢（现有 5 条，URL 全部 `[url]` 化）、字体（融合像素、思源黑体）、关于（版本 1.0.0、感谢游玩）。

## Risks / Trade-offs

- [导出包漏配过滤导致读不到 txt] → 任务清单含「导出后验证正文可读」；即便漏配也有 D3 静默降级兜底，不阻塞。
- [正文含 bbcode，txt 手改可能破坏渲染] → 语法面窄（仅 `[url]`/`[color]`/`[font_size]`），破坏面仅限本面板正文；微调时按文件内既有格式复制行即可。
- [`OS.shell_open` 在个别环境失败] → 仅警告，面板行为不受影响。
- [txt 不翻译导致其他语言玩家看到中文署名] → 有意的取舍（署名以来源原文呈现）；如未来需要多语言，走 D2 备选路径迁入翻译表。

## Migration Plan

纯增量：新增场景/脚本、改一处接线与导出过滤、重写 txt。无存档、数据、遥测影响。回滚 = 删除实例与接线即可。
