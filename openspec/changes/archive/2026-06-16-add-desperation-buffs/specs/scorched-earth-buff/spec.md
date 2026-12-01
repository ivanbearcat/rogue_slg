## ADDED Requirements

### Requirement: 破釜沉舟回合开始扣血增益
破釜沉舟buff SHALL在每回合开始时（pre_hero_turn时序）检测玩家HP：若HP>2则扣1HP，并为本回合攻击得分施加+35%增幅；若HP≤2则不扣血也不施加增益。

#### Scenario: HP大于2时触发扣血增益
- **WHEN** 回合开始时玩家HP>2
- **THEN** 玩家HP减1，本回合所有攻击得分额外+35%

#### Scenario: HP等于2时不触发
- **WHEN** 回合开始时玩家HP=2
- **THEN** 不扣血，不施加得分增幅

#### Scenario: HP等于1时不触发
- **WHEN** 回合开始时玩家HP=1
- **THEN** 不扣血，不施加得分增幅

#### Scenario: 与危机之力联动
- **WHEN** 破釜沉舟将HP从3扣到2
- **THEN** HP≤2条件满足，危机之力可同回合触发+50%得分

### Requirement: 破釜沉舟注册到desperation族系
破釜沉舟SHALL注册为desperation族系buff，其family字段为"desperation"，计入绝境霸主激活的族系计数。

#### Scenario: 计入霸主激活计数
- **WHEN** 玩家已拥有3个desperation族系buff并购买破釜沉舟
- **THEN** desperation族系计数为4，绝境霸主激活

### Requirement: 破釜沉舟配置数据
破釜沉舟SHALL在config/buff.json中配置以下字段：buff_id为"scorched_earth"，buff_name为"破釜沉舟"，buff_type为"pre_hero_turn_buff"，buff_price为7，family为"desperation"，tags包含"on_spawn"、"hp"、"ramping"、"aggression"、"rare"。

#### Scenario: buff.json配置完整
- **WHEN** 加载config/buff.json
- **THEN** 存在buff_id为"scorched_earth"的条目且所有字段符合规范

### Requirement: 破釜沉舟生命周期为STAGE
破釜沉舟SHALL以STAGE生命周期注册到buff管线，在单关内持续生效，过关时随clear_stage_buff清理。

#### Scenario: 过关清理
- **WHEN** 过关触发clear_stage_buff事件
- **THEN** 破釜沉舟从管线中移除，下一关不再生效
