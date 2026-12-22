# Design

## Context

- `splash.tscn` 的 history_ui 分支已手搭骨架（复制自 end_settlement_ui）：Panel → paper_texture → buff_board / 标题九宫格 / end_button「关闭」，挂的仍是 `end_settlement_ui.gd`（复制残留），`process_mode = 2`（WHEN_PAUSED）与 buff_row 图标行也是残留；`splash_menu.gd` 的「历史」按钮仅打印占位。
- 数据源即遥测 JSONL（`user://telemetry/run_<时间戳>_<id>.jsonl`，每局一个文件）：信封含 event/ts/stage/round/coins/hp/score；run_end payload 含 result 与 max_once_score。**结算口径的本局总得分（`Current.run_score_earned` 毛收入）从未落盘**，信封 `score` 在 run_end 时刻是 `Current.total_score`（失败=死时本关分，胜利≈过关清零相关值），口径不可用。
- 现有 run 文件无限累积，无任何修剪机制。
- 项目先例：`buff_texture.tscn` 行条目由父层实例化并填值（无条目脚本）；`setting_ui` 经 EventBus `'setting_ui'` ['show'/'hide'] 出口开合、面板自订阅、多关闭路径收敛；场景测试用 `test/scripts/scene/` 探针。

## Goals / Non-Goals

**Goals:**

- 历史面板在 splash.tscn 内完善为可用界面：倒序完整局列表（左分数、右结束时间、胜负标）、纸面边界内纵向滚动、空态
- 行模板场景化（`scenes/history_row.tscn`），运行时代码只实例化+填值，不 new() 控件
- run_end 遥测补 `total_score`；run 文件 50 局保留修剪
- 清理复制残留（脚本、process_mode、buff_row）并接通打开/关闭

**Non-Goals:**

- 记录详情页/行点击展开、历史统计聚合（胜率/场均分等）
- 行内英雄、关卡进度等更多字段（日志已有，本期不上屏，留作后续扩展）
- 遥测上传、跨设备同步、无限历史保留（摘要归档方案不采用）
- 已有旧记录的分数补算（不做事后估算）

## Decisions

**D1 分数口径：run_end payload 增补结算同口径三值与本局 buff 清单**
run_end payload：`total_score: Current.run_score_earned`（总得分毛收入）、`total_coins: Current.run_coins_earned`（总金币毛收入）、`max_once_score: Current.max_once_score`（单次最高，原有字段）、`buffs: _run_buffs.duplicate(true)`（本局 buff/debuff 获得清单快照，与结算 buff 板同源；行内只渲染 buff.json 命中的 buff，debuff 不上屏，对齐结算先例）。写入在 `_on_run_end` 现有「payload 先写、后清 run 引用」的顺序内完成，无需新事件。旧记录缺字段 → 行内显示「—」（buffs 缺 → 不渲染图标），不伪造数值。备选：信封 score（口径混歧，弃）、由 stage_clear 事后求和（负向减分与失败局误差大，宁缺勿错，弃）。

**D2 保留策略：run_start 收口内修剪，上限 50 局**
`telemetry.gd` 新增 `_prune_old_runs(keep)`：列 `TELEMETRY_DIR` 下 `run_*.jsonl`，按文件名倒序（文件名内嵌启动时间戳，可排序）保留最新 `keep-1` 个，其余删除（腾出本局新文件后总数 ≤50）。仅匹配 `run_` 前缀 `.jsonl`，device.cfg 等不碰；`_disabled` 时跳过（写盘已停，新文件不再产生，修剪无意义且省 IO）。备选：UI 侧只读限量（文件仍无限涨，弃）、摘要归档（全史保留但实现重，弃）。常量 `MAX_RUN_FILES := 50` 单点定义。

