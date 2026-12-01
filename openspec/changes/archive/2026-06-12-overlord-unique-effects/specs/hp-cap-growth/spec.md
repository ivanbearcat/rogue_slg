## ADDED Requirements

### Requirement: HP cap growth on heal event
当生机霸主(vitality_overlord)激活时，每次回血事件 SHALL 将最大生命值+2。

#### Scenario: HP cap growth on first heal
- **WHEN** 生机系≥4 buff已注册，当前最大HP=3，发生1次回血事件
- **THEN** 最大HP变为5

#### Scenario: HP cap growth accumulates
- **WHEN** 生机系≥4 buff已注册，当前最大HP=7，发生1次回血事件
- **THEN** 最大HP变为9

#### Scenario: HP cap no growth when overlord not active
- **WHEN** 生机系已注册buff数量<4，发生1次回血事件
- **THEN** 最大HP不变

### Requirement: Vitality overlord removes heal ×1.5
生机领主激活后 SHALL NOT 施加回血×1.5效果。旧版game_manager中检查`get_family_count("vitality") >= 4`并使回血×1.5的逻辑 SHALL 被移除。

#### Scenario: No heal ×1.5 when vitality overlord active
- **WHEN** 生机系≥4 buff已注册，发生1次回血事件(基础回血=1)
- **THEN** 实际回血=1(无×1.5增幅)，但最大HP+2

### Requirement: HP cap growth in game_manager heal flow
game_manager的回血流程 SHALL 在回血事件中检查vitality领主是否激活，若激活则在回血后执行`hero_max_hp += 2`。

#### Scenario: HP cap growth integrated in heal flow
- **WHEN** game_manager._apply_score_heal()执行回血，且vitality领主激活
- **THEN** 回血正常执行(无×1.5)，然后hero_max_hp += 2
