## ADDED Requirements

### Requirement: Debuff 池跨关卡不重复

系统 SHALL 维护一个 run 级别的已用 debuff 列表。随机抽取 debuff 时 MUST 从随机池中排除已用条目，确保整个 run 内每种随机池 debuff 最多出现一次。run 开始时 MUST 清空已用列表。

#### Scenario: 精英史莱姆首次随机抽取

- **WHEN** 第 3 关精英史莱姆生成，调用 `_spawn_elite_slime()` 中的 debuff 随机抽取
- **THEN** 系统从 `severity == "normal"` 的全量条目（展开后 25 种）中排除 `_used_debuff_ids`（初始为空），随机选 1 种
- **AND** 选中条目的 `debuff_id` MUST 追加到 `_used_debuff_ids`

#### Scenario: 后续关卡排除已用条目

- **WHEN** 第 7 关精英史莱姆生成，`_used_debuff_ids` 已含第 3 关抽中的 `debuff_id`
- **THEN** 系统 MUST 从候选池中排除该 `debuff_id`，从剩余条目中随机选 1 种
- **AND** 新选中条目的 `debuff_id` 追加到 `_used_debuff_ids`

#### Scenario: BOSS 随机诅咒排除已用条目

- **WHEN** 第 8 关 BOSS 生成，`boss_curse_count = 2`，`_used_debuff_ids` 已含前面关卡抽中的条目
- **THEN** 系统 MUST 从 `severity == "normal"` 池中排除已用条目后随机抽取 2 个不重复的 debuff
- **AND** 两个选中条目的 `debuff_id` 均 MUST 追加到 `_used_debuff_ids`

#### Scenario: BOSS 额外精英史莱姆也排除已用条目

- **WHEN** 第 12 关 BOSS 的 `boss_extra_elites = 2`，生成 2 只额外精英史莱姆
- **THEN** 每只精英的 debuff 随机抽取 MUST 从池中排除 `_used_debuff_ids`（含本关 BOSS 已抽中的）
- **AND** 每只选中条目的 `debuff_id` 追加到 `_used_debuff_ids`

#### Scenario: run 开始清空已用列表

- **WHEN** 新 run 开始（第 1 关初始化）
- **THEN** `_used_debuff_ids` MUST 被清空为空数组

#### Scenario: 候选池耗尽的安全处理

- **WHEN** `_used_debuff_ids` 已含全部 25 种随机池条目（理论边界，实际不会触发）
- **THEN** 随机抽取 MUST 返回空结果，调用方 MUST 跳过 debuff 施加，不崩溃

#### Scenario: 抽取逻辑统一封装

- **WHEN** 任何施加入口（普通关/精英/BOSS 随机部分）需要随机选 debuff
- **THEN** MUST 调用统一的 `_pick_random_debuff()` 辅助方法，该方法内部完成排除已用 + 随机选 1 + 追加已用
- **AND** 返回选中的 debuff 配置行（Dictionary），若池为空返回空 Dictionary
