## 1. 配置数据

- [x] 1.1 在 `config/buff.json` 末尾添加破釜沉舟配置条目：buff_id="scorched_earth"，buff_name="破釜沉舟"，buff_icon="res://icon.svg"，buff_tooltip="回合开始时，若HP>2则HP-1，本回合攻击得分+35%；否则不扣血无增益"，buff_res="res://scripts/buff/scorched_earth_buff.gd"，buff_type="pre_hero_turn_buff"，buff_price=7，family="desperation"，tags=["on_spawn","hp","ramping","aggression","rare"]
- [x] 1.2 在 `config/buff.json` 末尾添加背水一战配置条目：buff_id="last_stand"，buff_name="背水一战"，buff_icon="res://icon.svg"，buff_tooltip="当前分数低于目标分数50%时，攻击得分+40%；若攻击未得分则HP-1"，buff_res="res://scripts/buff/last_stand_buff.gd"，buff_type="post_attack_buff"，buff_price=9，family="desperation"，tags=["on_attack","hp","threshold","aggression","epic"]

## 2. 破釜沉舟脚本实现

- [x] 2.1 创建 `scripts/buff/scorched_earth_buff.gd`，extends Buff
- [x] 2.2 实现 `set_buff()`：加载buff_icon、创建buff_texture、添加到buff_container、设置tooltip
- [x] 2.3 实现 `process_buff()`：若Current.player_hp > 2则Current.player_hp -= 1并设置本回合+35%增幅标记（通过Current.scorched_earth_bonus=0.35设置，在skill_system.gd得分计算中应用once_total_score * 0.35加成）；若HP≤2则跳过
- [x] 2.4 实现 `clear_buff()`：清理（回退scorched_earth_bonus标记）

## 3. 背水一战脚本实现

- [x] 3.1 创建 `scripts/buff/last_stand_buff.gd`，extends Buff
- [x] 3.2 实现 `set_buff()`：加载buff_icon、创建buff_texture、添加到buff_container、设置tooltip
- [x] 3.3 实现 `process_buff()`：检测Current.total_score < Current.target_score * 0.5时，本次得分+40%（once_total_score * 0.40加成）；检测本次攻击得分为0时Current.player_hp -= 1
- [x] 3.4 实现 `clear_buff()`：清理

## 4. 验证

- [x] 4.1 验证破釜沉舟：HP>2时扣血+35%增幅生效，HP≤2时无效果
- [x] 4.2 验证背水一战：落后50%时+40%增幅，空攻扣血，不落后时无效果
- [x] 4.3 验证两个buff均计入desperation族系计数，购买4个以上绝境系buff时霸主激活
- [x] 4.4 验证过关清理：clear_stage_buff时两个buff正常移除
