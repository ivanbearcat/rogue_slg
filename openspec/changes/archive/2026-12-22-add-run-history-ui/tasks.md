# Tasks

## 1. 遥测层：run_end 补字段与 run 文件修剪

- [x] 1.1 `telemetry.gd` `_on_run_end` payload 增补 `total_score: Current.run_score_earned`（保持 payload 先写、后清 run 引用的现有顺序）；验证：跑一局后检查 `user://telemetry/run_*.jsonl` 末行含 total_score 且与结算画面总得分一致
- [x] 1.2 `telemetry.gd` 新增常量 `MAX_RUN_FILES := 50` 与 `_prune_old_runs(keep)`，在 `_on_run_start` 写入新文件后调用：仅匹配 `run_*.jsonl`、文件名倒序保留最新 keep-1 个、`_disabled` 时跳过、device.cfg 不动；验证：探针伪造 55 个 run 文件后触发 run_start，目录内 ≤50 且最旧被删、未超限时不删、非 run 文件原样（对齐保留上限规格三场景）

## 2. 记录读取 API（设计 D3：打开面板时全量读取，按 ts 排序）

- [x] 2.1 `telemetry.gd` 新增只读 API `get_run_history(limit := MAX_RUN_FILES)`：DirAccess 列 `run_*.jsonl` → 逐文件取 run_end 行 → 收集 `{ts, result, total_score}`（缺字段记 null）→ 按 ts 降序返回，非完整局（无 run_end）剔除；宿主选 telemetry 以便探针直测；验证：探针造临时 run 文件（含总分 / 缺总分 / 缺 run_end）断言倒序、null 回退、非完整局剔除
- [x] 2.2 run_end ts → 本地 "YYYY-MM-DD HH:MM" 格式化（`get_datetime_dict_from_unix_time` + `get_time_zone_info` 偏移）；验证：并入 2.1 探针断言格式串

## 3. 行模板场景（节点化，无行脚本；行高随 BUFF 换行自动撑高）

- [x] 3.1 重构 `scenes/history_row.tscn`：根 PanelContainer（board.png 区域 StyleBoxTexture 底板，自动撑高）内 HBoxContainer：score_label/coins_label/max_once_label 三数值列（固定列宽、溢出省略号截断）、result_label 胜负标、buff_row（HFlowContainer 可换行）、time_label（右）；`text_overrun_behavior` 用 4.8 枚举 OVERRUN_TRIM_ELLIPSIS（=3）；验证：编辑器打开核对布局
- [x] 3.2 行模板冒烟：探针实例化多行并按固定节点路径填值（含「—」回退），断言结构（PanelContainer 底板、五标签 + buff_row 固定路径、截断枚举值、无行脚本）与文本正确

## 4. 主面板场景与脚本（留在 splash.tscn 内完善）

- [x] 4.1 `splash.tscn` history_ui 分支节点操作：换挂 `scripts/ui/history_ui.gd`、`process_mode` 恢复默认 INHERIT、删除 buff_row 残留、新增 ScrollContainer（`horizontal_scroll_mode = DISABLED`，右侧纵向滚动条 theme override 在编辑器调）+ VBoxContainer 行容器 + 空态 Label，全部编辑器节点表达，运行时不 new() 控件；验证：编辑器打开确认结构与残留清理
- [x] 4.2 `history_ui.gd`：自订阅 `'history_ui'` ['show'/'hide']（对齐 setting_ui 先例）；show → 清行容器 → 按 `get_run_history` 结果实例化 history_row 填值（缺 total_score/total_coins/max_once_score 显示「—」；缺 buffs 不渲染图标；无记录显示空态）+ BUFF 图标按 buff.json 查表实例化 buff_texture 挂 rich tooltip（结算同款，buff.json 单次加载内存查）；关闭按钮收敛到统一 hide 出口；验证：探针/手动 smoke 打开-关闭-再打开（空态与刷新两场景）

## 5. 接线与集成

- [x] 5.1 `splash_menu.gd` `_on_history_pressed` → `EventBus.event_emit('history_ui', ['show'])`；验证：主菜单点「历史」弹出面板，关闭后可再次打开
- [x] 5.2 文案 KEY 核对与补录：「历史记录」「关闭」「暂无记录」及胜负标记文案以源文本为 KEY 进翻译表；面板处理 `NOTIFICATION_TRANSLATION_CHANGED` 重建动态行（对齐语言热切换规格）；验证：语言热切换后面板文案随新语言显示
- [x] 5.3 集成 smoke：完整跑一局到结束 → 退回主菜单 → 打开历史：新局在最上、总分=结算总得分、总金币=结算总金币、单次最高=结算单次最高、BUFF 图标与结算一致（悬停出 tooltip）、结束时间与胜负正确；再验证旧格式文件（无 total_score）显示「—」（自动化链探针 test/scripts/history/history_chain_probe.tscn 18/18；真人完整对局 smoke 由用户执行）
- [x] 5.4 回归：运行既有 splash_menu / telemetry 相关探针测试，确认无回归（splash_leak_regression EXIT_CODE=0 PASS；RunTotals 探针 25/0）

## 6. 修订轮：行内容扩展为结算同口径五项 + BUFF 图标（用户修订，2026-12-22）

- [x] 6.1 `telemetry.gd` `_on_run_end` payload 增补 `total_coins: Current.run_coins_earned` 与 `buffs: _run_buffs.duplicate(true)`（单次最高 max_once_score 为原有字段）；同步更新平台遥测规格增量与 design D1；验证：并入遥测探针 A 段断言（伪造 buff 清单后 run_end 末行含 total_coins/buffs）
- [x] 6.2 `telemetry.gd` `get_run_history` 收集 `total_coins/max_once_score/buffs`（缺字段记 null，buffs 缺失剔除单行不剔除）；验证：并入遥测探针 C 段断言（含/缺两态）
- [x] 6.3 4.8 API 对齐修正：`format_run_end_time` 改用 `Time.get_time_zone_from_system()`（返回 {bias 分钟, name}，偏移=bias×60；旧名 get_time_zone_info 不存在）；`history_row.tscn` 溢出枚举值 3（OVERRUN_TRIM_ELLIPSIS，数值含义已变）；探针同步；验证：遥测探针 C2 格式串交叉验证 + 行探针截断断言
- [x] 6.4 修订轮二（用户反馈）：胜负列前置至行首（88px 列，四列起点统一 98px 节奏），并按胜/败绿/红着色（实例级 self_modulate 调制白字，不改共享 LabelSettings）；验证：并入行/UI 探针断言
- [x] 6.5 修订轮二：BUFF 区由换行撑高改为横向滚动条（ScrollContainer 横向 AUTO / 纵向禁用、条高固定，内含 HBox 图标行），行高恢复统一；规格/设计同步；验证：探针 + 用户目视

## Workflow follow-up

- 归档前先 sync：把 delta 需求并入对应主 spec（openspec sync），再 archive（项目规则：归档不得跳过 sync）。
- 归档后验证：主 spec 中 run-history 能力与 platform-meta 遥测需求为最终态。
