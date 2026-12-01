## ADDED Requirements

### Requirement: attack_weaken 作为 BOSS 专属固定诅咒

`attack_weaken` debuff 的 `severity` MUST 从 `"normal"` 改为 `"boss"`，使其不参与随机池抽取。第 12 关 BOSS 的 `boss_fixed_curses` MUST 从 `["score_drain"]` 改为 `["attack_weaken"]`。

#### Scenario: attack_weaken 不参与随机抽取

- **WHEN** 精英史莱姆或 BOSS 的随机抽取逻辑构建候选池（`severity == "normal"`）
- **THEN** `attack_weaken` MUST NOT 出现在候选池中（因为其 `severity` 为 `"boss"`）

#### Scenario: 第 12 关 BOSS 固定施加 attack_weaken

- **WHEN** 第 12 关 BOSS 史莱姆生成，`boss_fixed_curses = ["attack_weaken"]`
- **THEN** 系统 MUST 施加 `attack_weaken`（每次攻击得分 -15%）
- **AND** 该施加不受"跨关卡不重复"规则约束（attack_weaken 不在随机池，不进 `_used_debuff_ids`）

#### Scenario: score_drain 回归随机池

- **WHEN** 第 12 关 BOSS 不再使用 `score_drain` 作为固定诅咒
- **THEN** `score_drain` MUST 保留 `severity == "normal"`，作为随机池的一员可被前面关卡随机抽中

### Requirement: BOSS 固定诅咒查找从全量数据中按 id 查找

`_spawn_boss_slime()` 中查找 `boss_fixed_curses` 指定 debuff 的逻辑 MUST 从全量 `debuff_json_data` 中按 `debuff_id` 查找，不再限于 `severity == "normal"` 的子集。

#### Scenario: 查找 severity=boss 的固定诅咒

- **WHEN** `_spawn_boss_slime()` 查找 `boss_fixed_curses` 中的 `"attack_weaken"`
- **THEN** 查找 MUST 遍历全量 `debuff_json_data`（不限于 `severity == "normal"`）
- **AND** MUST 能命中 `severity == "boss"` 的 `attack_weaken` 条目
- **AND** 命中后正常实例化并注册到 `BuffSystem`

#### Scenario: 固定诅咒仍排除 BOSS 随机抽取

- **WHEN** BOSS 先施加固定诅咒 `attack_weaken`，再从随机池抽取 `boss_curse_count` 个
- **THEN** 随机抽取的候选池 MUST 排除已施加的 `debuff_id`（`attack_weaken`）
- **AND** 由于 `attack_weaken` 的 `severity == "boss"`，它本就不在 `severity == "normal"` 随机池中，不会被重复抽中
