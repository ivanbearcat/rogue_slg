# add-save-system — tasks

## 1. 存档基础设施（SaveManager + 编解码层）

- [x] 1.1 新建 `scripts/autoload/save_manager.gd` 并注册 autoload（`project.godot`）：定义 `user://save.bin` 路径、magic 头（`RGSAVE1`）、`save_version: 1`、快照数据暂存变量与 `restoring_run` 标记；启动游戏后运行 `--headless` 冒烟确认 autoload 可加载、不报脚本错
- [x] 1.2 实现编解码层：`encode(Dictionary)` = `JSON.stringify` → gzip → AES-256-CBC（`FileAccess.open_encrypted`）+ 密文头部附 HMAC-SHA256（`Crypto.hmac_digest`）；`decode(bytes)` = 验 HMAC → 解密 → 解压 → `JSON.parse`，任何一步失败返回失败标记而非异常；密钥用 2~3 段散落常量盐拼装哈希成 32 字节，任何文件中不出现完整密钥；验证：roundtrip 编解码结果与原 Dictionary 相等，用十六进制查看器确认落盘文件为非可读密文
- [x] 1.3 实现原子写与坏档处置：写入 `user://save.tmp` → 校验字节完整 → `DirAccess.rename` 成 `save.bin`；`decode` 失败或版本不识别时把原文件字节转存 `user://save.corrupt` 并删除/隔离 `save.bin`；验证：手工截断/篡改一个真实存档后，游戏中读档走失败分支、产生 `save.corrupt`、无脚本报错
- [x] 1.4 实现 `has_valid_save()`（文件存在 + decode 成功 + 版本识别）供门控查询；验证：无档/有档/坏档三种首启状态下返回值正确

## 2. 快照 schema（capture / apply / UI 刷新）

- [x] 2.1 在 `SaveManager.capture()` 中汇集 run 级状态：以 `Current.reset_run_state()` 清单为基线逐字段导出（分数板/HP/防御/血瓶/回血累计/金币/等级经验能量/骰型板/免死标记/各计数器/pending 数量），并包含清单之外的 `BuffSystem.resonance_ramp`；验证：headless 测试脚本对比捕获值与运行时实际值一致
- [x] 2.2 补齐商店与关卡状态：`shop_buff_1/2/3`、`shop_buff_bought`、商店锁定按钮状态、金币技能商店购买与可用性、`_used_debuff_ids`、`slime_create_num/power_slime_num`；验证：同上 roundtrip 断言
- [x] 2.3 展平棋盘实体：英雄数据行（`hero_grid_index`、`hero_movement`）+ 每个史莱姆数据行（`enemy_grid_index`、颜色/`enemy_type`、`dice_point`、`enemy_hp`、`is_elite`、`is_boss`、`gate_type`、`gate_count`），Vector2 一律存 `[x, y]`；验证：roundtrip 后逐实体相等
- [x] 2.4 实现 `apply()` 直写灌入：所有 `Current` 变量只写 `_` 前缀内部变量（`_total_score/_player_hp/_max_hp/count_stage/count_round` 等），全程不触发任何 setter；随后调用聚合的 `refresh_all_ui()`（归拢 `_update_hp_ui/_update_potion_ui/_update_defense_ui/_update_score_heal_ui/_update_drop_slot_ui` 与分数板/骰型板/HUD label 直写、商店按钮状态批刷、按 `count_round` 静态计算船位置）；验证：headless 测试断言 apply 后各值正确且零 setter 副作用（无飘字、无 tween 启动，可通过监听 EventBus 演出事件计数验证）

## 3. 快照点接入与 buff 管线序列化

- [x] 3.1 在战局回合边界调用 `SaveManager.capture()`：敌方回合完全结束、回合按钮重新启用之前的同一个确定位置；验证：headless 脚本跑若干回合后检查快照时刻 `action_lock=false` 且 `public_lock_array` 为空
- [x] 3.2 为 `Buff` 基类增加 `save_state()/restore_state()` 虚方法（默认空实现），按 design spike 清单为持有跨回合实例状态的 buff 覆写：`fragile_buff`（`_defense_before_fragile`）、`armor_break_buff`（`_defense_reduced`）、`color_brand_buff`（`branded_color`）、`resonance_chain_buff`（`chain_multiplier`）、`hero_rush_buff/phantom_dash_buff/swift_streak_buff/vigor_sprint_buff`（`_move_granted`，恢复为 true 防双叠）、`life_barrier_buff`（`_defense_applied`）、`swift_overlord_buff`（`_move_bonus_added`）；`scorched_earth_buff._active_this_turn` 明确不存（每回合瞬态）；核对 `slime_chaos_buff.count_slime_reroll` 的生命周期后决定存或不存并在代码注释记录结论；验证：给装有上述 buff 的 run 存读一轮，实例本地状态恢复一致
- [x] 3.3 快照中 buff 按 `[{id, lifecycle, timing, local_state}]` 存列；实现 `BuffSystem.rebuild_from_save(rows)`：按 id 查 buff/debuff JSON 配置实例化 → `restore_state()` → 注册进对应管线；并审计快照清单内各 buff 的 `set_buff()` 是否含数值副作用（确认仅挂图标/tooltip 则重建安全，否则在 restore 路径处理）；验证：带 buff 战局重建后 `pipelines` 结构与图标列表与存档一致
- [x] 3.4 读档时恢复 `BuffSystem.resonance_ramp`；验证：跨关叠层后存读，`resonance_ramp` 数值保持且 tooltip 显示不变

