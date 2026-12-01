## MODIFIED Requirements

### Requirement: buff/debuff 飘字显示来源图标

当一个 buff 或 debuff 效果在其执行窗口内产生得分飘字时，飘字 SHALL 在数字前方显示该效果的图标；无图标可用时 SHALL 回退为与现状一致的纯数字，同时数字、颜色、运动与淡出行为不变。post_attack 时序的效果 SHALL NOT 产生得分飘字——其得分贡献改由攻击后得分汇总气球的 token 承载，token 的来源图标取图规则与本条一致（见 post-attack-score-balloon 规格）。

#### Scenario: buff 加分显示其图标

- **WHEN** 一个已注册 buff 在其执行窗口内弹出得分数字（post_attack 时序除外）
- **THEN** 该数字前方显示该 buff 元数据配置的图标，图标与数字整体一同运动与淡出

#### Scenario: debuff 减分显示其图标

- **WHEN** 一个已注册 debuff 在其执行窗口内弹出负向得分数字（post_attack 时序除外）
- **THEN** 该数字前方显示该 debuff 元数据配置的图标

#### Scenario: 效果无可用图标

- **WHEN** 某效果的元数据中不包含任何图标路径字段
- **THEN** 该效果的飘字不显示图标，数字直接弹出且布局不产生额外空隙

#### Scenario: post_attack 贡献不产生飘字

- **WHEN** 某 post_attack 效果申报得分贡献
- **THEN** 英雄位置不弹出得分飘字，该贡献由带其图标的 token 呈现

### Requirement: 非 buff 来源飘字保持无图标

不在任何 buff/debuff 执行窗口内产生的飘字（击杀播报、技能得分、升级提示等）SHALL 保持现状纯数字，不显示图标，且其外观与 unmodified 行为一致。攻击得分不再产生独立飘字，SHALL 由攻击后得分汇总气球的种子数字承载（见 post-attack-score-balloon 规格）。

#### Scenario: 击杀播报不受影响

- **WHEN** BOSS 或精英史莱姆被击杀时弹出播报文字
- **THEN** 该飘字不显示图标

#### Scenario: 攻击得分不受影响

- **WHEN** 玩家攻击结算产生骰型得分，由攻击后得分汇总气球的种子数字显示
- **THEN** 种子数字不显示任何来源图标（非 buff 窗口来源保持纯数字），也不再弹出独立的攻击得分飘字