**D3 读取：打开面板时全量读取（≤50 文件）并按 run_end 的 ts 排序**
`DirAccess` 取 `run_*.jsonl` 文件名列表 → 逐文件 `FileAccess.get_as_text()` 拆行找 run_end 行（文件为几十行的 KB 级文本，全读可接受）→ 收集 `{ts, result, total_score, total_coins, max_once_score, buffs}` → 按 `ts` 降序。排序真值用 run_end 的 ts 而非文件名序：文件名序≈结束序但严格不等（先开始的长局可能后结束），50 文件量级下全读成本可忽略，正确性优先。结束时间用 `Time.get_datetime_dict_from_unix_time` + 时区偏移格式化为本地 "YYYY-MM-DD HH:MM"（4.8 API 实证：`Time.get_time_zone_from_system()` 返回 `{bias(分钟), name}`，偏移 = bias×60；旧名 get_time_zone_info 已不存在）。解析失败的行/文件跳过（宁缺勿错；非 `{` 开头的行不进 JSON 解析，避免引擎报错噪音）。

**D4 节点化分工：行模板独立场景，无行脚本；行高统一，BUFF 超宽经区内横向滚动**
`scenes/history_row.tscn`：根 PanelContainer（board.png 区域 StyleBoxTexture 底板）内单行 HBoxContainer：result_label（行首胜负标，88px 列、居中；运行时按胜/败绿/红着色——共享 LabelSettings 资源不可逐实例改色，故用实例级 self_modulate 调制白字，黑描边不受影响）、score_label/coins_label/max_once_label 三数值列（各 88px 固定列宽，列起点统一 98px 节奏，溢出省略号截断）、buff_scroll（ScrollContainer：横向 AUTO / 纵向禁用，条高固定，内含 buff_icons HBoxContainer——图标超宽时区内出横向滚动条，行高保持统一）、time_label（右侧 172px）。行内图标运行时实例化 `buff_texture.tscn` 填值（结算 buff 板同款，约 24px、rich tooltip），间距与字段列一致。无行脚本；文本溢出按 4.8 枚举 `OVERRUN_TRIM_ELLIPSIS`（=3；旧枚举名 OVERRUN_ELLIPSIS 已不存在，数值含义亦变，勿用 2）。

**D5 主面板挂点与残留清理**
面板保留在 `splash.tscn` 内原地完善（手搭产物不迁移）。挂 `scripts/ui/history_ui.gd`（替换 end_settlement_ui.gd）；`process_mode` 恢复默认 INHERIT（主菜单不暂停，WHEN_PAUSED 收不到输入属复制残留 bug）；删除 buff_row 残留；ScrollContainer 裁在 paper_texture 内（`horizontal_scroll_mode = DISABLED`，纵向滚动条居右，样式用 theme override 在场景里调）；列表行为 VBoxContainer。`%unique_name` 引用沿用分支内现有命名。

**D6 开合接线：对齐 setting_ui 的 EventBus 出口先例**
`splash_menu._on_history_pressed` → `EventBus.event_emit('history_ui', ['show'])`；`history_ui.gd` 自订阅 `'history_ui'`：show 先重建列表再显示，hide（含关闭按钮）收敛到统一出口。备选：splash_menu 直接持有节点引用直连（与 setting_ui 模式不一致，弃）。

## Risks / Trade-offs

- [旧记录无 total_score] → 显示「—」占位；不为旧数据事后估算
- [修剪删文件不可恢复] → 仅匹配 `run_*.jsonl` 且上限单点定义；遥测为本地匿名数据、无上传管道；若需保底，未来可加「归档前导出」而不阻塞本期
- [清理 splash.tscn 误伤既有节点] → 改动严格限于 history_ui 分支；任务含打开主菜单的手动 smoke 验证
- [分数/时间文本超行宽] → 行模板内 Label 配置溢出截断/最小区间宽度，编辑器里定稿
- [动态行数 vs 节点化约束的张力] → 动态部分仅「实例化行场景 ×N」，与结算 buff 图标同一先例，风险已验证
- [已删旧 run 文件不随回滚恢复] → 迁移计划注明：回滚代码可还原，被修剪的旧遥测文件不可恢复

## Migration Plan

1. 先落遥测（补字段 + 修剪）：此后每局自带 total_score；旧文件保持原样可读
2. 再落读取 + 界面（行模板场景 → history_ui.gd → 场景节点完善 → 接线）
3. 无数据迁移：旧记录缺字段走「—」回退；修剪自下一局 run_start 生效
4. 回滚：还原脚本与场景即可；被修剪删除的旧 run 文件不可恢复（可接受，本地匿名遥测）

## Open Questions

无——分数口径、保留策略、面板位置、节点化方式均已在探索阶段与用户确认。
