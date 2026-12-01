## ADDED Requirements

### Requirement: 屠戮盛宴(mass_kill_heal)效果
屠戮盛宴buff SHALL 在每次攻击结算后，检查本次攻击击杀的史莱姆数量。若击杀数>3，则恢复1HP（player_hp += 1，不超过max_hp）。

#### Scenario: 击杀超过3只回血
- **WHEN** 单次攻击击杀4只史莱姆，拥有mass_kill_heal
- **THEN** player_hp += 1（不超过max_hp）

#### Scenario: 击杀7只仍只回1HP
- **WHEN** 单次攻击击杀7只史莱姆，拥有mass_kill_heal
- **THEN** player_hp += 1（固定回1HP，不按击杀数缩放）

#### Scenario: 击杀3只不回血
- **WHEN** 单次攻击击杀3只史莱姆，拥有mass_kill_heal
- **THEN** 不回血（阈值>3，3不满足）

#### Scenario: 击杀2只不回血
- **WHEN** 单次攻击击杀2只史莱姆，拥有mass_kill_heal
- **THEN** 不回血

#### Scenario: 满血时不回血
- **WHEN** 单次攻击击杀5只史莱姆，拥有mass_kill_heal，但player_hp == max_hp
- **THEN** 不回血（已满血）

#### Scenario: 无mass_kill_heal时不回血
- **WHEN** 单次攻击击杀5只史莱姆，无mass_kill_heal
- **THEN** 不回血

### Requirement: 屠戮盛宴(mass_kill_heal)数据定义
mass_kill_heal SHALL 在buff.json中定义：buff_id为"mass_kill_heal"，buff_name为"屠戮盛宴"，family为"vitality"，buff_type为"post_attack_buff"，buff_price为5，rarity为common，tags包含["on_attack", "hp", "aggression"]。

#### Scenario: buff.json中mass_kill_heal条目正确
- **WHEN** game_manager加载buff.json
- **THEN** 存在buff_id="mass_kill_heal"的条目，family="vitality"，buff_price=5，buff_type="post_attack_buff"，rarity="common"

### Requirement: 屠戮盛宴与生机霸主交互
屠戮盛宴的回血SHALL NOT触发生机霸主的过关回血效果（两者触发时机不同：屠戮盛宴在攻击时，霸主在过关时）。

#### Scenario: 屠戮盛宴回血不触发霸主
- **WHEN** 拥戮盛宴触发回1HP，且vitality系≥4个buff已激活
- **THEN** 仅回1HP，不触发霸主过关效果（霸主仅在过关时触发）
