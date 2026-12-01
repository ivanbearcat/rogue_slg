## ADDED Requirements

### Requirement: 双倍攻击得分 token 化
双倍攻击（金币技能）触发时 SHALL 以申报制呈现另一份得分：数值路径保持现状（总分直接累加本次骰型得分），SHALL NOT 在英雄位置弹出旧式无图标得分飘字；该得分贡献 SHALL 通过申报提交给结算播报系统，产生的 token SHALL 与既有 BUFF token 同款（来源图标 + 有符号数值，图标为双倍攻击技能图标）。该 token SHALL 在英雄头顶 buff 图标处出生并执行一次弹起出生动画（上抛越顶后从气球文字上沿直接落入气球，SHALL NOT 回落出生位后二次起跳）；气球 SHALL 吸收该得分并滚动至新累计值。数值结算耗时 SHALL 不因该演出变化，该 token 的申报顺序 SHALL 遵循管线执行顺序。

#### Scenario: 双倍攻击触发申报另一份得分
- **WHEN** 玩家在英雄格使用双倍攻击技能后完成攻击，本次骰型得分为 200
- **THEN** 总分数值路径照常累加 +200，且演出中产生一条带双倍攻击图标与 "+200" 的 token

#### Scenario: 弹起后飞入气球
- **WHEN** 双倍攻击 token 发射
- **THEN** token 在英雄头顶图标处弹起上抛（顶点越过气球），下落时从气球文字上沿直接进入气球并被气球吸收

#### Scenario: 气球数字计入另一份得分
- **WHEN** 无其他得分贡献且本次骰型得分为 200
- **THEN** 气球种子为 +200，吸收双倍攻击 token 后滚动至 +400

#### Scenario: 不再弹出旧式伤害飘字
- **WHEN** 双倍攻击触发
- **THEN** 英雄位置 SHALL NOT 出现旧式无图标得分飘字，也 SHALL NOT 产生额外的得分演出等待

## MODIFIED Requirements

### Requirement: token 错峰连发与来源归属

每条得分贡献 SHALL 产生一个"来源图标 + 数值"token：从来源效果图标所在位置起飞，沿弧线飞向气球；来源效果无 BUFF/DEBUFF 栏图标时（如金币技能来源），token SHALL 从该效果实际图标位置（英雄头顶 buff 图标）起飞，SHALL NOT 回退为从气球位置起飞。token 的发射顺序 SHALL 与管线内效果的执行顺序一致，相邻 token 的发射间隔 SHALL 固定，同一次攻击的 token 发射总时长 SHALL 有上限，超出的剩余贡献 SHALL 合并为一条汇总 token。token 的来源图标 SHALL 沿用 buff 图标字段（buff_icon）优先、debuff 图标字段（debuff_icon）回退的取图规则，均无有效值时 token SHALL 仍以纯数值飞行。负向得分贡献 SHALL 以红色 token 呈现。个别 token 的出生动画（如弹起）SHALL NOT 改变其他 token 的发射节奏与到达顺序。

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

#### Scenario: 无栏图标效果从其实际图标位置起飞
- **WHEN** 双倍攻击（金币技能来源，图标位于英雄头顶而非 BUFF 栏）申报得分贡献
- **THEN** 该 token 从英雄头顶 buff 图标的全局位置起飞，SHALL NOT 回退为从气球位置起飞

#### Scenario: 弹起不影响其他 token
- **WHEN** 双倍攻击 token 执行弹起出生动画期间，后续效果按固定错峰间隔发射
- **THEN** 后续 token 的发射时刻与到达顺序与无弹起时一致
