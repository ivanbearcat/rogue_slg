## 1. 核心属性与公式

- [x] 1.1 在 `scripts/autoload/current.gd` 中新增 `var player_defense: int = 2`
- [x] 1.2 修改 `scripts/game_manager.gd` 的 `_apply_hp_damage()` 函数：删除硬编码阶梯逻辑，改为 `var effective = slime_count - Current.player_defense; var damage = ceili(effective / 3.0) if effective > 0 else 0`

## 2. 防御Buff实现

- [x] 2.1 创建 `scripts/buff/iron_wall_buff.gd`：extends Buff，set_buff()中 `Current.player_defense += 1`，process_buff()/clear_buff()为空
- [x] 2.2 创建 `scripts/buff/thorn_armor_buff.gd`：extends Buff，set_buff()中 `Current.player_defense += 1` 和 `Current.slime_create_num += 1`，process_buff()/clear_buff()为空
- [x] 2.3 创建 `scripts/buff/life_barrier_buff.gd`：extends Buff，set_buff()中创建buff_texture，process_buff()中判断 `Current.player_hp <= 3` 时 `Current.player_defense += 2`（记录已加成状态避免重复），回合前回退临时加成

## 3. 破防Debuff实现

- [x] 3.1 创建 `scripts/buff/armor_break_buff.gd`：extends Buff，set_buff()中 `Current.player_defense = max(0, Current.player_defense - 2)` 并记录减少量，clear_buff()中恢复减少量
- [x] 3.2 创建 `scripts/buff/fragile_buff.gd`：extends Buff，set_buff()中记录初始防御值，process_buff()中每回合 `Current.player_defense = max(0, Current.player_defense - 1)`，clear_buff()中恢复初始防御值

## 4. 修改现有Buff

- [x] 4.1 修改 `scripts/buff/slime_plus_one_buff.gd`：在set_buff()中增加 `Current.max_hp += 1` 和 `Current.player_hp += 1`

## 5. 配置文件更新

- [x] 5.1 在 `config/buff.json` 中追加3个条目：iron_wall（价格7, pre_hero_turn_buff）、thorn_armor（价格5, pre_hero_turn_buff）、life_barrier（价格5, pre_hero_turn_buff）
- [x] 5.2 在 `config/debuff.json` 中追加1个条目：armor_break（pre_enemy_turn_buff）
- [x] 5.3 在 `config/boss_debuff.json` 中追加1个条目：fragile（pre_enemy_turn_buff）

## 6. 验证

- [x] 6.1 运行游戏验证：初始防御=2时，2个史莱姆不掉血，3个掉1血
- [x] 6.2 验证铁壁buff购买后防御+1
- [x] 6.3 验证荆棘护甲防御+1且多生成1史莱姆
- [x] 6.4 验证生命壁垒在HP≤3时防御+2
- [x] 6.5 验证破甲debuff防御-2
- [x] 6.6 验证脆弱debuff每回合防御-1
- [x] 6.7 验证slime_plus_one增加max_hp+1
