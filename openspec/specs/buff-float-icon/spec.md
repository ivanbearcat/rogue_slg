# Buff Float Icon

## Purpose

让 buff/debuff 效果引起的得分飘字在数字前显示来源效果的图标，使多个效果同时触发时玩家能分辨每段数字的归属；非效果来源的得分飘字保持原样纯数字。

## Requirements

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

### Requirement: 图标来源与回退顺序

飘字图标 SHALL 以效果元数据中的 buff 图标字段（buff_icon）为首选来源；该字段缺失或为空时，SHALL 回退读取 debuff 图标字段（debuff_icon）；两字段均无有效值时视为无图标。占位图标路径（如 `res://icon.svg`）按普通路径照常使用，不做特殊过滤。

#### Scenario: 霸主占位图标照常使用

- **WHEN** 某霸主类 buff 的图标字段为 `res://icon.svg` 占位路径
- **THEN** 其飘字照常加载并显示该占位图标，不因路径内容做特殊处理

### Requirement: 非 buff 来源飘字保持无图标

不在任何 buff/debuff 执行窗口内产生的飘字（击杀播报、技能得分、升级提示等）SHALL 保持现状纯数字，不显示图标，且其外观与 unmodified 行为一致。攻击得分不再产生独立飘字，SHALL 由攻击后得分汇总气球的种子数字承载（见 post-attack-score-balloon 规格）。

#### Scenario: 击杀播报不受影响

- **WHEN** BOSS 或精英史莱姆被击杀时弹出播报文字
- **THEN** 该飘字不显示图标

#### Scenario: 攻击得分不受影响

- **WHEN** 玩家攻击结算产生骰型得分，由攻击后得分汇总气球的种子数字显示
- **THEN** 种子数字不显示任何来源图标（非 buff 窗口来源保持纯数字），也不再弹出独立的攻击得分飘字

### Requirement: 执行窗口内归属正确

飘字归属 SHALL 以"效果执行窗口"为判定标准：窗口开始后产生的飘字（包括效果内部延迟、等待之后弹出的）SHALL 归属于当前执行的效果并带其图标；窗口结束后的飘字 SHALL 不再带该效果图标。相邻两个效果先后执行时，各自窗口内的飘字 SHALL 各自携带正确图标，不得串用。

#### Scenario: 延迟弹出的飘字仍归属本 buff

- **WHEN** 一个 buff 在其执行过程中等待一段时间后再弹出得分数字
- **THEN** 该飘字仍带有该 buff 的图标

#### Scenario: 相邻效果不串图标

- **WHEN** 效果 A 执行完毕后效果 B 开始执行并弹出得分数字
- **THEN** 该飘字带效果 B 的图标而非效果 A 的图标

### Requirement: 图标呈现规格

图标 SHALL 与飘字数字同高，位于数字左侧并排，不与数字或相邻子节点重叠；有图标时飘字的叠放层级 SHALL 与数字保持一致，确保展示于游戏场景元素之上。图标存在与否 SHALL 不改变飘字的运动轨迹、淡出与生命周期。

#### Scenario: 图标与数字并排同高

- **WHEN** 一个带图标的飘字弹出
- **THEN** 图标高度与数字文字高度一致，图标整体位于数字左侧，二者不重叠

#### Scenario: 无图标时布局与现状一致

- **WHEN** 一个无图标的飘字弹出
- **THEN** 其布局与变更前的纯数字飘字一致，不产生额外偏移
