# Tasks: add-telemetry-jsonl-recording

## 1. Telemetry autoload 基础

- [x] 1.1 创建 `scripts/autoload/telemetry.gd`:device_id 生成与持久化(`user://telemetry/device.cfg`,ConfigFile)、`client_ver` 读取(`ProjectSettings` 的 `application/config/version`,缺省 "dev")、schema_ver=1 常量
- [x] 1.2 实现 `_safe_write(event, payload)`:组装信封(读 Current 的 stage/round/coins/hp/score 标量)→ JSON 单行 → 追加写入当前 run 文件(READ_WRITE + seek_end + store_line + close);失败时 push_warning 一次并置 `_disabled` 后续跳过
- [x] 1.3 实现 run 文件管理:`run_start` 时生成 run_id(随机 hex)与文件路径 `run_<时间戳>_<runid8>.jsonl`;内存累积结构:本 run buffs 列表(含 source/acquired_stage)、本关 coin_skills_used、本关 potions_used 计数、stage_start 时刻

## 2. 注册与 run 生命周期埋点

- [x] 2.1 `project.godot` autoload 列表在 EventBus 之后追加 `Telemetry="*res://scripts/autoload/telemetry.gd"`,编辑器中确认加载无报错
- [x] 2.2 `scripts/ui/hero_select.gd` `_on_confirm_pressed`:确认后 emit `run_start`(payload 传英雄 id)
- [x] 2.3 `scripts/game_manager.gd` `_pre_hero_turn_begin` 失败分支(player_hp<=0):emit `run_end` payload `["fail"]`;`_on_stage_clear_button_pressed` 胜利分支(count_stage>=12 的 else):emit `run_end` payload `["win"]`

## 3. 关卡事件埋点

- [x] 3.1 `game_manager._ready` 尾部 emit `stage_start`(第 1 关起点)
- [x] 3.2 `game_manager._on_stage_clear_button_pressed` 中 count_stage+1 且 target_score 设置之后、`_pre_create_slime()` 之前 emit `stage_start`(后续关起点)
- [x] 3.3 `game_manager._check_stage_clear` return true 前 emit `stage_clear`,payload 传 `[stage_add_coin, hp_add_coin, highest_dice_add_coin]`;Telemetry 侧合成 duration_sec / rounds_used / coins_earned 分解 / buffs / coin_skills_used / potions_used 明细
- [x] 3.4 Telemetry 订阅现成 `clear_stage_buff` 事件:清掉累积 buffs 中 lifecycle 为 STAGE/ELITE 的条目

## 4. 商店与消费事件埋点

- [x] 4.1 `game_manager` 三个 `_on_buff_shop_button_N_pressed` 成功分支:emit `shop_tx` `["buff_buy", buff_id, 实际折后价]` 与 `buff_acquired` 由 `_set_buff` 统一处理(见 4.2)
- [x] 4.2 `game_manager._set_buff` emit `buff_acquired` `[buff_id, "shop"]`;`_spawn_elite_slime` / `_spawn_boss_slime`(固定 + 随机 curse 循环内)/ `_set_stage_debuff` emit `buff_acquired` `[debuff_id, "elite"/"boss"/"stage"]`
- [x] 4.3 `_on_shop_coin_skill_button_pressed` 成功分支(含替换路径)emit `shop_tx` `["coin_skill_buy", skill_id, cost]`;`_on_buff_refresh_button_pressed` 付费分支 emit `shop_tx` `["refresh", "buff_refresh", cost]`
- [x] 4.4 `scripts/coin_skill_system.gd` `_clicked_public_action` emit `coin_skill_used` `[coin_skill_name]`;Telemetry 累积到本关明细
- [x] 4.5 `game_manager._on_potion_button_pressed` 成功分支 emit `potion_used`;Telemetry 本关计数 +1

## 5. 验证

- [x] 5.1 `godot_validate_script` 校验 telemetry.gd 及所有改动的 .gd 无语法/类型错误
- [x] 5.2 实跑一局(至少通过 1 关 + 1 次商店购买 + 1 次金币技能 + 失败结束),检查 `user://telemetry/run_*.jsonl`:行均为合法 JSON,事件顺序正确(run_start 在首、run_end 在尾),stage_clear 含用时/金币分解/buff 明细
- [x] 5.3 中断测试:战局中强杀进程,重开确认新 run 新文件、旧文件行仍可解析
- [x] 5.4 验收约束确认:未来新增结算分支(如新失败原因)须同步补埋点(记录在 design 风险项)
