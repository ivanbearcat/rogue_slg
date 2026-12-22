# Proposal

## Why

主菜单「历史」按钮入口已存在但未实现（点击仅打印占位文案），玩家打完一局后没有任何回顾入口：本局得分、结束时间只在结算瞬间可见，之后无处可查。游戏记录日志（Telemetry JSONL，每局一个文件）已在持续落盘，数据现成，此时补齐「读日志 → 历史列表」成本最低；同时 run 文件目前无限累积，需借本次一并定界。

## What Changes

- 主菜单历史面板（`splash.tscn` 内 history_ui 分支，已手动搭好骨架）补全为可用的历史记录界面：
  - 每行一条战局记录 = buff_board 样式行：左侧本局总得分、右侧本局结束时间，附胜/败小标
  - 竖向排列、倒序（最新一局在最上）；列表裁在 paper_texture 范围内，超出部分经右侧纵向滚动条滚动
  - 无记录时显示空态文案；只展示带 run_end 行的完整局（中途崩溃无 run_end 的文件跳过）
  - 界面结构全部以场景节点表达：行模板为独立小场景，运行时代码只实例化并填值，不 new() 控件
- 遥测 run_end 事件 payload 增补 `total_score`（本局总得分，与结算画面毛收入口径一致）；旧记录缺该字段显示「—」
- 遥测 run 文件保留策略：run_start 时修剪，仅保留最近 50 个 `run_*.jsonl`（不触碰 device.cfg 等非 run 文件）
- 清理 history_ui 的复制残留：换专用脚本（现挂 end_settlement_ui.gd）、修 process_mode、移除 buff_row 残留节点、接通「历史」打开与「关闭」收口

## Capabilities

### New Capabilities

- `run-history`: 战局历史记录界面能力——从游戏记录日志读取完整局记录并展示（倒序列表、每行分数/结束时间/胜负、paper_texture 内滚动边界、空态）。

### Modified Capabilities

- `platform-meta`: 遥测 JSONL 事件流需求变化——run_end 事件增补本局总得分字段；新增 run 文件保留上限（run_start 时修剪最旧文件）行为。

## Impact

- `scripts/autoload/telemetry.gd`：run_end payload 增补；新增 run 文件修剪（run_start 收口调用，遥测禁用态跳过）
- `scenes/splash.tscn`：history_ui 分支节点补全与残留清理（以编辑器场景节点操作为主）
- 新增 `scenes/history_row.tscn`（行模板场景：九宫格底板 + 分数/胜负/时间标签）
- 新增 `scripts/ui/history_ui.gd`（挂 history_ui 节点：开合、读日志、实例化行并填值）
- `scripts/ui/splash_menu.gd`：「历史」按钮接线（对齐 setting_ui 的 EventBus 出口先例）
- 翻译表：确认/补录新增界面文案 KEY（源文本即 KEY）
- 测试：遥测补字段与修剪、历史列表构建（含空态/倒序/缺字段回退）沿用 `test/scripts/scene/` 探针惯例
