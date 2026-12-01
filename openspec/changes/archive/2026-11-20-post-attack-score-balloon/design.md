## Context

post_attack 管线现状（详见 proposal.md - Why）：`BuffSystem.do_buff()` 串行 `await` 各效果；22 个 buff + 4 个 debuff 内嵌 `await Tools.time_sleep(1)` 并在英雄位置自弹 `float_number_effect` 飘字；15 个不等待的效果同帧叠加飘字。数值生效与播报动画耦合在一起，总时长随触发数量线性膨胀。

关键既有机制（本设计的落点）：

- `Current.total_score` setter（current.gd:117-129）驱动计分板文字、`big_flow_effect` 脉冲、`run_score_earned` 遥测记账——静默窗口挂在此处。
- `Current` 已有静音窗口先例：`score_board_float_muted`（计分板行内飘字静默，score-board-delta-float 规格引入）与 `float_context_buff` 图标归属窗口，均为 set/clear 惯例。
- `EffectManager.float_context_buff` 窗口机制在 buff 管线四组、`_trigger_drop_bonus`、`_apply_drop_bonus` 三处写入；post_attack 窗口外的飘字行为保持不变。
- 攻击主流程 `skill_system.skill_attack()`：史莱姆 die 动画 → t≈0.6 主飘字 → t≈1.1 `total_score += dice_type_point` → 等英雄攻击动画 → 发射 `do_post_attack_buff` → `wait_for_buff_finish()` → 掉落处理。

## Goals / Non-Goals

**Goals:**

- post_attack 数值结算与播报解耦：结算即时完成（耗时与触发数量无关），播报为定长演出（8 个贡献约 4.6s 总时长，与 1 个贡献的差距 < 1s）。
- 每条贡献可归属（token 带来源图标）、总量可读（气球种子+滚动累计+定格）。
- 计分板总分一次入账脉冲，替代现状的逐次抖动。
- 家族累积（族主 ×1.5）与共鸣 ramp 的口径从差值测量改为申报，语义不变。

**Non-Goals:**

- pre_enemy_turn / pre_hero_turn 时序的播报改造（敌方回合"排水球"留作后续独立变更）。
- 掉落奖励路径（`_apply_drop_bonus`，`drop_bonus_trigger` 标签）：它在 `wait_for_buff_finish()` 之后运行，此时气球已退场；不纳入本期（见 Risks）。
- 击杀播报、技能得分、升级提示等非 post_attack 飘字。
- 气球美术资源制作与音效选型（实现期决定）。

## Decisions

### D1. 数值即时生效 + 计分板展示静默（而非延迟入账）

逻辑层维持现状时序：主分在 t≈1.1 写入 `total_score`，各贡献在 `process_buff()` 内即时写入。新增静默窗口仅压制 setter 的显示副作用（`total_score.text` 直写 + `big_flow_effect` 脉冲），`run_score_earned` 遥测记账照常累加。气球到达计分板时解除静默并做一次显示同步 + 脉冲。

**为什么不用"延迟到气球入账才写 total_score"**：三个 post_attack debuff 从 `total_score` 现值计算扣减（attack_weaken 15%、power_backlash 10%、drop_penalty 3%/骰），`last_stand` 读总分阈值——延迟入账会改变它们的计算基数与判定值，构成数值语义回归。即时结算 + 展示静默让所有中途读取者看到与现状一致的值。

### D2. 贡献申报挂在 BuffSystem，上下文沿用窗口惯例

`do_buff()` 在每个 `process_buff()` 前后维护"当前效果"上下文（与 `float_context_buff` 同款 set/clear 惯例）；效果内调用 `BuffSystem.declare_score_contribution(delta)`（有符号），BuffSystem 自动归属到当前执行的效果实例并完成三件事：数值写入仍由效果自己负责（保持既有语义）、家族累积按申报值入账、申报记录进入本次 post_attack 的播报列表。

**为什么放 BuffSystem 而非 EffectManager**：家族累积 `_track_family_contribution` 与 `resonance_ramp` 叠层本就在 BuffSystem，申报是它们的同源数据；EffectManager 只做演出。`float_context_buff` 机制保留给计分板行内飘字（pre_hero_turn 等窗口仍在用）。

