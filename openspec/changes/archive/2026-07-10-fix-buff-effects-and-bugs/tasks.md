## 1. 架构级修复：累积追踪重构（#5 猎杀霸主）

- [x] 1.1 在 `buff_system.gd` 中将 `do_buff()` 的 local 变量 `family_accumulation` 提升为成员变量 `_current_family_accumulation: Dictionary`，在 `do_buff()` 开头清空它
- [x] 1.2 修改 `_track_family_contribution()` 写入 `_current_family_accumulation` 而非 local 参数（移除 family_accumulation 参数）
- [x] 1.3 修改 `get_family_accumulation(family)` 读取 `_current_family_accumulation` 而非 `_last_family_accumulation`，保留 `_last_family_accumulation` 在 `do_buff()` 结尾赋值用于跨轮查询
- [x] 1.4 验证 `hunt_overlord_buff.gd` 的 `process_buff()` 调用 `get_family_accumulation("hunt")` 现在返回当前轮实时累积值
- [x] 1.5 运行猎杀系霸主测试，确认4个猎杀buff后首次攻击即触发霸主50%加分

## 2. 架构级修复：霸主注册时序数据驱动（#6 击杀强化）

- [x] 2.1 在 `config/buff.json` 中将 `evolution_overlord` 的 `buff_type` 从 `"post_attack_buff"` 改为 `"pre_hero_turn_buff"`
- [x] 2.2 修改 `game_manager.gd` 的 `_set_buff()` line 766，将硬编码的 `BuffSystem.set_post_attack_buff(overlord, BuffSystem.buff_type.ALWAYS)` 改为 `BuffSystem.callv("set_" + overlord_row["buff_type"], [overlord, BuffSystem.buff_type.ALWAYS])`
- [x] 2.3 验证其他7个霸主（buff_type 仍为 `post_attack_buff`）注册行为不变
- [x] 2.4 验证 evolution_overlord 注册到 `pre_hero_turn/ALWAYS` 管线，非攻击回合（直接结束回合）时 `do_pre_hero_turn_buff` 触发 `process_buff()`
- [x] 2.5 在 `evolution_overlord_buff.gd` 的 `process_buff()` 中为 +1 基础分和 +1% 倍率添加视觉反馈（浮动数字效果），让玩家可见效果生效

## 3. 旺盛疾跑 HP 联动（#1）

- [x] 3.1 在 `current.gd` 的 `player_hp` setter 中增加 `EventBus.event_emit("hp_changed")` 事件发射
- [x] 3.2 在 `buff_system.gd` 的 `_ready()` 中订阅 `hp_changed` 事件，回调中遍历所有管线找到 `vigor_sprint` buff 并调用其 `process_buff()`
- [x] 3.3 或者：在 `vigor_sprint_buff.gd` 的 `set_buff()` 中订阅 `hp_changed`，在 `clear_buff()` 中取消订阅，事件回调调用 `process_buff()`
- [x] 3.4 验证 HP 从 ≥80% 降到 <80% 时移动力 -1，HP 从 <80% 升到 ≥80% 时移动力 +1
- [x] 3.5 验证 `pre_hero_turn` 时序仍正常触发 `process_buff()`（保持原有行为）

## 4. 诅咒焚烧 debuff 检测修复（#2）

- [x] 4.1 在 `curse_burner_buff.gd` 的 `process_buff()` 中，将遍历 `Current.public_lock_array` 匹配字符串模式的逻辑替换为遍历 `game_manager.debuff_container.get_children()` 计数有 `debuff_meta` 元数据的节点
- [x] 4.2 验证有 debuff 时触发 `once_total_score * debuff_count * 0.08` 加分，无 debuff 时不触发
- [x] 4.3 验证 public_lock_array 为空但 debuff_container 有 debuff 时仍正常触发

## 5. 绝境霸主效果重构（#3）

- [x] 5.1 清空 `desperation_overlord_buff.gd` 的 `process_buff()` 中所有计分逻辑（删除 family count 检查、累积读取、debuff 计数、+8% 计算、加分、浮动数字、族内闪烁），仅保留 `pass` 或直接清空函数体
- [x] 5.2 保留 `set_buff()` 中的全局免死授予逻辑（`has_death_immunity = true`、`death_immunity_used = false`）不变
- [x] 5.3 删除 `desperation_overlord_buff.gd` 中不再使用的 `_get_debuff_count()` 辅助方法
- [x] 5.4 更新 `tooltip_formatter.gd` 中 `OVERLORD_EFFECTS["desperation"]` 描述，删除"+8%/debuff"部分，改为"绝境系Buff≥4时激活，获得1次全局免死"
- [x] 5.5 更新 `config/buff.json` 中 `desperation_overlord` 的 `buff_tooltip` 字段，删除"+8%"相关描述

## 6. 战场补给回血排查与修复（#4）

- [x] 6.1 在 `game_manager.gd` 的 `_apply_war_supply_heal()` 中增加 `print` 日志：输出 `is_buff_registered("war_supply")` 返回值、`potion_count`、`potion_max` 当前值
- [x] 6.2 运行游戏，从商店购买 war_supply 后再购买其他 buff，查看日志确认根因
- [x] 6.3 如果 `is_buff_registered` 返回 false：排查 buff 注册时序问题
- [x] 6.4 如果 `potion_count >= potion_max`：确认是否为预期行为（血瓶已满），考虑是否需要 UI 提示
- [x] 6.5 如果代码逻辑正确但 UI 未刷新：排查 `potion_count` setter 的 UI 更新逻辑
- [x] 6.6 修复确认的根因，移除调试日志

## 7. 破釜沉舟加分闪烁（#7）

- [x] 7.1 在 `skill_system.gd` 的 `skill_attack()` line 120-126 破釜沉舟加分代码块中，在 `se_add_num > 0` 且加分执行后，通过 `BuffSystem.get_buff_instance("scorched_earth")` 获取 buff 实例
- [x] 7.2 如果 buff 实例存在且 `buff.buff_texture` 不为 null，调用 `EffectManager.buff_pop_effect(buff.buff_texture)`
- [x] 7.3 验证加分时 buff 图标闪烁，与扣血时（pre_hero_turn 的 `buff_pop_effect`）行为一致
- [x] 7.4 验证 `se_add_num == 0`（空攻）时不触发闪烁

## 8. 测试与验证

- [x] 8.1 更新 `test/scripts/buff/test_desperation_buffs.gd` 中 `test_desperation_overlord_buff` 测试用例，删除 +8%/debuff 相关断言，保留免死授予断言
- [x] 8.2 在 `test/scripts/buff/` 中新增或更新猎杀霸主测试，验证4个猎杀buff后首次攻击即触发50%加分（累积值不再陈旧）
- [x] 8.3 在 `test/scripts/buff/` 中新增进化霸主测试，验证 pre_hero_turn 时序触发且非攻击回合也生效
- [x] 8.4 新增旺盛疾跑 HP 变化测试，验证 HP 变化时移动力实时加减
- [x] 8.5 新增诅咒焚烧 debuff 检测测试，验证 debuff_container 计数方式
- [x] 8.6 运行 `test/scripts/buff/run_buff_tests.gd` 全量回归测试，确认所有 buff 测试通过
- [x] 8.7 在编辑器中手动测试：凑齐4个猎杀buff攻击、凑齐4个进化buff结束回合、购买war_supply后购买buff、破釜沉舟加分闪烁
