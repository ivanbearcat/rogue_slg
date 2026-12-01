## 1. Buff JSON配置更新

- [x] 1.1 更新 `config/buff.json` 中6个buff的`buff_id`、`buff_name`、`buff_res`字段（full_range_slime_double_score→full_range_assault, attack_power_slime_score_increase→power_slime_bounty, power_attack_score_increase→power_surge, power_slime_plus_one→extra_power_slime, max_power_puls_one→power_cap_up, free_refresh_one_times→free_refresh）
- [x] 1.2 更新 `config/buff.json` 中有自定义图标的buff的`buff_icon`路径（full_range_slime_double_score.png→full_range_assault.png, attack_power_slime_score_increase.png→power_slime_bounty.png, power_attack_score_increase.png→power_surge.png, power_slime_plus_one.png→extra_power_slime.png, max_power_puls_one.png→power_cap_up.png, free_refresh_one_times.png→free_refresh.png）

## 2. Debuff JSON配置更新

- [x] 2.1 更新 `config/debuff.json` 中13个debuff的`debuff_id`、`debuff_name`、`debuff_res`字段
- [x] 2.2 更新 `config/debuff.json` 中有自定义图标的debuff的`debuff_icon`路径（disable_points.png→point_seal.png, disable_dice_type.png→type_seal.png, target_score_up.png→score_pressure.png, current_score_down.png→score_drain.png, move_down.png→leg_shackles.png, no_power_slime.png→power_slime_blind.png, power_current_score_down.png→power_backlash.png, reroll_slime.png→slime_chaos.png, slime_current_score_down.png→swarm_drain.png, slime_move.png→slime_migration.png, attack_score_down.png→attack_weaken.png）

## 3. Buff脚本文件重命名

- [x] 3.1 重命名6个buff脚本文件：full_range_slime_double_score_buff.gd→full_range_assault_buff.gd, attack_power_slime_score_increase_buff.gd→power_slime_bounty_buff.gd, power_attack_score_increase_buff.gd→power_surge_buff.gd, power_slime_plus_one_buff.gd→extra_power_slime_buff.gd, max_power_puls_one_buff.gd→power_cap_up_buff.gd, free_refresh_one_times_buff.gd→free_refresh_buff.gd
- [x] 3.2 删除对应的旧.uid文件并重新生成

## 4. Debuff脚本文件重命名

- [x] 4.1 重命名13个debuff脚本文件：disable_points_buff.gd→point_seal_buff.gd, disable_dice_type_buff.gd→type_seal_buff.gd, target_score_up_buff.gd→score_pressure_buff.gd, current_score_down_buff.gd→score_drain_buff.gd, move_down_buff.gd→leg_shackles_buff.gd, no_power_slime_buff.gd→power_slime_blind_buff.gd, power_current_score_down_buff.gd→power_backlash_buff.gd, reroll_slime_buff.gd→slime_chaos_buff.gd, slime_current_score_down_buff.gd→swarm_drain_buff.gd, slime_move_buff.gd→slime_migration_buff.gd, no_drop_slot_buff.gd→drop_ban_buff.gd, score_cap_buff.gd→score_ceiling_buff.gd, attack_score_down_buff.gd→attack_weaken_buff.gd
- [x] 4.2 删除对应的旧.uid文件并重新生成

## 5. 图标文件重命名

- [x] 5.1 重命名 `images/buff_icon/` 下6个有自定义图标的buff图标PNG文件以匹配新ID
- [x] 5.2 重命名 `images/debuff_icon/` 下有自定义图标的debuff图标PNG文件以匹配新ID

## 6. 全局引用更新

- [x] 6.1 全项目grep搜索旧buff ID字符串（full_range_slime_double_score等6个），更新所有代码引用（game_manager.gd、buff_system.gd等）
- [x] 6.2 全项目grep搜索旧debuff ID字符串（disable_points等13个），更新所有代码引用
- [x] 6.3 更新测试文件中所有旧ID和旧脚本路径引用

## 7. 验证

- [x] 7.1 运行游戏确认无报错，buff/debuff正常加载和执行
- [x] 7.2 确认buff商店中6个重命名buff可正常购买和生效
- [x] 7.3 确认debuff在关卡开始时正常施加和执行