**为什么数值写入留给效果自身**：保持 `process_buff()` 的现有计算语义逐字节不变（审计面最小），申报只做"记录 + 归属"，不改数值路径。

### D3. 演出运行器：气球 + token 双新场景，内联于 skill_attack

新增 `score_balloon.tscn`（气球）与 `score_token.tscn`（贡献 token），演出时序：

```
t≈0.6   气球出生悬停英雄头顶，种子=骰型得分（替代旧主飘字）
        【静默窗口开启（覆盖 t≈1.1 的主分写入）】
t≈1.7   攻击动画结束 → do_post_attack_buff 即时结算 → 演出开始
        token 按管线执行顺序每 0.2s 发射一个，飞行 ~0.6s（贝塞尔弧线）
        落入即：气球数字滚动（~0.25s 缓动）+ 弹跳脉冲（+15% 回弹）
        连发窗口上限 2.5s，超出的剩余贡献合并为一条汇总 token
最后     定格 0.5s → 气球划弧线 ~0.5s 飞向计分板 →
        解除静默 + 显示同步 + 一次入账脉冲 + 释放攻击锁
```

**为什么 token 从 buff 图标位置起飞**：BUFF 栏图标常驻，"图标闪 → 数字飞出 → 落入气球"建立天然空间归属；图标闪烁复用 `buff_pop_effect`（纯 modulate，零布局影响）。

**发射顺序用管线注册顺序**（而非按贡献大小排序）：实现最简、与结算顺序一致、叠层类效果的叙事顺序稳定。

**字号双通道**：位数分档为基础字号（5.3 目测定稿：3 位 24px → 4 位 28px → 5 位 32px → 6 位及以上 36px 封顶；初始档经观感反馈整体减半，分档增长结构不变），每次吸收的弹跳脉冲独立叠加——"这波多大"与"刚落袋这一下"两个信号不互相稀释。不挂骰型名称标签。

### D4. 锁与等待对象

`skill_attack()` 中 `wait_for_buff_finish()` 的等待对象改为"气球入账完成"（演出运行器返回的 awaitable）。post_attack 路径的逐 buff `public_lock_array` 加锁（"swarm_tithe_buff" 等）随 sleep 一起退役；锁时长从"N 个不确定"变为定长演出。其他时序（pre_enemy_turn 等）的锁机制不动。

### D5. 迁移面：逐文件改造 26 个效果

22 个 sleeper buff + 4 个 post_attack debuff：删除 `time_sleep(1)`、删除 `float_number_effect` 自弹与 `hero.add_child`、改为申报。15 个不睡的效果中，产出得分者（scorched_earth post_attack 分支、各霸主的 ×1.5 尾巴等）同样改为申报；不产出得分者（tax_collector 等 pass 型、mass_kill_heal 等资源类、kill_score_empower 等属性类）不动——属性类继续走计分板行内飘字。

**顺序依赖审计结论**（实现时逐文件复核）：

- `once_total_score` 是攻击基础分冻结快照，绝大多数效果从它计算 → 申报制不影响。
- `total_score` 中途读取者：attack_weaken / power_backlash / drop_penalty / last_stand → D1 保证其读取值与现状一致。
- `score_ceiling` 回写 `once_total_score`（超额部分）→ 管线内执行次序不变（只是不再 sleep），其后的效果读到的快照与现状一致。
- `resonance_chain` 先应用上次叠层再更新本次 → 申报不改变先后，仅"应用"动作的播报形态变化。

**迁移期逐文件复核落档（task 1.3，2026-11-19）**：逐个核对 post_attack 管线 37 buff + 4 debuff 的读写面，**无 D5 之外的新依赖**，补充三点细化结论：

