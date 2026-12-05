# Tasks: reset-turn-restore

## 1. 快照时点调整（b1，先行落地）

- [x] 1.1 将 `game_manager.gd` 全部回合边界 capture 调用点（首进战局 `_ready`、攻击结算路径、跳过回合路径及各自过关分支、读档路径）成对调整为：`emit do_pre_hero_turn_buff` → `await wait_for_buff_finish()` → `_capture_turn_boundary()` → 启用回合按钮；核对无遗漏调用点。验证：headless 运行存档流程测试无时序死锁
- [x] 1.2 更新 `test/scripts/save` 中快照时点断言，并新增用例"回合前 buff 改变本回合起始状态（如移动力加成）后，快照包含该效果"。验证：测试通过

## 2. 重置回合恢复入口与门控

- [x] 2.1 新增重置回合 handler：门控为玩家回合 && 未攻击 && `action_lock == false && public_lock_array 为空`，锁内按下无状态变化；满足时取 `SaveManager.get_last_snapshot()` 走现成读档恢复路径完成棋盘实体、run 状态、buff 管线、商店重建与 `refresh_all_ui`（不落盘、不读文件）。验证：headless 场景——移动+能量嘲讽后重置，能量值与赋能态恢复、史莱姆位置恢复、停在我方回合可操作
- [x] 2.2 重写按钮状态函数（原 `_update_undo_move_button_state`）为重置回合门控：`is_moved` 不再参与，敌人回合/已攻击禁用，状态随标记自动刷新。验证：场景测试断言"未移动未攻击可用 / 已攻击禁用 / 敌人回合禁用"三分支
- [x] 2.3 玩家回合开始的战场重置项中移除"禁用撤回按钮并清空撤回快照"（重置按钮按新门控在回合开始即可用）。验证：代码 grep 无撤回禁用残留调用 + 回归通过

## 3. 旧撤回机制退役

- [x] 3.1 删除移动时快照与旧执行逻辑：`hero_move` 中 `pre_move_*` 赋值与 `undo_snapshot` 构造、`_on_undo_move_button_pressed` 回滚体、按钮 down/up 位移动画 handler 及节点引用清理。验证：全局 grep 无 `undo_snapshot`/`pre_move_` 残留引用，运行无报错
- [x] 3.2 `pre_move_position`/`pre_move_grid_index`/`pre_move_total_score`/`pre_move_score_earned` 四字段按成对修改纪律从 `reset_run_state()`/`export_run_state()`/`apply_run_state()` 三处同步退役并更新互引注释。验证：三处 grep 无残留；旧档（含该字段的存档）读入后多键被忽略、缺键兜底，存档测试通过

## 4. 文案与翻译

- [x] 4.1 战局场景按钮 label 改为"重置回合"；`help_ui.gd` 帮助项 key `reset_move` → `reset_turn`，文案改写为全量恢复语义（恢复范围含位置、能量、赋能、金币、金币技能、血瓶、血量、骰面等；"只有尚未攻击时才能重置"；快捷键 R）。验证：游戏内悬停帮助项与 tooltip_formatter 相关提示显示新文案且与行为一致
- [x] 4.2 `locale/translations.csv` 与 `locale/mt/*.json`（10 语言）同步新增/改名 KEY 并补齐翻译，主界面按键图例"R 重置移动"→"R 重置回合"。验证：切换语言后按钮标签、帮助项、按键图例三处一致跟随

## 5. 回归验证

- [x] 5.1 新增重置回合场景回归：能量与赋能恢复、金币与金币技能使用标记与骰面/颜色恢复、血瓶与血量恢复、总分与毛收入累计器及血瓶进度回滚、位移技能后重置不重叠、无变化无操作、恢复后停在我方回合可操作（热键/技能图标立即可用）、灌入无演出副作用（无掉血/获得血瓶音效、无窗口抖动）。验证：headless 测试全绿
- [x] 5.2 运行既有全量回归（存档流、赋能/技能 UI、场景脚本测试）确认无回归。验证：`test/` 目录既有测试全部通过
