# Tasks: end-settlement-ui

## 1. 数据层：单次最高得分累积

- [x] 1.1 `scripts/autoload/current.gd` 新增 `max_once_score: int` 变量，并在 run 重置链处（对齐现有 run_start/新局重置点）清零；验证：新开一局后该值为 0
- [x] 1.2 `scripts/skill_system.gd` 攻击结算收口处（once_total_score 落定点附近）更新 `Current.max_once_score = max(Current.max_once_score, 本次单次得分)`；验证：单次打出高于历史值的得分后 Current.max_once_score 跟随，跨回合不清零

## 2. 遥测：run_end 记录 max_once_score

- [x] 2.1 `scripts/autoload/telemetry.gd` `_on_run_end` payload 增加 `max_once_score: Current.max_once_score`（在清空 run 引用前写入）；验证：跑一局后最新 jsonl 的 run_end 行含有该字段且值正确，整局无得分时为 0

## 3. 结算 UI 场景

- [x] 3.1 新建 `scripts/end_settlement_ui.gd`（CanvasLayer，`%unique_name` 自持引用 + `setup(result, stats)` 接口，模式照抄 clear_stage_ui.gd）；验证：脚本无语法错误，引用字段可达
- [x] 3.2 新建 `scenes/end_settlement_ui.tscn`：全屏黑 0.98 Panel → 纸底图 TextureRect（shelves_announcements region 158,110,71,65）→ 标题条 NinePatchRect（region 154,249,88,22）+ 标题 Label → buff 行 HFlowContainer → 金币/单次最高得分/总得分三行（图标 TextureRect + 数值 Label，pixel_num.tres 风格）→ 确定按钮（4 态 atlas + hover 弹性放大）；验证：场景独立打开可见排版完整、无缺图
- [x] 3.3 label_settings 采用像素字体（fusion-pixel 标题、MinimalPixel 数字 + 黑描边），金币图标用 `res://images/ui_icon/coin.png`；验证：截图比对与 clear_stage_ui 风格一致
- [x] 3.4 在 main.tscn 的 `end_ui` 节点下实例化该场景；验证：编辑器场景树中 end_ui 持有实例，运行时初始不可见

## 4. 显示与收口逻辑

- [x] 4.1 `end_settlement_ui.gd` 订阅 EventBus `run_end`：缓冲数据快照（buff 列表取 Telemetry 快照 getter，其余取 Current），setup + 显示两态（win="通关达成"、fail=失败文案）；打开时确认 `get_tree().paused`；验证：胜/负两种路径均能弹出对应标题
- [x] 4.2 `telemetry.gd` 增加本局 buff 清单只读 getter；验证：结算画面 buff 行含本局全部获得 buff（与 jsonl stage_clear.buffs 对照），图标经 config/buff.json 的 buff_icon 映射，tooltip 正常显示
- [x] 4.3 `scripts/game_manager.gd` 胜利分支（约 1974-1978 行）收口：胜利后不再调用商店/下一关流程；验证：通关第 12 关后 shop_ui 保持 hidden，仅结算画面出现
- [x] 4.4 动效序列：面板 top_to_bottom → 标题/行 typewriter → 数值 label_num_rolling（金币/最高分/总分）→ buff 图标 buff_pop 逐个 → 确定按钮 show，全程 await 串行（TWEEN_PAUSE_PROCESS 下暂停中播放）；验证：暂停状态动效完整播放不卡住
- [x] 4.5 确定按钮点击：关闭面板、解除暂停、胜利态回到游戏初始选人/结束流程的既有收口（与项目现有游戏结束路径一致）；验证：点击后画面关闭、树恢复运行、无残留状态（已被 6.x 双按钮方案取代）

## 6. 收口按钮双态化（again_button / end_button）

场景已改（again_button"再玩一次"、end_button"退出"），以下为脚本跟进项：

- [x] 6.1 `end_settlement_ui.gd` 引用替换：`%end_confirm_button` → `%again_button` + `%end_button` 两个 @onready 字段；验证：场景内 unique 名可达，无运行时报错
- [x] 6.2 `_ready` 信号接线：两条 pressed connect 分别指向两个收口函数；验证：编辑器信号面板可见连接
- [x] 6.3 `_setup_and_show` 末尾：原"确定按钮 disabled/show"段改为两按钮 disabled 后同时 show（动效完成后同时弹出）；验证：动效期间按钮不可点，动效结束两按钮同时出现
- [x] 6.4 删除 `_on_confirm_pressed`，新增两个收口函数：`again_button` → paused=false + `SceneManager.change_scene(&"hero_select")`（两态统一，run_start 重置链由选人画面触发）；`end_button` → paused=false + `SceneManager.change_scene(&"splash")`；验证：胜利/失败两态两按钮均可用，分别落到正确场景
- [x] 6.5 集成验证：失败态验证无"回到战局"通路；新局统计（金币/得分/buff/max_once_score）从零开始；验证：胜/负各跑一局 UI + jsonl 核对

## 5. 集成验证

- [ ] 5.1 胜利路径端到端：调试局通关 → 结算画面四项统计正确（总分/金币与 HUD 一致、最高分与历史最大单次一致、buff 数量正确）→ jsonl run_end 行含 max_once_score；验证：UI 截图 + jsonl 尾行核对
- [ ] 5.2 失败路径端到端：HP 归零 → 失败标题结算画面出现且保持暂停 → jsonl run_end(result="fail") 含 max_once_score；验证：UI 截图 + jsonl 尾行核对
- [ ] 5.3 回归：常规过关（非最终关）的商店/下一关流程不受影响；遥测降级路径（写盘失败）不影响结算画面；验证：跑一局普通过关+手动禁用写盘后的行为检查
