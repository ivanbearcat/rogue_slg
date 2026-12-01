## 1. 删除金币史莱姆状态变量（current.gd）

- [x] 1.1 在 `scripts/autoload/current.gd` 中删除 `coin_slime_array` getter（约L385-392，含 getter 内部的遍历逻辑和黄框颜色判断）
- [x] 1.2 在 `scripts/autoload/current.gd` 中删除 `coin_slime_num := 1`（约L394）及其上方注释 `## 金币史莱姆总数`
- [x] 1.3 在 `scripts/autoload/current.gd` 中删除 `killed_coin_slime := false`（约L463）及其上方注释 `## 击杀过金币史莱姆`

## 2. 删除金币史莱姆生成和追踪逻辑（game_manager.gd）

- [x] 2.1 在 `scripts/game_manager.gd` 中删除 `_create_coin_slime()` 函数（约L667-676），含函数定义、`normal_slime_array` 判断、黄框颜色设置逻辑
- [x] 2.2 在 `scripts/game_manager.gd` 的 `_clear_all_slimes()` 中删除 `Current.killed_coin_slime = false`（约L360）
- [x] 2.3 在 `scripts/game_manager.gd` 的 `_turn_clean()` 中删除注释 `## 重置击杀过金币史莱姆标记` 和 `Current.killed_coin_slime = false`（约L1128-1130）
- [x] 2.4 在 `scripts/game_manager.gd` 的 `_turn_process()` 中删除注释 `## 生成金币史莱姆`（约L1011）

## 3. 删除金币史莱姆击杀逻辑（slime_small.gd）

- [x] 3.1 在 `scripts/slime_small.gd` 中删除击杀金币史莱姆的if块（约L105-108）：注释 `## 增加金币`、黄框颜色判断、`killed_coin_slime = true`、`total_coins += 1`

## 4. 删除金币史莱姆相关buff文件

- [x] 4.1 删除文件 `scripts/buff/coin_slime_plus_one_buff.gd`
- [x] 4.2 删除文件 `scripts/buff/coin_resonance_buff.gd`
- [x] 4.3 删除文件 `scripts/buff/attack_coin_slime_score_increase_buff.gd.bak`

## 5. 更新buff.json配置

- [x] 5.1 在 `config/buff.json` 中删除 `coin_slime_plus_one` 条目（约L56-63）
- [x] 5.2 在 `config/buff.json` 中将 `coin_resonance` 条目替换为 `slime_resonance`：buff_id→`slime_resonance`、buff_name→`史莱姆共鸣`、buff_tooltip→`每有1个史莱姆存活，以这次得分为基础，额外增加3%倍率的分数`、buff_res→`res://scripts/buff/slime_resonance_buff.gd`，其余不变

## 6. 新增史莱姆共鸣buff

- [x] 6.1 创建 `scripts/buff/slime_resonance_buff.gd`：extends Buff，`set_buff()` 加载icon创建texture设置tooltip，`process_buff()` 读取 `Current.all_enemy_array.size()` 作为 slime_count，若>0则 append lock、计算 `int(Current.once_total_score × slime_count × 0.03)` 加分、显示float_number和big_flow、await 1秒后更新total_score并erase lock，`clear_buff()` 为 pass

## 7. 修复过关结算UI文字

- [x] 7.1 在 `scenes/main.tscn` 中将 `stage_clear_label_2` 的 text 从 `"剩余回合奖励"` 改为 `"剩余生命奖励"`（约L5769）

## 8. 更新设计文档

- [x] 8.1 在 `GAMEPLAY_DESIGN_CURRENT.md` 中删除特殊史莱姆表格的"金币史莱姆"行（约L78）
- [x] 8.2 在 `GAMEPLAY_DESIGN_CURRENT.md` 中删除金币来源表格的"击杀金币史莱姆 +1"行（约L158）
- [x] 8.3 在 `GAMEPLAY_DESIGN_CURRENT.md` 的buff列表中删除"金币史莱姆+1"行和"击杀金币史莱姆"行，添加"史莱姆共鸣"行
- [x] 8.4 在 `GAMEPLAY_DESIGN_CURRENT.md` 的过关奖励表格中将"剩余回合 10-当前回合 金币"改为"剩余生命 剩余HP值 金币"（约L407）