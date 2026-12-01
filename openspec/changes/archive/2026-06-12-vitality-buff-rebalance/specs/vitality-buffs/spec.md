## MODIFIED Requirements

### Requirement: 生机霸主(vitality_overlord)
生机霸主 SHALL 在vitality系已激活buff≥4个时激活。激活后，每次过关结算时：若player_hp < max_hp，则player_hp += 1；若player_hp == max_hp（满血），则max_hp += 1。不再提供回血×1.5增幅或回血时max_hp+2效果。

#### Scenario: 过关时残血回1HP
- **WHEN** vitality系≥4个buff已激活，过关时player_hp=3，max_hp=5
- **THEN** player_hp=4，max_hp=5

#### Scenario: 过关时满血max_hp+1
- **WHEN** vitality系≥4个buff已激活，过关时player_hp=5，max_hp=5
- **THEN** max_hp=6，player_hp=6（仍满血）

#### Scenario: 霸主未激活不过关回血
- **WHEN** vitality系已激活buff<4个，过关时player_hp=3，max_hp=5
- **THEN** 不回血，player_hp=3，max_hp=5

#### Scenario: 霸主不增幅血瓶使用
- **WHEN** vitality系≥4个buff已激活，使用血瓶
- **THEN** 恢复1HP（不再×1.5增幅）

#### Scenario: 霸主不增幅以战养战
- **WHEN** vitality系≥4个buff已激活，以战养战过关回血
- **THEN** 以战养战回血量不变，霸主不额外增幅

### Requirement: 逆境翻盘(comeback_king)
逆境翻盘buff SHALL 在使用血瓶时，若player_hp == 1，则血瓶恢复量+1（即恢复2HP而非1HP）。若player_hp > 1，则正常恢复1HP。不再提供超防御值史莱姆每只阈值-3的效果。

#### Scenario: HP=1时血瓶+2HP
- **WHEN** player_hp=1，使用血瓶，拥有comeback_king
- **THEN** player_hp=3（恢复2HP）

#### Scenario: HP=2时血瓶+1HP
- **WHEN** player_hp=2，使用血瓶，拥有comeback_king
- **THEN** player_hp=3（正常恢复1HP）

#### Scenario: HP=1无逆境翻盘时血瓶+1HP
- **WHEN** player_hp=1，使用血瓶，无comeback_king
- **THEN** player_hp=2（正常恢复1HP）

#### Scenario: 逆境翻盘不影响阈值计算
- **WHEN** 拥有comeback_king，场上6只史莱姆(def=2)
- **THEN** 阈值不降低（删除旧的超防御值阈值-3效果）

### Requirement: 以战养战(sustain)
以战养战buff SHALL 在过关时，根据场上剩余史莱姆数量，回血量=floor(残余史莱姆数/3)HP。不再按每只史莱姆回1HP的线性公式。

#### Scenario: 3只残余史莱姆回1HP
- **WHEN** 过关时场上剩余3只史莱姆，拥有sustain
- **THEN** 回血 = floor(3/3) = 1HP

#### Scenario: 4只残余史莱姆回1HP
- **WHEN** 过关时场上剩余4只史莱姆，拥有sustain
- **THEN** 回血 = floor(4/3) = 1HP

#### Scenario: 6只残余史莱姆回2HP
- **WHEN** 过关时场上剩余6只史莱姆，拥有sustain
- **THEN** 回血 = floor(6/3) = 2HP

#### Scenario: 7只残余史莱姆回2HP
- **WHEN** 过关时场上剩余7只史莱姆，拥有sustain
- **THEN** 回血 = floor(7/3) = 2HP

#### Scenario: 9只残余史莱姆回3HP
- **WHEN** 过关时场上剩余9只史莱姆，拥有sustain
- **THEN** 回血 = floor(9/3) = 3HP

#### Scenario: 2只残余史莱姆回0HP
- **WHEN** 过关时场上剩余2只史莱姆，拥有sustain
- **THEN** 回血 = floor(2/3) = 0HP

#### Scenario: 0只残余史莱姆回0HP
- **WHEN** 过关时场上剩余0只史莱姆，拥有sustain
- **THEN** 回血 = 0HP

## REMOVED Requirements

### Requirement: 生机霸主回血时max_hp+2
**Reason**: 替换为过关时hp+1/满血时max_hp+1，避免无限成长失控。
**Migration**: 新效果在_check_stage_clear()中实现，删除所有"回血时max_hp+2"逻辑。

### Requirement: 生机霸主回血×1.5增幅
**Reason**: 霸主效果完全替换为过关回血+满血成长，不再有增幅概念。
**Migration**: 删除所有"霸主×1.5增幅"相关逻辑和spec引用。

### Requirement: 逆境翻盘超防御值史莱姆阈值-3
**Reason**: 替换为HP=1时血瓶恢复量+1，更符合"逆境翻盘"的应急语义。
**Migration**: 删除_apply_score_heal()中逆境翻盘的阈值降低逻辑。
