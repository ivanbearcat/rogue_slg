## Purpose

攻击结算后把 post_attack 管线内全部 buff/debuff 的得分贡献集中呈现为一次"汇总气球"演出：贡献 token 从各自图标处错峰飞入英雄头顶的滚动数字气球，气球最终飞向计分板一次性入账，让玩家既看清每段贡献的来源、也看清本次攻击的总增量，且播报总时长不随触发效果数量线性膨胀。

## ADDED Requirements

### Requirement: 得分贡献即时申报

post_attack 管线内的 buff/debuff SHALL NOT 自行在英雄位置弹出得分飘字，也 SHALL NOT 在 `process_buff()` 内包含固定时长的硬等待；其得分变化 SHALL 通过申报（来源效果 + 有符号数值）提交给结算播报系统。申报的数值 SHALL 在申报时刻即时写入得分状态，游戏逻辑 SHALL 不等待演出完成。本次未触发或未改变得分的效果 SHALL 不申报。

#### Scenario: 申报即时生效

- **WHEN** post_attack 管线内某 buff 本次触发并申报 +50 得分
- **THEN** 该 +50 在申报时刻立即计入得分状态，不等任何演出

#### Scenario: 结算耗时与触发数量无关

- **WHEN** 一次攻击中 8 个 post_attack 效果全部触发得分贡献
- **THEN** 全部数值结算完成的耗时与仅 1 个效果触发时相同，不含播报演出时间

#### Scenario: 无得分效果不申报

- **WHEN** 某 post_attack 效果本次未触发或未改变得分（如族数不足而跳过的霸主）
- **THEN** 不产生任何 token，气球数字不受影响

### Requirement: token 错峰连发与来源归属

每条得分贡献 SHALL 产生一个"来源图标 + 数值"token：从来源效果图标所在位置起飞，沿弧线飞向气球；token 的发射顺序 SHALL 与管线内效果的执行顺序一致，相邻 token 的发射间隔 SHALL 固定，同一次攻击的 token 发射总时长 SHALL 有上限，超出的剩余贡献 SHALL 合并为一条汇总 token。token 的来源图标 SHALL 沿用 buff 图标字段（buff_icon）优先、debuff 图标字段（debuff_icon）回退的取图规则，均无有效值时 token SHALL 仍以纯数值飞行。负向得分贡献 SHALL 以红色 token 呈现。

#### Scenario: token 携带来源图标

- **WHEN** 猎杀追击（hunt_pursuit）本次申报 +35 得分贡献
- **THEN** 一条带猎杀追击图标的 "+35" token 从其在 BUFF 栏的图标位置起飞，沿弧线飞向气球

#### Scenario: 发射顺序与管线一致

- **WHEN** 管线内效果 A 先于效果 B 申报贡献
- **THEN** A 的 token 先于 B 的 token 发射，二者间隔为固定错峰间隔

#### Scenario: 负向贡献红色 token

- **WHEN** 攻击削弱（attack_weaken）申报 -80 得分贡献
- **THEN** 该 token 显示为红色 "-80"，同样飞入气球并使气球累计值减少

#### Scenario: 大量触发的连发封顶

- **WHEN** 同一次攻击有 12 个效果申报得分贡献
- **THEN** token 发射总时长不超过连发窗口上限，超出的贡献合并为一条汇总 token 飞入气球

### Requirement: 气球生命周期

气球 SHALL 在攻击骰型得分确定时出生并悬停于英雄头顶，种子数字为该骰型得分，SHALL NOT 携带骰型名称标签。token 到达时气球数字 SHALL 滚动至新累计值并伴随一次弹跳脉冲；气球字号 SHALL 随累计值位数分档增长且有封顶（达到最高档后不再增大）。全部 token 到达后气球 SHALL 定格悬停片刻，随后沿弧线飞向计分板总分位置，到达后消失。

#### Scenario: 种子为骰型得分

- **WHEN** 攻击结算产生骰型得分 +120（本次无任何 buff 贡献）
- **THEN** 气球在英雄头顶显示 "+120"，定格悬停后飞向计分板，全程无骰型名称标签

#### Scenario: 数字滚动与吸收脉冲

- **WHEN** 一条 +50 的 token 落入当前显示 +120 的气球
- **THEN** 气球数字滚动到 +170，并伴随一次弹跳脉冲

#### Scenario: 位数分档与封顶

- **WHEN** 气球累计值从 999 增长到 1000
- **THEN** 字号升一档；值继续增长超过最高档位后，字号保持封顶不再增大

#### Scenario: 终点为计分板

- **WHEN** 最后一条 token 被吸收且定格悬停结束
- **THEN** 气球沿弧线飞至计分板总分位置后消失

### Requirement: 计分板静默与一次入账

气球演出期间计分板总分显示 SHALL 保持静默（维持攻击结算前的数值，不随各贡献逐次跳变）。气球到达计分板时刻 SHALL 将本次攻击的全部得分增量一次性同步至计分板并伴随一次入账脉冲。攻击锁 SHALL 保持至气球入账完成，敌方回合与后续流程 SHALL NOT 在入账前开始。

#### Scenario: 演出期间计分板不跳变

- **WHEN** 8 条得分贡献逐条被气球吸收
- **THEN** 计分板总分显示在入账前保持攻击结算前的数值不变

#### Scenario: 一次入账脉冲

- **WHEN** 气球到达计分板
- **THEN** 计分板总分一次性更新为包含全部贡献后的新值，并播放一次入账脉冲

#### Scenario: 攻击锁等待入账

- **WHEN** 气球尚未到达计分板
- **THEN** 玩家操作与敌方回合流程保持锁定，不得提前开始

### Requirement: 既有反馈渠道不受影响

非得分反馈 SHALL 维持既有渠道：属性增减 SHALL 仍由计分板行内飘字承载；金币、HP 等资源反馈 SHALL 仍在各自归属地显示；击杀播报、技能得分、升级提示等既有飘字 SHALL 保持现状。pre_enemy_turn / pre_hero_turn 时序的飘字与等待行为 SHALL NOT 因本能力改变。

#### Scenario: 属性增减仍走行内飘字

- **WHEN** 某 post_attack 效果使对子倍率 +3%
- **THEN** 计分板对子行弹出 "+3%" 增减飘字（行为与既有规格一致），不进入气球

#### Scenario: 敌方回合播报不变

- **WHEN** 敌方回合 debuff 触发扣分
- **THEN** 其飘字呈现与等待行为保持本能力引入前的现状
