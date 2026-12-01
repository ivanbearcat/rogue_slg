## ADDED Requirements

### Requirement: 骰型击杀计数

系统 SHALL 在每次攻击结算时，统计被击杀且参与了骰型计分的史莱姆数量，存入 `Current.pattern_kill_sum`。

#### Scenario: 击杀的史莱姆参与了骰型
- **WHEN** 一个史莱姆在攻击范围内被击杀，且其 [color, point] 存在于 `Current.scored_dice_info` 中
- **THEN** `Current.pattern_kill_sum` 加 1

#### Scenario: 击杀的史莱姆未参与骰型（0分none）
- **WHEN** 一个史莱姆在攻击范围内被击杀，但其 [color, point] 不在 `Current.scored_dice_info` 中
- **THEN** `Current.pattern_kill_sum` 不增加

#### Scenario: 多个相同骰子的史莱姆组成骰型
- **WHEN** 3个 [red, 3] 的史莱姆被击杀，且 scored_dice_info 中包含3个 [red, 3]（3个都参与了对子骰型计分）
- **THEN** `Current.pattern_kill_sum` 为 3（3个都触发）

#### Scenario: 相同骰子数量超过骰型所需
- **WHEN** 3个 [red, 3] 的史莱姆被击杀，但 scored_dice_info 中只有2个 [red, 3]（只有2个参与骰型计分）
- **THEN** `Current.pattern_kill_sum` 为 2（第3个不触发，用消耗匹配保证数量准确）

#### Scenario: 精英/Boss史莱姆门槛通过且参与骰型
- **WHEN** 一个精英史莱姆门槛检查通过（被击杀），且其 [color, point] 在 scored_dice_info 中
- **THEN** `Current.pattern_kill_sum` 加 1

#### Scenario: 精英/Boss史莱姆门槛未通过
- **WHEN** 一个精英史莱姆门槛检查未通过（不被击杀）
- **THEN** 不进入击杀循环，不影响 `Current.pattern_kill_sum`

### Requirement: 击杀增幅使用骰型击杀计数

击杀增幅buff（kill_score_empower）MUST 使用 `pattern_kill_sum` 替代 `slime_die_sum` 作为触发次数。

#### Scenario: pattern_kill_sum > 0
- **WHEN** `Current.pattern_kill_sum` 为 N
- **THEN** 击杀增幅触发 N 次，每次随机1个骰型倍率+3%

#### Scenario: pattern_kill_sum == 0
- **WHEN** `Current.pattern_kill_sum` 为 0
- **THEN** 击杀增幅不触发任何效果

### Requirement: 击杀强化使用骰型击杀计数

击杀强化buff（kill_base_boost）MUST 使用 `pattern_kill_sum` 替代 `slime_die_sum` 作为触发次数。

#### Scenario: pattern_kill_sum > 0
- **WHEN** `Current.pattern_kill_sum` 为 N
- **THEN** 击杀强化触发 N 次，每次随机1个点数基础分+1

#### Scenario: pattern_kill_sum == 0
- **WHEN** `Current.pattern_kill_sum` 为 0
- **THEN** 击杀强化不触发任何效果

### Requirement: buff描述文本更新

buff.json 中击杀增幅和击杀强化的 `buff_tooltip` SHALL 反映新的触发条件。

#### Scenario: 描述文本准确性
- **WHEN** 查看击杀增幅的 tooltip
- **THEN** 显示"每击杀1个凑成骰型的史莱姆，随机骰型倍率+3%"
- **WHEN** 查看击杀强化的 tooltip
- **THEN** 显示"每击杀1个凑成骰型的史莱姆，随机1个点数基础分+1"

### Requirement: 不影响其他buff

其他使用 `Current.slime_die_sum` 的buff MUST NOT 受此变更影响。

#### Scenario: slime_die_sum 仍然可用
- **WHEN** 上述buff读取 `Current.slime_die_sum`
- **THEN** 仍返回本回合所有被击杀的史莱姆总数（含未凑骰型的）
