## MODIFIED Requirements

### Requirement: 血瓶使用

系统 SHALL 提供血瓶使用按钮，按一次使用1个血瓶。满血时不可使用。恢复量由逆境翻盘(comeback_king)决定：若player_hp == 1且拥有comeback_king，则恢复2HP；否则恢复1HP。生机霸主不再增幅血瓶使用。

#### Scenario: 使用血瓶回血(无逆境翻盘)
- **WHEN** potion_count > 0 且 player_hp < max_hp，无comeback_king
- **THEN** potion_count -= 1，player_hp += 1

#### Scenario: HP=1有逆境翻盘血瓶+2HP
- **WHEN** player_hp = 1，potion_count > 0，拥有comeback_king
- **THEN** potion_count -= 1，player_hp += 2

#### Scenario: HP=2有逆境翻盘血瓶+1HP
- **WHEN** player_hp = 2，potion_count > 0，拥有comeback_king
- **THEN** potion_count -= 1，player_hp += 1

#### Scenario: 满血不可使用
- **WHEN** player_hp >= max_hp
- **THEN** 血瓶按钮不可用，点击无效

#### Scenario: 无血瓶不可使用
- **WHEN** potion_count = 0
- **THEN** 血瓶按钮不可用

#### Scenario: 可反复使用
- **WHEN** potion_count = 3 且 player_hp < max_hp - 3
- **THEN** 玩家可以连续按3次，每次消耗1瓶恢复1HP

## REMOVED Requirements

### Requirement: 霸主增幅血瓶回血
**Reason**: 生机霸主效果完全替换为过关回血+满血成长，不再增幅血瓶使用。
**Migration**: 删除_on_potion_button_pressed()中霸主max_hp+2逻辑。血瓶恢复量由逆境翻盘决定。

### Requirement: 战意高昂溢出保留
**Reason**: 战意高昂(battle_fury)已在之前的buff-system-cleanup中合并为blood_fury。此处的溢出保留逻辑由blood-fury-buff spec覆盖。
**Migration**: 参见blood-fury-buff spec中的溢出保留(封顶)需求。
