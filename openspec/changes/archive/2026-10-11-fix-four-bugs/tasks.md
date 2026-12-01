## 1. 封印失效（BUG2：debuff_texture 场景断链）

- [x] 1.1 `scenes/debuff_texture.tscn:3` 的 ext_resource 由不存在的 `res://images/enemy_icon/current_score_down.png` 改为存在的贴图资源（如 `res://images/debuff_icon/point_seal.png`），TextureRect 引用同步
- [x] 1.2 `scripts/debuff/point_seal_buff.gd`：`set_buff()` 保持一次性记账原值；`process_buff()` 改为仅幂等清0（移除 `data[key] += Current.get(key)` 累积）；`clear_buff()` 按账本恢复一次
- [x] 1.3 验证：跑游戏 → 注入 `point_seal_2`（经 BuffSystem ELITE 路径与调试面板路径各一次）→ 确认 DEBUFF 图标出现、`Current.two_score == 0`、`get_buff_instance("point_seal_2") != null`、攻击含2点组合得分为0

## 2. 商店刷新按钮样式（BUG1）

- [x] 2.1 `scripts/game_manager.gd` `buff_refresh_cost` setter：label 文本改为 `"[img=24]res://images/ui_icon/refresh.png[/img]   [img=16]res://images/ui_icon/coin.png[/img] %d" % N`（免刷分支显示0，付费分支显示 buff_refresh_cost），移除 tr() 调用
- [x] 2.2 验证：逐关进入商店（第1关重置入、第2关 `_set_shop_buff` 重置 cost=1、免费刷新激活、付费刷新抬升）后读取 `buff_refresh_rlabel.text` 均为图片样式且费用数字正确

## 3. 0金币免刷可用（BUG3）

- [x] 3.1 `scripts/autoload/current.gd` `total_coins` setter 刷新按钮判断改为 `if Current.zero_coin_refresh_times <= 0 and v < game_manager.buff_refresh_cost:` 禁用，否则启用
- [x] 3.2 验证 A：`total_coins=0, zero_coin_refresh_times=1` → 按钮 enabled；验证 B：`total_coins=0, zero_coin_refresh_times=0` → disabled；验证 C：金币0点刷新 → 消耗1次免刷、不扣钱、费用不抬升、商品更换

## 4. 撤回移动全量快照（BUG4）

- [x] 4.1 `scripts/autoload/current.gd`：新增 `undo_snapshot: Array`（元素 `{node, position, grid_index}`）；`reset_run_state()` 中清空 `pre_move_*` 处同步清空快照
- [x] 4.2 `scripts/game_manager.gd` `hero_move()`：现有英雄快照处同时写入全量快照（英雄 + `Current.all_enemy_array` 有效实例的 position/grid_index）
- [x] 4.3 `scripts/game_manager.gd` `_on_undo_move_button_pressed()`：改为遍历快照全量恢复英雄与史莱姆 position/grid_index → `total_score` 回滚沿用 `pre_move_total_score` → `id_path` 清空 → 状态机 idle → `is_moved=false` → `grids_moved_this_turn=0` → `reset_astar_solid()` → 清空快照
- [x] 4.4 `_pre_hero_turn_begin()` 撤回按钮重置处同步清空快照（防跨回合 stale）
- [x] 4.5 验证：复现路径——英雄移动后使用移动史莱姆技能把史莱姆移入英雄原位 → 点撤回 → 英雄与全部史莱姆回到记录位、无重叠、A* 可用；对照路径——普通移动→撤回仍正常

## 5. 收尾

- [x] 5.1 `openspec validate fix-four-bugs` 通过
- [x] 5.2 清理运行时诊断产生的游戏实例（停止 run），确认无临时插桩残留（诊断均通过 game_eval 动态执行，无文件改动，确认 `git status` 干净度）
