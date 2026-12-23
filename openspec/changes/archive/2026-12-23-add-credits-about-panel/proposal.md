# Proposal

## Why

主菜单已有「制作人员 / 关于」按钮但没有对应功能；素材署名信息散落在根目录 `thanks_list.txt`（其中的第三方素材署名义务没有游戏内的履行出口），玩家在游戏内也无法查看制作信息与素材来源。

## What Changes

- 新增主菜单「制作人员 / 关于」全屏遮罩面板：RichTextLabel 富文本正文（形态 A 静态面板），复用 history_ui 的羊皮纸版式。
- 正文单一真值源 = `thanks_list.txt`：重写为面板正文（bbcode：制作人员 / 素材鸣谢 / 字体 / 关于四节），运行时读取，链接可点击跳转浏览器；后续微调内容只需改这个文本文件。
- 关闭按钮与 ESC 经统一 EventBus 事件出口（`credits_ui` show/hide）收敛，对齐设置面板与历史面板先例。
- `export_presets.cfg` 补 `include_filter`（`*.txt`），使正文文本文件进入导出包（当前 `include_filter=""`，非资源文件默认不打包）。
- 界面文案（面板标题、关闭按钮）使用既有翻译 key（「制作人员 / 关于」「关闭」已全语言覆盖），正文为署名数据型文本不参与翻译。

## Capabilities

### New Capabilities

（无）

### Modified Capabilities

- `platform-meta`: 新增「制作人员与关于面板」需求——主菜单弹窗面板族（设置面板、历史面板同族）的新成员：入口、全屏遮罩、正文来源与降级、关闭出口收敛、ESC 规则、本地化范围豁免。

## Impact

- 新增 `scenes/credits_ui.tscn`、`scripts/ui/credits_ui.gd`。
- 修改 `scripts/ui/splash_menu.gd`（按钮接线）、`scenes/splash.tscn`（挂载面板实例）、`thanks_list.txt`（重写为正文格式）、`export_presets.cfg`（include_filter）。
- 翻译表无需改动（面板标题与关闭按钮 key 已存在）；无 BGM/存档/遥测影响。
