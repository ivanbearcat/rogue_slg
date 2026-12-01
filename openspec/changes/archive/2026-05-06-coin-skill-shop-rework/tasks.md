## 1. 配置文件修改

- [x] 1.1 在 `coin_skill.json` 中为每个技能新增 `coin_skill_shop_cost` 字段，值为原 `coin_skill_cost` 的2倍（重掷所有6、重掷骰子4、重掷颜色4、能量+1为2、吹风6、骰子点数+1为4、骰子点数-1为4、得分翻倍10、移动2）

## 2. 删除旧获取逻辑

- [x] 2.1 在 `game_manager.gd` 中删除 `_on_stage_clear_button_pressed()` 里 `if Current.count_stage in [4, 7, 10]: _get_coin_skill()` 的条件判断和调用
- [x] 2.2 在 `game_manager.gd` 中删除 `_get_coin_skill()` 函数及其内部逻辑
- [x] 2.3 在 `game_manager.gd` 中删除 `_on_get_coin_skill_1_button_pressed()` 和 `_on_get_coin_skill_2_button_pressed()` 函数
- [x] 2.4 在 `game_manager.gd` 中删除 `_on_hide_get_coin_skill_ui_button_pressed()` 函数
- [x] 2.5 在 `game_manager.gd` 中删除 `coin_skill_row_1` 和 `coin_skill_row_2` 变量声明
- [x] 2.6 在 `game_manager.gd` 中删除 `get_coin_skill_ui`、`get_coin_skill_1`、`get_coin_skill_2`、`get_coin_skill_tooltip_1`、`get_coin_skill_tooltip_2`、`hide_get_coin_skill_ui_button` 的 @onready 声明

## 3. 技能使用免费化

- [x] 3.1 在 `coin_skill_system.gd` 的 `_clicked_public_action()` 中删除 `Current.total_coins -= row["coin_skill_cost"]` 扣金币逻辑，保留其他UI重置逻辑
- [x] 3.2 在 `coin_skill_system.gd` 的 `reroll_clicked()` 中删除 `Current.total_coins -= 1` 扣金币逻辑
- [x] 3.3 在 `coin_skill_move.gd` 中删除 `Current.total_coins -= row["coin_skill_cost"]` 扣金币逻辑
- [x] 3.4 在 `game_manager.gd` 的 `_set_coin_skill()` 中修改技能栏label显示，不再显示金币消耗（如改为显示技能名称或"免费"）

## 4. 技能每关使用1次

- [x] 4.1 在 `current.gd` 中新增 `coin_skill_used: Array` 变量（bool数组，索引对应 `coin_skill_array_dict`），用于跟踪每个技能本关是否已使用
- [x] 4.2 在 `current.gd` 的 `total_coins` setter 中修改技能按钮启用逻辑：从"金币>=cost时启用"改为"技能未使用时启用"（不再依赖金币数量判断）
- [x] 4.3 在 `game_manager.gd` 的 `_turn_clean()` 中新增重置 `Current.coin_skill_used` 数组为全false的逻辑
- [x] 4.4 在 `coin_skill_system.gd` 的 `_clicked_public_action()` 中新增使用后标记逻辑：将对应索引的 `coin_skill_used` 设为true，并禁用该技能按钮
- [x] 4.5 在 `coin_skill_move.gd` 中移动技能使用后也标记 `coin_skill_used` 并禁用按钮

## 5. 商店技能栏

- [x] 5.1 在 `game_manager.gd` 中新增商店技能栏相关 @onready 变量：`shop_coin_skill_icon`、`shop_coin_skill_rlabel`、`shop_coin_skill_button`、`shop_coin_skill_row`（存储当前商店技能数据）
- [x] 5.2 在 `game_manager.gd` 中新增 `_set_shop_coin_skill()` 函数：从 `coin_skill_json_data` 随机抽取1个技能，设置图标、tooltip、价格到商店技能栏UI
- [x] 5.3 在 `game_manager.gd` 的 `_set_shop_buff()` 调用后新增调用 `_set_shop_coin_skill()`
- [x] 5.4 在 `game_manager.gd` 中新增 `_on_shop_coin_skill_button_pressed()` 函数：判断金币是否足够，足够则扣费并调用技能添加/替换逻辑
- [x] 5.5 在 `game_manager.gd` 中修改 `_set_coin_skill()` 函数：当技能栏已满3个时，弹出替换选择UI而非直接添加

## 6. 技能替换机制

- [x] 6.1 在 `game_manager.gd` 中新增替换选择UI相关 @onready 变量：`replace_skill_ui`、`replace_skill_1`、`replace_skill_2`、`replace_skill_3`、`cancel_replace_button`
- [x] 6.2 在 `game_manager.gd` 中新增 `_show_replace_skill_ui()` 函数：显示3个已有技能的图标和名称，以及取消按钮
- [x] 6.3 在 `game_manager.gd` 中新增 `_on_replace_skill_1_pressed()` / `_on_replace_skill_2_pressed()` / `_on_replace_skill_3_pressed()` 函数：替换对应槽位技能，更新UI，关闭替换UI
- [x] 6.4 在 `game_manager.gd` 中新增 `_on_cancel_replace_button_pressed()` 函数：关闭替换UI，不扣费，不替换

## 7. UI场景修改

- [x] 7.1 在 `main.tscn` 商店UI中新增技能栏节点：1个技能图标、1个价格标签、1个购买按钮
- [x] 7.2 在 `main.tscn` 商店UI中新增替换选择UI节点：3个已有技能展示区、1个取消按钮
- [x] 7.3 在 `main.tscn` 中删除 `get_coin_skill_ui` 相关节点（如确认不再需要）

## 8. 验证

- [x] 8.1 运行游戏确认商店中显示1个随机技能，购买后技能加入技能栏
- [x] 8.2 确认使用技能不扣金币，使用后技能按钮禁用
- [x] 8.3 确认技能栏已满3个时购买新技能弹出替换选择UI
- [x] 8.4 确认下一关开始时所有技能重新可用
- [x] 8.5 确认4/7/10关不再自动弹出技能选择UI