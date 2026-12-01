## Why

攻击后的 BUFF 结算播报与数值生效深度耦合：40+ 个效果挂在 post_attack 管线上串行 `await` 执行，其中 26 个内嵌 `await Tools.time_sleep(1)` 硬等飘字淡出——成型 build 一次攻击触发 8 个即 8 秒以上的逐段播报；且全部得分飘字在英雄位置同点弹出，每段真实阅读窗口仅约 0.6 秒，玩家来不及分辨"哪段数字来自哪个 buff"，15 个不等待的效果更与前一个同帧重叠。结果是双重恶化：单段看不清，整段拖太久。

## What Changes

- **数值与播报解耦**：post_attack 管线内全部效果改为数值即时生效，移除各自的 `time_sleep(1)` 硬等待与英雄位置飘字；播报由独立演出承接。
- **新增得分汇总气球**：出生并悬停在英雄头顶，种子为本次骰型得分（替代现有攻击主飘字，不带骰型标签）；吸收期间数字滚动增长、字号按位数分档、每次吸收带弹跳脉冲；定格后划弧线飞入计分板总分，触发一次入账脉冲。
- **新增贡献 token 流**：每个触发的 buff/debuff 从自身图标位置发射"来源图标 + 数值"token，按管线注册顺序固定间隔错峰连发，贝塞尔弧线飞入气球；负向贡献为红色 token。
- **贡献申报制**：buff/debuff 停止自行弹飘字，改为向结算系统申报 `来源 + 数值`；家族累积（族主 ×1.5）与共鸣 ramp 改由申报值驱动，替换现有的 total_score 前后差值测量。
- **计分板静默-入账节奏**：演出期间计分板总分静默不跳变，气球入账时刻同步一次并脉冲（沿用既有静音窗口惯例）；攻击锁改为等待气球入账完成（定长演出，不再随 buff 数量线性膨胀）。
- **频道分离**：属性增减维持既有计分板行内飘字；金币/HP 等资源维持各自归属反馈；击杀播报、技能得分、升级提示等既有飘字不变。
- 敌方回合（pre_enemy_turn）的 debuff 播报与负向排水球为后续独立变更，不在本次范围。

## Capabilities

### New Capabilities

- `post-attack-score-balloon`: 攻击后得分汇总气球与 token 演出——贡献申报口径、token 错峰连发规则（图标归属、注册顺序、负向红 token）、气球生命周期（种子出生 / 滚动吸收 / 位数分档字号 / 定格 / 飞入计分板一次入账）、攻击锁等待对象与计分板静默窗口。

### Modified Capabilities

- `buff-float-icon`: post_attack 执行窗口内的得分贡献不再产生英雄位置飘字，改由 token 承载来源图标（buff_icon → debuff_icon 回退规则沿用）；攻击得分不再作为独立纯数字飘字弹出，改由气球种子承接；其余时序窗口的飘字行为保持不变。
- `resonance-overlord-delayed`: "正向得分贡献"的定义由"buff 执行前后 `Current.total_score` 的增量"改为"buff 申报的正向得分贡献"；`resonance_overlord` 的加分反馈由 `float_number_effect` 飘字改为 token + 气球承载。

## Impact

- `scripts/autoload/buff_system.gd`：`do_buff()` 收集贡献申报；`_track_family_contribution()` 与 resonance_ramp 叠层改申报驱动。
- `scripts/buff/*.gd`（22 个 post_attack 睡眠效果）与 `scripts/debuff/*.gd`（4 个 post_attack 效果）：移除 `time_sleep(1)` 与自弹飘字，改为申报贡献。
- 新增气球与 token 场景/脚本（挂 EffectManager 或独立演出运行器），涉及 `scenes/` 新增两处资源。
- `scripts/skill_system.gd`：`skill_attack()` 主飘字改为气球种子；`wait_for_buff_finish()` 的等待对象改为气球入账完成。
- `scripts/autoload/current.gd` + `scripts/game_manager.gd`：计分板总分静默窗口与入账同步脉冲；攻击锁语义收口。
- 顺序依赖审计对象（设计阶段逐个核对）：`attack_weaken`/`power_backlash`/`drop_penalty` 从 `total_score` 现值计算扣减、`last_stand` 读总分阈值、`score_ceiling` 回写 `once_total_score`、`resonance_chain` 叠层更新与加分的先后。
- 不动：pre_enemy_turn / pre_hero_turn 管线播报、计分板行内飘字（`score-board-delta-float` 既有行为）、击杀播报、存档/读档路径（气球为演出层，不入存档快照）。
