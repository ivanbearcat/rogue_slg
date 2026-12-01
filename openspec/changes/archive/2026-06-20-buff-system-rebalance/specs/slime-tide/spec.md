## MODIFIED Requirements

### Requirement: slime_tide效果修改
slime_tide buff SHALL 将效果从"生命上限+1并恢复1HP，每回合多生成1个史莱姆"改为"生命>50%时，下回合多生成1个史莱姆"。

#### Scenario: HP大于50%时触发
- **WHEN** slime_tide的process_buff执行且Current.player_hp > Current.max_hp * 0.5
- **THEN** Current.slime_tide_pending增加1

#### Scenario: HP不大于50%时不触发
- **WHEN** slime_tide的process_buff执行且Current.player_hp <= Current.max_hp * 0.5
- **THEN** Current.slime_tide_pending不变

#### Scenario: set_buff不再增加生命上限
- **WHEN** slime_tide的set_buff执行
- **THEN** 不修改Current.max_hp和Current.player_hp，仅创建UI

#### Scenario: slime_tide标记消耗
- **WHEN** 史莱姆生成流程执行且Current.slime_tide_pending > 0
- **THEN** 额外生成对应数量的史莱姆，Current.slime_tide_pending重置为0

## REMOVED Requirements

### Requirement: slime_tide原生命上限+1效果
**Reason**: 效果从无条件增益改为条件型生成史莱姆
**Migration**: slime_tide不再提供生命上限加成，仅提供条件型史莱姆生成
