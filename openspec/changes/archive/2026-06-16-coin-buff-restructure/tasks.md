## 1. 族系归属变更

- [x] 1.1 在config/buff.json中，将free_refresh_one_times的family字段从"coin"改为""
- [x] 1.2 在config/buff.json中，将tax_collector的family字段从"coin"改为""

## 2. 重命名 turn_coin_increase → triple_round_toll

- [x] 2.1 在config/buff.json中，将turn_coin_increase条目的buff_id改为"triple_round_toll"，buff_name改为"三合税"，buff_res改为"res://scripts/buff/triple_round_toll_buff.gd"
- [x] 2.2 将res://scripts/buff/turn_coin_increase_buff.gd重命名为triple_round_toll_buff.gd
- [x] 2.3 更新test/scripts/buff/test_coin_buffs.gd中所有turn_coin_increase的引用（buff_id、测试函数名、注释）

## 3. 重命名 coin_attack_score_increase → coin_mirror_score

- [x] 3.1 在config/buff.json中，将coin_attack_score_increase条目的buff_id改为"coin_mirror_score"，buff_name改为"金币镜像"，buff_res改为"res://scripts/buff/coin_mirror_score_buff.gd"
- [x] 3.2 将res://scripts/buff/coin_attack_score_increase_buff.gd重命名为coin_mirror_score_buff.gd
- [x] 3.3 更新test/scripts/buff/test_coin_buffs.gd中所有coin_attack_score_increase的引用（buff_id、测试函数名、注释）

## 4. 新增 stand_guard buff

- [x] 4.1 在config/buff.json中新增stand_guard条目：buff_id="stand_guard"，buff_name="站岗赏金"，buff_type="pre_enemy_turn_buff"，buff_price=5，family="coin"，tags=["on_turn_end","movement","threshold","economy","common"]，buff_icon="res://icon.svg"，buff_tooltip="如果本回合没有移动过则金币+2"
- [x] 4.2 创建res://scripts/buff/stand_guard_buff.gd脚本，extends Buff，实现set_buff/process_buff/clear_buff，process_buff中检测Current.is_moved为false时Current.total_coins+=2并播放buff_pop_effect

## 5. 验证

- [x] 5.1 搜索项目中所有旧buff_id引用（turn_coin_increase、coin_attack_score_increase），确认无遗漏
- [x] 5.2 确认金币系buff数量≥4（triple_round_toll、coin_mirror_score、mint_press、golden_touch、coin_storm、stand_guard），金元帝国霸主激活条件不受影响
