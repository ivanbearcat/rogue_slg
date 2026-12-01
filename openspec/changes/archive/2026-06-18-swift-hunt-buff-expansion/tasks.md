## 1. 基础设施 — Current 变量新增

- [x] 1.1 在 current.gd 中新增 `grids_moved_this_turn: int` 变量（初始值 0）
- [x] 1.2 在 game_manager.hero_move() 中，计算 id_path 后赋值 `Current.grids_moved_this_turn = Current.id_path.size() - 1`
- [x] 1.3 在 game_manager._turn_process() 回合重置逻辑中添加 `Current.grids_moved_this_turn = 0`
- [x] 1.4 在 game_manager._on_undo_move_button_pressed() 撤回逻辑中添加 `Current.grids_moved_this_turn = 0`

## 2. 猎杀系新 Buff — hunt_pursuit

- [x] 2.1 创建 res://scripts/buff/hunt_pursuit_buff.gd，继承 Buff，实现 set_buff/process_buff/clear_buff
- [x] 2.2 在 process_buff 中：if Current.slime_die_sum >= 3 则计算 int(once_total_score * 0.25) 加分
- [x] 2.3 在 config/buff.json 中新增 hunt_pursuit 条目

## 3. 疾风系新 Buff — 条件移动力（4个）

- [x] 3.1 创建 res://scripts/buff/swift_streak_buff.gd：pre_hero_turn 检查 consecutive_score_turns >= 2，动态增减 hero_movement
- [x] 3.2 创建 res://scripts/buff/phantom_dash_buff.gd：pre_hero_turn 检查 all_enemy_array.size() >= 5，动态增减 hero_movement
- [x] 3.3 创建 res://scripts/buff/vigor_sprint_buff.gd：pre_hero_turn 检查 player_hp / max_hp >= 0.8，动态增减 hero_movement
- [x] 3.4 创建 res://scripts/buff/hero_rush_buff.gd：pre_hero_turn 检查 elite/boss_slime_array 非空，动态增减 hero_movement
- [x] 3.5 在 config/buff.json 中新增 swift_streak、phantom_dash、vigor_sprint、hero_rush 四个条目

## 4. 重命名 — move_attack_score_increase → swift_amplify

- [x] 4.1 将 res://scripts/buff/move_attack_score_increase_buff.gd 重命名为 swift_amplify_buff.gd
- [x] 4.2 在 config/buff.json 中将 buff_id 改为 "swift_amplify"，buff_name 改为 "疾风增幅"
- [x] 4.3 更新 swift_amplify_buff.gd 中的 public_lock_array 引用名
- [x] 4.4 搜索并更新所有代码中对 move_attack_score_increase 的引用（测试文件等）

## 5. 修改 — swift_overlord 效果变更

- [x] 5.1 修改 swift_overlord_buff.gd 的 process_buff：移除"疾风系得分+5%"逻辑，改为 `var moved = Current.grids_moved_this_turn; bonus = int(once_total_score * moved * 0.05)`
- [x] 5.2 在 config/buff.json 中更新 swift_overlord 的 buff_tooltip 为新效果描述

## 6. 验证

- [x] 6.1 运行游戏验证 hunt_pursuit 击杀≥3只时+25%分数
- [x] 6.2 运行游戏验证 swift_streak 连击≥2回合时移动力+1
- [x] 6.3 运行游戏验证 phantom_dash 史莱姆≥5时移动力+1
- [x] 6.4 运行游戏验证 vigor_sprint HP≥80%时移动力+1
- [x] 6.5 运行游戏验证 hero_rush 精英/BOSS在场时移动力+1
- [x] 6.6 运行游戏验证 swift_amplify 效果不变（每移动力+5%）
- [x] 6.7 运行游戏验证 swift_overlord 新效果（每移动1格+5%得分）
- [x] 6.8 验证 grids_moved_this_turn 在移动/回合结束/撤回时正确更新