- **唯一新语义连接点 = 家族累积读取者**：hunt_overlord 读 `get_family_accumulation("hunt")`（族主 ×1.5 尾巴）。差值测量改申报后两者仍同源——普通 hunt buff（购买序在前、ALWAYS 数组序在前）申报即时入账，霸主随后读到相同累计值；resonance_chain"先应用后叠层"同理不受影响。
- **非 post_attack 管线的得分写入者全项目排查**：唯一写 `total_score` 的非 post_attack 效果是 `double_score`（pre_attack 金币技能，无 family，现状差值测量也不入账）；pre_enemy_turn 的 score_drain/swarm_drain 为负向扣分（本就不入账）；掉落奖励路径（drop_bonus_trigger 标签，如 war_supply）被 `do_buff()` 全生命周期跳过、由 `_apply_drop_bonus` 手动触发，现状即不经差值测量 → 申报制对非 post_attack 时序的家族累积语义**零损失**，declare 仅在 post_attack 时序进播报列表。
- **22 个 sleeper 中的两枚特殊件**：golden_touch 的 `process_buff()` 为空（加分在关卡结算委托 `process_stage_clear()`，不在管线窗口内，保留现状不动）；mint_press 产出金币而非得分（资源类）→ 删 sleep 与英雄位置飘字（post_attack 管线禁硬等待 + 任务验证"不再有英雄位置飘字"），`total_coins += 2` 保留、金币 label 与 `buff_pop_effect` 图标闪烁承载反馈、不申报（spec「无得分效果不申报」+「金币等资源反馈维持归属渠道」）。

## Risks / Trade-offs

- [静默窗口覆盖期间玩家看到"旧总分"] → 这正是"未入账"叙事（气球承载当前收入）；静默窗口有界（定长演出），超时兜底：演出运行器异常时强制解除静默并同步显示。
- [26 个效果文件同批改造，回归面大] → 数值路径不动（D2），改造模式高度一致（删 sleep/删弹字/加申报）；buff 测试框架（test/scripts/buff/）既有用例全跑 + 新增申报口径断言。
- [极端 build 同次攻击贡献数 > 连发上限] → 合并汇总 token 兜底（规格已约束 ≤2.5s 连发窗口）。
- [token 起飞需要 BUFF 栏图标全局坐标，容器布局缩放换算易错] → 沿用计分板飘字挂载已有的"按祖先缩放换算本地值"先例（SCORE_BOARD_FLOAT_OFFSET 同款思路）。
- [掉落奖励路径仍是旧播报（串行 sleep 飘字），与气球演出风格断层] → 本期接受（时序上在锁释放之后，不与气球同屏）；后续变更可让 token 从掉落格起飞复用同一循环。
- [与 score-board-delta-float 的静音机制叠加] → 两者对象不同（总分显示 vs 行内飘字）、窗口不重叠语义（总分静默期间行内飘字照常），实现时加注释互指，避免误用同一开关。
- [主规格 resonance-overlord-delayed 存在历史乱码] → 本变更的 RENAMED+MODIFIED 已顺带把需求"resonance_overlord 延迟至下次攻击应用叠层效果"的畸形标题行修复为干净文本；仍有 3 个场景标题行含历史 U+FFFD 乱码（文件早于本变更已损坏），属存量数据质量问题，不纳入本变更，建议后续单独清理。

## Migration Plan

纯演出层重构，无存档兼容负担：气球/token 不入存档快照，`save_buff_rows()` / `restore_state()` 语义不变（resonance_chain 的 chain_multiplier 等实例状态照旧）。

实施顺序（对应 tasks.md）：申报基础设施（BuffSystem + 静默窗口）→ 演出运行器（气球+token 场景）→ 逐文件迁移 26 个效果 → 主流程接线（skill_attack）→ 测试与校准。

回滚策略：数值语义全程不变，回滚即还原效果文件的 sleep/自弹写法 + 移除演出调用；无数据迁移。

## Open Questions

- 连发期间音效（音高递增的"叮"系列）选型与音频资源——实现期决定，不影响结构与规格。
- telemetry-jsonl 是否为逐贡献申报增加事件字段（现有 `run_score_earned` 记账照常）：可后补，不改结构。
- 气球视觉（Shape 绘制 vs 贴图资源）与 token 图标尺寸最终观感校准——实现期按 6.3 目测定稿惯例调参。
