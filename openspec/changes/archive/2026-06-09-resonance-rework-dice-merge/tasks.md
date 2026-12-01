## 1. 清理残留文件和死代码

- [x] 1.1 删除22个 .bak 文件（scripts/buff/ 下17个、config/ 下1个、test/ 下1个、scripts/buff/attack_coin_slime_score_increase_buff.gd.bak.bak）
- [x] 1.2 删除1个 .TMP 文件（scripts/game_manager.gd~RF400a0f93.TMP）
- [x] 1.3 删除 game_manager.gd 中 coin_skill_row_2 变量声明（第221行）

## 2. 删除10个锁定BUFF

- [x] 2.1 删除 scripts/buff/color_lock_buff.gd
- [x] 2.2 删除 scripts/buff/point_lock_buff.gd
- [x] 2.3 从 config/buff.json 中删除10个锁定条目（green_lock, red_lock, blue_lock, yellow_lock, one_lock, two_lock, three_lock, four_lock, five_lock, six_lock）
- [x] 2.4 从 game_manager.gd 中删除 _apply_spawn_lock() 函数及 color_map/point_map 字典
- [x] 2.5 从 game_manager.gd 中删除 _pending_point_locks 变量和 _apply_point_lock() 函数
- [x] 2.6 从 game_manager.gd 中删除 _pre_create_slime() 中 _apply_spawn_lock(_slime_create_array) 调用
- [x] 2.7 从 game_manager.gd 中删除 _create_slime() 中 _apply_point_lock() 调用
- [x] 2.8 从 test/scripts/buff/test_resonance_buffs.gd 中删除 color_lock_buff 和 point_lock_buff 测试

## 3. 新增4个共鸣系BUFF

- [x] 3.1 创建 scripts/buff/color_predictor_buff.gd：pre_enemy_turn_buff，每回合随机祝福1色+20%，图标背景色=预言色（self_modulate）
- [x] 3.2 创建 scripts/buff/chromatic_sacrifice_buff.gd：pre_enemy_turn_buff，购买时随机选献祭色+40%/该色0基础分，图标背景色=献祭色
- [x] 3.3 创建 scripts/buff/resonance_echo_buff.gd：pre_enemy_turn_buff，≥3色+3币/≤1色-2币（金币下限0）
- [x] 3.4 创建 scripts/buff/chromatic_frenzy_buff.gd：pre_enemy_turn_buff，≥3色+15%攻击，每回合随机1个史莱姆变色
- [x] 3.5 在 config/buff.json 中添加4个新BUFF条目（family: resonance, 正确的tags和时序）
- [x] 3.6 在 test/scripts/buff/test_resonance_buffs.gd 中添加4个新BUFF测试

## 4. 合并 dice_add_1 + dice_sub_1 → dice_adjust

- [x] 4.1 修改 config/coin_skill.json：删除 dice_add_1 和 dice_sub_1 条目，新增 dice_adjust 条目（价格2，商店价格4）
- [x] 4.2 修改 scripts/coin_skill_system.gd：删除 dice_add_1/dice_sub_1 相关事件订阅和函数，新增 dice_adjust/dice_adjust_clicked 函数
- [x] 4.3 修改 scripts/autoload/cursor_manager.gd：合并 dice_add_1/dice_sub_1 光标条目为 dice_adjust
- [x] 4.4 修改 scripts/grid.gd：合并 dice_add_1/dice_sub_1 的 match case 为 dice_adjust
- [x] 4.5 在 scenes/main.tscn 中新增 dice_adjust_ui CanvasLayer（▲+1 和 ▼-1 按钮）
- [x] 4.6 在 game_manager.gd 中添加 dice_adjust_ui 节点引用和按钮回调函数
- [x] 4.7 实现弹出▲/▼交互逻辑：选择骰子→弹出面板→点击方向→调整点数→技能消耗

## 5. 文档更新

- [x] 5.1 更新 all_buffs_doc.md：删除锁定系文档，新增4个共鸣BUFF文档
- [x] 5.2 删除不再使用的骰子技能图标文件（dice+1.png, dice-1.png），新增 dice_adjust.png
