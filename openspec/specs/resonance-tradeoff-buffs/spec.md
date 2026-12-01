## ADDED Requirements

### Requirement: 色彩预言BUFF (color_predictor)
系统SHALL提供 color_predictor 作为 pre_enemy_turn_buff，ALWAYS生命周期，价�?，resonance家族。每回合随机祝福1种颜色，该颜色史莱姆被攻击时额外+20%得分。BUFF图标背景色SHALL动态变成本回合预言的颜色�?
#### Scenario: 单色祝福生效
- **WHEN** color_predictor 激活且祝福色为绿色，攻击范围内有绿色史莱姆
- **THEN** 该攻击得分额�?20%

#### Scenario: 非祝福色不加�?- **WHEN** color_predictor 激活且祝福色为绿色，攻击范围内无绿色史莱姆
- **THEN** 该攻击得分无额外加成

#### Scenario: 祝福色每回合变化
- **WHEN** color_predictor 激活，�?回合祝福绿色，第2回合祝福红色
- **THEN** �?回合绿色+20%，第2回合红色+20%，图标背景色随回合变�?
#### Scenario: 图标背景色动态变�?- **WHEN** color_predictor �?process_buff() 执行
- **THEN** buff_texture.self_modulate SHALL 设置为预言色对应的颜色值（�?#8BC34A, �?#FF7043, �?#42A5F5, �?#FFD700�?
### Requirement: 色彩献祭BUFF (chromatic_sacrifice)
系统SHALL提供 chromatic_sacrifice 作为 pre_enemy_turn_buff，ALWAYS生命周期，价�?，resonance家族。购买时随机选择1种颜色献祭，该颜色史莱姆攻击得分+40%，但该颜色史莱子的基础分值变�?。BUFF图标背景色SHALL固定为献祭色�?
#### Scenario: 献祭色加分且基础分归�?- **WHEN** chromatic_sacrifice 激活且献祭色为绿色，场上存在绿色史莱姆
- **THEN** 攻击绿色史莱姆时得分+40%，但绿色史莱子的点数基础分值为0

#### Scenario: 非献祭色不受影响
- **WHEN** chromatic_sacrifice 激活且献祭色为绿色，场上存在红色史莱姆
- **THEN** 红色史莱姆的点数基础分值和攻击倍率均不受影�?
#### Scenario: 图标背景色固定为献祭�?- **WHEN** chromatic_sacrifice �?set_buff() 执行，随机选择献祭色为蓝色
- **THEN** buff_texture.self_modulate SHALL 固定为蓝色对应�?#42A5F5)，不随回合变�?
#### Scenario: 与同色共鸣叠�?- **WHEN** chromatic_sacrifice 献祭绿色�?color_resonance 同时激活，攻击范围内全为绿色史莱姆
- **THEN** color_resonance �?30%�?chromatic_sacrifice �?40% SHALL 叠加生效

### Requirement: 色彩狂热BUFF (chromatic_frenzy)
系统SHALL提供 chromatic_frenzy 作为 pre_enemy_turn_buff，ALWAYS生命周期，价�?，resonance家族。场上≥3种颜色时攻击+15%，代价是每回合随�?个史莱姆变成随机不同颜色�?
#### Scenario: 多色加成生效
- **WHEN** chromatic_frenzy 激活且场上�?种颜�?- **THEN** 攻击得分额外+15%

#### Scenario: 少色无加�?- **WHEN** chromatic_frenzy 激活且场上<3种颜�?- **THEN** 攻击得分无额外加�?
#### Scenario: 每回合强制变�?- **WHEN** chromatic_frenzy 激活，场上存在多个史莱�?- **THEN** 每个 process_buff() 执行时，随机选择1个史莱姆，将其变为随机不同颜色（不影响点数）

#### Scenario: 变色不改变点�?- **WHEN** chromatic_frenzy �?�?点绿色史莱姆变为红色
- **THEN** 该史莱姆点数仍为3，仅颜色改变

#### Scenario: 场上�?色时仍变�?- **WHEN** chromatic_frenzy 激活且场上�?种颜�?- **THEN** 仍执行变色操作（随机�?个变为其他颜色），但攻击不获�?15%加成
