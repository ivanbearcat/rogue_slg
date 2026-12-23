# Tasks

## 1. 正文内容源（thanks_list.txt）

- [x] 1.1 重写 `thanks_list.txt` 为面板 bbcode 正文：制作人员（BearCat / 引擎署名）、素材鸣谢（现有 5 条，URL 全部 `[url]` 化并用 `[color]` 着色）、字体（融合像素 / 思源黑体）、关于（版本 1.0.0、感谢游玩）四节，节标题用 `[font_size]`+`[color]`；验证：通读文件，所有链接为合法 URL、bbcode 标签配对完整

## 2. 面板场景与脚本

- [x] 2.1 新建 `scenes/credits_ui.tscn`：CanvasLayer（`visible=false`）+ 全屏遮罩 Panel + 羊皮纸 TextureRect + 标题条（Label 文本「制作人员 / 关于」）+ ScrollContainer（偏移照搬 history_scroll，`horizontal_scroll_mode=0`）内嵌 RichTextLabel（`bbcode_enabled=true`、`fit_content=true`、`auto_translate_mode=DISABLED`、融合像素 normal_font 字号 20 深棕正文色）+ 关闭按钮（关闭 Label 文本「关闭」）；验证：Godot 编辑器打开场景无报错、节点层级完整
- [x] 2.2 新建 `scripts/ui/credits_ui.gd`（CanvasLayer）：`_ready` 订阅 `EventBus 'credits_ui'` + 连接关闭按钮；`show` 先用 `FileAccess` 读 `res://thanks_list.txt` 填正文（失败 `push_warning` 一次、正文置空）再显示；`meta_clicked` → `OS.shell_open`（失败仅警告）；`_unhandled_input` 面板可见时响应 `ui_cancel` → `set_input_as_handled`；所有关闭路径（按钮/ESC）经 `event_emit('credits_ui', ['hide'])` 收敛；验证：脚本静态检查通过（编辑器无红字）

## 3. 主菜单接线与打包配置

- [x] 3.1 `splash.tscn` 挂载 `credits_ui.tscn` 实例（`visible=false`，置于 history_ui 之后）；`splash_menu.gd` 给 `history_button2` 接 pressed → `EventBus.event_emit('credits_ui', ['show'])`；验证：主菜单点击按钮面板弹出
- [x] 3.2 `export_presets.cfg` preset.0 `include_filter` 设为 `*.txt`；验证：配置文件写入成功

## 4. 集成验证

- [x] 4.1 手动清单：打开面板正文完整渲染 → 点击链接跳浏览器 → ESC 关闭且不触发其他行为 → 关闭按钮生效 → 面板可见时切语言（标题/关闭即时切换、正文不动）→ 临时改名 thanks_list.txt 后打开（警告一次、正文空、面板可关）→ 还原文件
- [x] 4.2 导出 Windows 包运行：点开面板正文正常显示（验证 include_filter 生效），dev 导出包之外不需要额外操作

## Workflow follow-up

- 归档前先 sync：`openspec sync` 把 delta 需求并入 platform-meta 主 spec（项目规则：归档不得跳过）。
- 归档 change（`openspec archive`）。
