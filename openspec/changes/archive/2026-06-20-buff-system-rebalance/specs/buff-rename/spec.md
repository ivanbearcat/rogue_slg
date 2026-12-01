## MODIFIED Requirements

### Requirement: slime_kill_empower重命名为kill_score_empower
slime_kill_empower SHALL 重命名为kill_score_empower，中文名从"击杀史莱姆倍率+1%"改为"击杀增幅"，效果不变。

#### Scenario: buff.json中ID更新
- **WHEN** 读取buff.json配置
- **THEN** 不存在buff_id为"slime_kill_empower"的条目，存在buff_id为"kill_score_empower"的条目，buff_name为"击杀增幅"，buff_res为"res://scripts/buff/kill_score_empower_buff.gd"

#### Scenario: 脚本文件重命名
- **WHEN** 检查scripts/buff/目录
- **THEN** 不存在slime_kill_empower_buff.gd，存在kill_score_empower_buff.gd，逻辑与原脚本一致

### Requirement: drop_bonus重命名为drop_base_boost
drop_bonus SHALL 重命名为drop_base_boost，中文名从"掉落奖励"改为"掉落强化"，效果不变。

#### Scenario: buff.json中ID更新
- **WHEN** 读取buff.json配置
- **THEN** 不存在buff_id为"drop_bonus"的条目，存在buff_id为"drop_base_boost"的条目，buff_name为"掉落强化"，buff_res为"res://scripts/buff/drop_base_boost_buff.gd"

#### Scenario: 脚本文件重命名
- **WHEN** 检查scripts/buff/目录
- **THEN** 不存在drop_bonus_buff.gd，存在drop_base_boost_buff.gd，逻辑与原脚本一致

### Requirement: kill_base_score_up重命名为kill_base_boost
kill_base_score_up SHALL 重命名为kill_base_boost，中文名从"击杀基础分提升"改为"击杀强化"，效果不变。

#### Scenario: buff.json中ID更新
- **WHEN** 读取buff.json配置
- **THEN** 不存在buff_id为"kill_base_score_up"的条目，存在buff_id为"kill_base_boost"的条目，buff_name为"击杀强化"，buff_res为"res://scripts/buff/kill_base_boost_buff.gd"

#### Scenario: 脚本文件重命名
- **WHEN** 检查scripts/buff/目录
- **THEN** 不存在kill_base_score_up_buff.gd，存在kill_base_boost_buff.gd，逻辑与原脚本一致

## REMOVED Requirements

### Requirement: 旧ID引用
**Reason**: buff_id和脚本文件名重命名
**Migration**: 所有引用旧ID的代码需更新为新ID（buff_meta通过JSON动态加载，无硬编码引用风险）
