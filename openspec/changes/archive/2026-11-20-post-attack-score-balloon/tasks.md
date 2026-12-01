## 1. 申报基础设施

- [x] 1.1 `scripts/autoload/buff_system.gd`：`do_buff()` 增加当前效果上下文（set/clear 惯例对齐 `float_context_buff`）与 `declare_score_contribution(delta)` 申报接口；`_track_family_contribution()` 与 resonance ramp 叠层改由申报值驱动（`once_total_score` 快照、`total_score` 中途读取者的语义均不变，见 design D2）；验证：`test/scripts/buff/` 下新增探针断言——申报 +50 时家族累积与 ramp 按申报值入账、未申报与负申报不叠 ramp（spec `post-attack-score-balloon`「得分贡献即时申报」3 个场景 + `resonance-overlord-delayed`「永久叠层累加」5 个场景）
- [x] 1.2 `scripts/autoload/current.gd`：`total_score` setter 增加展示静默开关（静默期间跳过 `game_manager.total_score.text` 直写与 `big_flow_effect` 脉冲，`_run_score_earned` 记账照常累加；set/clear 惯例对齐既有静音窗口，并与 `score_board_float_muted` 注释互指避免误用）；验证：探针断言静默期间 setter 写入后 `_total_score` 与 `run_score_earned` 更新、计分板文字与脉冲不触发，解除后恢复
- [x] 1.3 顺序依赖审计落档：逐个核对 post_attack 管线 37 buff + 4 debuff 的读写面（`once_total_score` 快照 / `total_score` 中途读取 / `once_total_score` 回写），确认无 design.md D5 审计结论之外的新依赖；发现新依赖时先更新 design.md 再继续迁移；验证：审计清单核对完毕，无未记录依赖

## 2. 演出运行器

- [x] 2.1 新增 `score_token.tscn` + 脚本：来源图标（buff_icon → debuff_icon 回退、均无则纯数值）+ 有符号数值、贝塞尔弧线飞向目标位、飞行约 0.6s、负向红色；验证：Godot 中手动触发一条 token，图标与数字并排、弧线飞行、到达回调正常
- [x] 2.2 新增 `score_balloon.tscn` + 脚本：出生悬停英雄头顶、种子数字、吸收时数字滚动（约 0.25s 缓动）+ 弹跳脉冲（约 +15% 回弹）、位数分档字号（3 位 48px / 4 位 56px / 5 位 64px / 6 位及以上 72px 封顶）、定格 0.5s、划弧线飞向计分板总分位置后消失；验证：构造 0 / 1 / 8 / 12 条 token 序列目测种子、滚动、分档、封顶与终点行为（spec「气球生命周期」4 个场景）
- [x] 2.3 演出编排器：接收申报列表，按管线执行顺序每 0.2s 发射一个 token（起飞点为来源效果 buff 图标全局坐标，复用 `buff_pop_effect` 闪烁），连发窗口上限 2.5s、超出部分合并一条汇总 token，编排完成返回可 await 的入账完成信号；验证：12 条申报的连发总时长 ≤2.5s 且含合并 token（spec「token 错峰连发与来源归属」4 个场景）

## 3. 效果迁移

- [x] 3.1 迁移 22 个 post_attack sleeper buff（swarm_tithe、tide_crusher、coin_mirror_score、mint_press、golden_touch、full_range_assault、power_slime_bounty、power_surge、drop_hunter、position_master、hunt_pursuit、swift_amplify、rush_strike、dice_mastery、color_brand、rainbow_surge、resonance_chain、four_color_resonance、chromatic_frenzy、late_bloom、curse_burner、last_stand）：删除 `await Tools.time_sleep(1)` 与 `float_number_effect` 自弹，改 `declare_score_contribution`；验证：`test/scripts/buff/run_buff_tests.gd` 全量通过 + 逐个目测不再有英雄位置飘字
- [x] 3.2 迁移 4 个 post_attack debuff（attack_weaken、power_backlash、drop_penalty、score_ceiling）：同款改造，负向申报产生红色 token；验证：赋能攻击被反噬/顶分/掉落惩罚/总分削弱各自触发时红色 token 飞入气球、数字减少（spec「负向贡献红色 token」场景）
- [x] 3.3 迁移 15 个不睡效果中的得分产出者（scorched_earth post_attack 分支、各产出得分的霸主含 ×1.5 尾巴、resonance_overlord 等）：改申报，无得分效果（tax_collector 等被动、mass_kill_heal 等资源类、kill_score_empower 等属性类）不动；验证：共鸣/进化/猎杀等 ≥4 族 build 攻击一次，各族贡献各一条 token、属性类仍走计分板行内飘字（spec「既有反馈渠道不受影响」2 个场景）

