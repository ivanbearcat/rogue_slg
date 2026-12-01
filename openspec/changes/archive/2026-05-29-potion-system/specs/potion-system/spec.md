## ADDED Requirements

### Requirement: 血瓶获取机制

系统 SHALL 在每回合攻击结算后，将本回合得分累加到阈值条累计值中。当累计值达到当前有效阈值时，玩家获得1个血瓶（potion_count+1，不超过potion_max），阈值上涨+15。默认情况下累计值清零（溢出分数丢弃）。血瓶跨关保留。

#### Scenario: 达到阈值获得血瓶
- **WHEN** 本回合得分使累计值≥当前有效阈值，且potion_count < potion_max
- **THEN** potion_count += 1，阈值+15，累计值清零（溢出丢弃）

#### Scenario: 未达到阈值不获得
- **WHEN** 本回合得分使累计值仍<当前有效阈值
- **THEN** 不获得血瓶，累计值保留继续累积

#### Scenario: 连续获得血瓶
- **WHEN** 单回合得分使累计值同时跨越2个阈值（如累计从10→70，阈值35，获得后阈值变50，70≥50再获得1次）
- **THEN** 连续获得2个血瓶，阈值连续+15两次变为65，累计值清零

#### Scenario: 血瓶已满时储备触发
- **WHEN** potion_count >= potion_max，且累计值≥当前有效阈值
- **THEN** 不获得血瓶，不消耗累计值，累计值保留（储备在阈值以上）

#### Scenario: 用掉血瓶后自然触发
- **WHEN** 血瓶已满时储备了累计值，玩家使用1个血瓶后potion_count < potion_max，且累计值仍≥有效阈值
- **THEN** 下次_apply_score_heal检查时获得1个血瓶

#### Scenario: 开局赠送血瓶
- **WHEN** 新游戏开始
- **THEN** potion_count = 1

### Requirement: 血瓶存储上限

系统 SHALL 限制血瓶存储上限（potion_max），默认值为3。potion_count不得超过potion_max。buff可以增加potion_max。

#### Scenario: 默认上限3
- **WHEN** 游戏开始
- **THEN** potion_max = 3

#### Scenario: 血瓶达到上限不再获得
- **WHEN** potion_count = potion_max = 3，累计值达到阈值
- **THEN** 不获得血瓶（储备触发行为）

### Requirement: 血瓶使用

系统 SHALL 提供血瓶使用按钮（位于原重投按钮位置），按一次使用1个血瓶，恢复1HP。满血时不可使用。vitality霸主增幅时恢复2HP。

#### Scenario: 使用血瓶回血
- **WHEN** potion_count > 0 且 player_hp < max_hp
- **THEN** potion_count -= 1，player_hp += 1

#### Scenario: 满血不可使用
- **WHEN** player_hp >= max_hp
- **THEN** 血瓶按钮不可用，点击无效

#### Scenario: 无血瓶不可使用
- **WHEN** potion_count = 0
- **THEN** 血瓶按钮不可用

#### Scenario: 霸主增幅血瓶回血
- **WHEN** 使用血瓶且vitality系已激活buff≥4个（霸主已注册）
- **THEN** 恢复HP = ceil(1 × 1.5) = 2HP

#### Scenario: 可反复使用
- **WHEN** potion_count = 3 且 player_hp < max_hp - 3
- **THEN** 玩家可以连续按3次，每次消耗1瓶恢复1HP

### Requirement: 阈值全局累计

系统 SHALL 将阈值设为全局累计，不再每关重置。初始阈值为35，每次获得血瓶后阈值+15。

#### Scenario: 初始阈值
- **WHEN** 新游戏开始
- **THEN** 阈值 = 35

#### Scenario: 阈值跨关保留
- **WHEN** 关卡2结束时阈值为65
- **THEN** 进入关卡3时阈值仍为65

#### Scenario: 获得血瓶后阈值增长
- **WHEN** 阈值35时获得1个血瓶
- **THEN** 阈值变为50

### Requirement: 血瓶进度显示

系统 SHALL 在回合结算区域显示当前阈值条累计值和有效阈值，以及血瓶数量/上限。

#### Scenario: 进度显示
- **WHEN** 累计值15，有效阈值35，血瓶1/3
- **THEN** 显示"回血: 15/35"和血瓶"1/3"

### Requirement: 商店购买血瓶

系统 SHALL 将商店HP瓶购买改为+1血瓶（存入库存），花费3金币。原效果为+2HP直接回血。

#### Scenario: 购买血瓶
- **WHEN** 玩家花费3金币点击HP瓶购买按钮
- **THEN** potion_count += 1（不超过potion_max），total_coins -= 3

#### Scenario: 血瓶已满不可购买
- **WHEN** potion_count >= potion_max
- **THEN** HP瓶购买按钮不可用（或购买后血瓶丢弃）

### Requirement: 战意高昂溢出保留

战意高昂buff SHALL 在获得血瓶时，将溢出分数保留到新的阈值条中（accumulated -= effective_threshold），而非清零。

#### Scenario: 有battle_fury时溢出保留
- **WHEN** 阈值35，累计值52，拥有battle_fury
- **THEN** 获得1血瓶，阈值变为50，累计值 = 52 - 35 = 17

#### Scenario: 无battle_fury时溢出丢弃
- **WHEN** 阈值35，累计值52，无battle_fury
- **THEN** 获得1血瓶，阈值变为50，累计值 = 0

### Requirement: 删除免费重投按钮

系统 SHALL 删除免费重投按钮，替换为血瓶使用按钮。reroll类金币技能（reroll_all/reroll_dice/reroll_color）保留不变。

#### Scenario: 重投按钮不存在
- **WHEN** 进入游戏
- **THEN** 原重投按钮位置显示为血瓶按钮

#### Scenario: 金币技能reroll仍可用
- **WHEN** 玩家购买reroll类金币技能
- **THEN** 该技能仍可通过技能栏使用
