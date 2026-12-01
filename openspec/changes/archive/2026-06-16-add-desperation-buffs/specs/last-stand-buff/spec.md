## ADDED Requirements

### Requirement: 背水一战落后时得分增幅
背水一战buff SHALL在每次攻击后（post_attack时序）检测当前分数与目标分数的关系：若当前分数低于目标分数的50%，则本次攻击得分额外+40%；若不满足条件则无增益。

#### Scenario: 分数低于目标50%时触发
- **WHEN** 攻击后当前分数 < 目标分数 × 50%
- **THEN** 本次攻击得分额外+40%

#### Scenario: 分数达到目标50%时不触发
- **WHEN** 攻击后当前分数 ≥ 目标分数 × 50%
- **THEN** 不施加得分增幅

### Requirement: 背水一战空攻惩罚
背水一战buff SHALL在每次攻击后检测本次攻击得分：若得分为0（空攻），则玩家HP减1。

#### Scenario: 攻击得分为零时扣血
- **WHEN** 攻击后本次攻击得分为0
- **THEN** 玩家HP减1

#### Scenario: 攻击得分大于零时不扣血
- **WHEN** 攻击后本次攻击得分>0
- **THEN** 玩家HP不变

#### Scenario: 空攻扣血与增幅独立判定
- **WHEN** 攻击得分为0且分数低于目标50%
- **THEN** 无得分增幅（因为得分为0，+40%仍为0），且HP减1

### Requirement: 背水一战注册到desperation族系
背水一战SHALL注册为desperation族系buff，其family字段为"desperation"，计入绝境霸主激活的族系计数。

#### Scenario: 计入霸主激活计数
- **WHEN** 玩家已拥有3个desperation族系buff并购买背水一战
- **THEN** desperation族系计数为4，绝境霸主激活

### Requirement: 背水一战配置数据
背水一战SHALL在config/buff.json中配置以下字段：buff_id为"last_stand"，buff_name为"背水一战"，buff_type为"post_attack_buff"，buff_price为9，family为"desperation"，tags包含"on_attack"、"hp"、"threshold"、"aggression"、"epic"。

#### Scenario: buff.json配置完整
- **WHEN** 加载config/buff.json
- **THEN** 存在buff_id为"last_stand"的条目且所有字段符合规范

### Requirement: 背水一战生命周期为STAGE
背水一战SHALL以STAGE生命周期注册到buff管线，在单关内持续生效，过关时随clear_stage_buff清理。

#### Scenario: 过关清理
- **WHEN** 过关触发clear_stage_buff事件
- **THEN** 背水一战从管线中移除，下一关不再生效