## 4. 主流程接线

- [x] 4.1 `scripts/skill_system.gd` `skill_attack()`：t≈0.6 主飘字替换为气球种子出生；主分写入前开启 `total_score` 展示静默；`do_post_attack_buff` 后调用演出编排器并 await 入账完成，入账时刻解除静默 + 显示同步 + 一次 `big_flow_effect` 脉冲；验证：无 buff 攻击仅见种子气球飞入计分板且总分入账一次
- [x] 4.2 攻击锁收口：post_attack 路径逐 buff `public_lock_array` 加锁退役，`wait_for_buff_finish()` 的等待对象改为气球入账完成；`pre_enemy_turn` / `pre_hero_turn` / 掉落奖励路径的锁与等待行为不动；验证：气球未入账前敌方回合不开始（spec「攻击锁等待入账」场景），跳过回合、掉落选择流程无回归
- [x] 4.3 演出异常兜底：演出编排器异常/中断时强制解除静默并同步计分板显示、释放锁；验证：人为中断演出后计分板显示与锁状态自愈，无卡死

## 5. 测试与整体验证

- [x] 5.1 buff 测试框架扩展：申报口径断言（家族累积、resonance ramp、族主 ×1.5 基于申报值）替换差值测量断言；验证：`test/scripts/buff/` 相关用例（test_resonance_buffs、test_combo_buffs 等）改造后全量通过
- [x] 5.2 端到端探针：多贡献攻击场景断言——结算耗时与触发数量无关、演出定长（8 贡献约 4.6s）、演出期间计分板静默、入账一次脉冲（spec「计分板静默与一次入账」3 个场景 + 「结算耗时与触发数量无关」场景）
- [x] 5.3 观感校准：token 间隔、飞行弧线、弹跳强度、字号档目测微调（对齐 6.3 目测定稿惯例），最终数值回写常量；验证：进游戏完整打一关（含 boss、精英、升级选卡）目测定稿
  - 定稿值：TOKEN_INTERVAL=0.35 / BURST_WINDOW=9（上限联动推导 24 枚，owner 拍板自草案 2.5 放宽）/ FREEZE=0.25 / FLY_TO_BOARD=0.4 / DIGIT_TIERS 基线 18 档（3~6 位 24/28/32/36）/ OUTLINE_MAX=10 / 描边公式 font_size/2 / BALLOON_HERO_GAP=6.0 / X_OFFSET=0 / token ICON_LABEL_GAP=-2（stretch SCALE 填满 + 数字左对齐）
  - 观感期定位类 bug 修复：气球/token 缩放轴心（pivot）左上角塌陷、计分板三层嵌套 scale 单位错配、静默期落点按旧值测宽、rect 撑大漂移、token 图标 KEEP_ASPECT 不放大空白——探针均补了对应回归断言（文字渲染中心=落点、scale 嵌套落点、视觉中心=原点）
  - 临时诊断（board_target/balloon_arrival 落盘）已随定稿移除
- [x] 5.4 回归三件套：读档零飘字断言（`test/scripts/save/save_flow_test.gd`）不受影响；pre_enemy_turn / pre_hero_turn 窗口飘字与等待行为不变；`openspec validate "post-attack-score-balloon" --type change` 通过；验证：三项逐条执行确认
