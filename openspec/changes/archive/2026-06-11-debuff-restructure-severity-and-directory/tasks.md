## 1. Severity分类重构

- [x] 1.1 修改 `config/debuff.json`：将 attack_score_down 的 severity 从 "curse" 改为 "normal"
- [x] 1.2 修改 `config/debuff.json`：将 current_score_down(curse版, debuff_id="current_score_down", 第二条出现) 的 severity 从 "curse" 改为 "boss"
- [x] 1.3 修改 `config/debuff.json`：将 dice_decay_curse 的 severity 从 "curse" 改为 "boss"
- [x] 1.4 修改 `config/debuff.json`：将 fragile 的 severity 从 "curse" 改为 "boss"
- [x] 1.5 修改 `scripts/game_manager.gd`：将 `_spawn_elite_slime` 中 `severity == "curse"` 改为 `severity == "boss"`
- [x] 1.6 修改 `scripts/game_manager.gd`：将 `_spawn_boss_slime` 中两处 `severity == "curse"` 改为 `severity == "boss"`
- [x] 1.7 修改 `scripts/game_manager.gd`：将 `_set_stage_debuff` 中 `severity == "curse"` 改为 `severity == "boss"`
- [x] 1.8 修改 `scripts/game_manager.gd`：将 `_set_stage_debuff` 中文本 "获得诅咒" 改为适当的中文描述（如"获得BOSS效果"）

## 2. Debuff脚本目录迁移

- [x] 2.1 创建 `scripts/debuff/` 目录
- [x] 2.2 移动 attack_score_down_buff.gd 从 scripts/buff/ 到 scripts/debuff/
- [x] 2.3 移动 armor_break_buff.gd 从 scripts/buff/ 到 scripts/debuff/
- [x] 2.4 移动 color_chaos_buff.gd 从 scripts/buff/ 到 scripts/debuff/
- [x] 2.5 移动 current_score_down_buff.gd 从 scripts/buff/ 到 scripts/debuff/
- [x] 2.6 移动 dice_decay_buff.gd 从 scripts/buff/ 到 scripts/debuff/
- [x] 2.7 移动 disable_dice_type_buff.gd 从 scripts/buff/ 到 scripts/debuff/
- [x] 2.8 移动 disable_points_buff.gd 从 scripts/buff/ 到 scripts/debuff/
- [x] 2.9 移动 drop_penalty_buff.gd 从 scripts/buff/ 到 scripts/debuff/
- [x] 2.10 移动 fragile_buff.gd 从 scripts/buff/ 到 scripts/debuff/
- [x] 2.11 移动 move_down_buff.gd 从 scripts/buff/ 到 scripts/debuff/
- [x] 2.12 移动 no_drop_slot_buff.gd 从 scripts/buff/ 到 scripts/debuff/
- [x] 2.13 移动 no_power_slime_buff.gd 从 scripts/buff/ 到 scripts/debuff/
- [x] 2.14 移动 power_current_score_down_buff.gd 从 scripts/buff/ 到 scripts/debuff/
- [x] 2.15 移动 reroll_slime_buff.gd 从 scripts/buff/ 到 scripts/debuff/
- [x] 2.16 移动 score_cap_buff.gd 从 scripts/buff/ 到 scripts/debuff/
- [x] 2.17 移动 slime_current_score_down_buff.gd 从 scripts/buff/ 到 scripts/debuff/
- [x] 2.18 移动 slime_move_buff.gd 从 scripts/buff/ 到 scripts/debuff/
- [x] 2.19 移动 target_score_up_buff.gd 从 scripts/buff/ 到 scripts/debuff/

## 3. Debuff脚本路径引用更新

- [x] 3.1 修改 `config/debuff.json`：将所有 debuff_res 路径从 `res://scripts/buff/xxx_buff.gd` 改为 `res://scripts/debuff/xxx_buff.gd`（共19条）
- [x] 3.2 修改 `test/scripts/buff/test_debuffs.gd`：更新 debuff 脚本路径引用（fragile_buff.gd, attack_score_down_buff.gd, disable_points_buff.gd, disable_dice_type_buff.gd）

## 4. Debuff图标目录迁移

- [x] 4.1 创建 `images/debuff_icon/` 目录
- [x] 4.2 移动 attack_score_down.png（含.import）从 images/enemy_icon/ 到 images/debuff_icon/
- [x] 4.3 移动 current_score_down.png（含.import）从 images/enemy_icon/ 到 images/debuff_icon/
- [x] 4.4 移动 move_down.png（含.import）从 images/enemy_icon/ 到 images/debuff_icon/
- [x] 4.5 移动 no_power_slime.png（含.import）从 images/enemy_icon/ 到 images/debuff_icon/
- [x] 4.6 移动 power_current_score_down.png（含.import）从 images/enemy_icon/ 到 images/debuff_icon/
- [x] 4.7 移动 reroll_slime.png（含.import）从 images/enemy_icon/ 到 images/debuff_icon/
- [x] 4.8 移动 slime_current_score_down.png（含.import）从 images/enemy_icon/ 到 images/debuff_icon/
- [x] 4.9 移动 slime_move.png（含.import）从 images/enemy_icon/ 到 images/debuff_icon/
- [x] 4.10 移动 target_score_up.png（含.import）从 images/enemy_icon/ 到 images/debuff_icon/
- [x] 4.11 移动 disable_points.png（含.import）从 images/enemy_icon/ 到 images/debuff_icon/
- [x] 4.12 移动 disable_dice_type.png（含.import）从 images/enemy_icon/ 到 images/debuff_icon/
- [x] 4.13 移动 disable_one.png ~ disable_six.png（含.import，6个文件）从 images/enemy_icon/ 到 images/debuff_icon/
- [x] 4.14 移动 disable_duizi.png, disable_shunzi.png, disable_tongse.png, disable_tongdui.png, disable_tongshun.png（含.import，5个文件）从 images/enemy_icon/ 到 images/debuff_icon/

## 5. Debuff图标路径引用更新

- [x] 5.1 修改 `config/debuff.json`：将所有 debuff_icon 路径从 `res://images/enemy_icon/xxx.png` 改为 `res://images/debuff_icon/xxx.png`（共10条有enemy_icon路径的）
- [x] 5.2 修改 `scripts/debuff/disable_points_buff.gd`：将 POINT_ICON_MAP 中6个路径从 `res://images/enemy_icon/` 改为 `res://images/debuff_icon/`
- [x] 5.3 修改 `scripts/debuff/disable_dice_type_buff.gd`：将 TYPE_ICON_MAP 中5个路径从 `res://images/enemy_icon/` 改为 `res://images/debuff_icon/`

## 6. 验证

- [x] 6.1 全局搜索确认无残留的 `severity == "curse"` 引用
- [x] 6.2 全局搜索确认无残留的 `res://scripts/buff/` + debuff脚本名引用
- [x] 6.3 全局搜索确认无残留的 `res://images/enemy_icon/` + debuff图标名引用（排除敌人类型图标）
- [x] 6.4 确认 stage_info.json 中 stage_type_icon 路径未被修改
- [x] 6.5 确认 game_manager.gd 中 difficulty_icon 路径未被修改