## 4. 退出即保存（暂停菜单）

- [x] 4.1 `pause_ui.gd`："返回主菜单"改为 `SaveManager.flush_to_disk()` + 切回 splash；"退出游戏"改为 flush + `get_tree().quit()`；flush 只写盘不拍新快照、不等待演出；验证：在攻击动画进行中打开暂停菜单点击退出，进程退出前文件为最近回合边界快照内容（对照快照时刻状态），无卡死
- [x] 4.2 验证 flush 失败路径：写盘错误（模拟目录不可写）时给出现行 UI 可达的提示或日志且不崩溃，主菜单"继续"反映最后成功存档状态
- [x] 4.3 拦截窗口关闭请求（用户点 X / Alt+F4 直接关窗也要保存）：`SaveManager._ready` 调 `get_tree().set_auto_accept_quit(false)`，`_notification(NOTIFICATION_WM_CLOSE_REQUEST)` 收口为"退出即保存"——落盘最近一次回合边界快照（只写盘、不拍新快照、不等演出；无快照如主菜单直关则跳过）后 `get_tree().quit()`，防重入只收口一次；验证：headless 传播 WM_CLOSE_REQUEST 后进程收口退出，外部回读 `save.bin` 为边界快照内容且无 save.corrupt（test/scripts/save/save_close_test.tscn + save_close_checker.gd）

## 5. 读档恢复（restoring_run 分叉 + 继续按钮）

- [x] 5.1 `splash_menu.gd` 继续按钮门控：`_ready` 时按 `SaveManager.has_valid_save()` 启用/禁用，启用态显示 `关卡 X · 回合 Y`；点击 → `decode` 成功后把数据挂入 `SaveManager`、置 `restoring_run=true`、`change_scene` 进战局；验证：无档灰态点击无响应、坏档点击走失败分支禁用、"开始游戏"不受影响
- [x] 5.2 `game_manager._ready()` 增加 `restoring_run` 分叉：跳过 `reset_run_state()`、`clear_run_buffs()`、`_randomize_base_scores()`、金币=15、`_pre_create_slime()` 与首次关卡随机初始化；照常完成网格/英雄实例/AStar/UI 装配；新增按数据 API 重建：史莱姆实例（应用颜色/点数/HP/精英/BOSS/门槛）、商店货架与锁定状态、`BuffSystem.rebuild_from_save`、`apply()` + `refresh_all_ui()`；验证：保存点等价断言——重建第一帧的棋盘、HUD 数值、商店、buff 图标与退出前一致；（修订：预生成史莱姆同时按快照位置重建进 `_slime_create_array`（下一回合敌人回合照常掷骰入场）并点亮出生告警，与 `_pre_create_slime` 展示口径一致——已加入 headless 等价断言）
- [x] 5.3 恢复后停在"我方回合可操作"：不重播开场演出链（帘子/横幅），回合按钮启用、`action_lock=false`；验证：读档后立即可移动/攻击，无 `restoring` 残留标记
- [x] 5.4 rush 系 buff 防双叠回归：带 hero_rush（精英在场、`_move_granted=true`）的存档恢复后，`hero_movement` 不多加一格；验证：headless 测试用例断言移动范围数值不变

## 6. run 结束清档与生命周期

- [x] 6.1 结算画面两个按钮（再玩一次/退出）跳转处理开头同步删除存档槽文件；验证：胜利与失败各走一遍后 `user://save.bin` 不存在，主菜单"继续"为禁用态
- [x] 6.2 新开 run 与旧档隔离：再玩一次后建立的 run 拍第一份新快照前，旧档已被清成"无档"而非"旧局内容"；验证：死亡→再玩→早期退出→主菜单"继续"读到的关卡数是新 run 的（应为关卡 1 或无档禁用，绝不出现旧局关卡）

## 7. 回归与纪律保障

- [x] 7.1 "成对修改"纪律落地：在 `Current` 的 run 状态变量簇与 `SaveManager.capture()` 两处加互引注释（新增 run 字段必须同时改两处）；验证：注释可检索到对方位置，review 时可一眼发现漏改
- [x] 7.2 全流程手动回归脚本化：`test/scripts/` 下新增存档流测试（headless）：新 run → 推进 3 回合 → 退出保存 → 重启进程 → 继续 → 断言等价 → 打通关 → 断言清档；验证：脚本全绿输出
- [x] 7.3 写入中断模拟：落盘过程中强杀进程后重启，确认无半档被读、游戏正常；验证：`save.tmp` 残留被下次落盘覆盖/清理，`save.bin` 或为上一完整档或不存在
