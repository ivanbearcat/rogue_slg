## ADDED Requirements

### Requirement: 色彩预言BUFF (color_predictor)
系统SHALL提供 color_predictor 作为 pre_enemy_turn_buff，ALWAYS生命周期，价格5，resonance家族。每回合随机祝福1种颜色，该颜色史莱姆被攻击时额外+20%得分。BUFF图标背景色SHALL动态变成本回合预言的颜色。

#### Scenario: 单色祝福生效
- **WHEN** color_predictor 激活且祝福色为绿色，攻击范围内有绿色史莱姆
- **THEN** 该攻击得分额外+20%

#### Scenario: 非祝福色不加分
- **WHEN** color_predictor 激活且祝福色为绿色，攻击范围内无绿色史莱姆
- **THEN** 该攻击得分无额外加成

#### Scenario: 祝福色每回合变化
- **WHEN** color_predictor 激活，第1回合祝福绿色，第2回合祝福红色
- **THEN** 第1回合绿色+20%，第2回合红色+20%，图标背景色随回合变化

#### Scenario: 图标背景色动态变化
- **WHEN** color_predictor 的 process_buff() 执行
- **THEN** buff_texture.self_modulate SHALL 设置为预言色对应的颜色值（绿=#8BC34A, 红=#FF7043, 蓝=#42A5F5, 黄=#FFD700）

### Requirement: 色彩献祭BUFF (chromatic_sacrifice)
系统SHALL提供 chromatic_sacrifice 作为 pre_enemy_turn_buff，ALWAYS生命周期，价格7，resonance家族。购买时随机选择1种颜色献祭，该颜色史莱姆攻击得分+40%，但该颜色史莱子的基础分值变为0。BUFF图标背景色SHALL固定为献祭色。

#### Scenario: 献祭色加分且基础分归零
- **WHEN** chromatic_sacrifice 激活且献祭色为绿色，场上存在绿色史莱姆
- **THEN** 攻击绿色史莱姆时得分+40%，但绿色史莱子的点数基础分值为0

#### Scenario: 非献祭色不受影响
- **WHEN** chromatic_sacrifice 激活且献祭色为绿色，场上存在红色史莱姆
- **THEN** 红色史莱姆的点数基础分值和攻击倍率均不受影响

#### Scenario: 图标背景色固定为献祭色
- **WHEN** chromatic_sacrifice 的 set_buff() 执行，随机选择献祭色为蓝色
- **THEN** buff_texture.self_modulate SHALL 固定为蓝色对应值(#42A5F5)，不随回合变化

#### Scenario: 与同色共鸣叠加
- **WHEN** chromatic_sacrifice 献祭绿色且 color_resonance 同时激活，攻击范围内全为绿色史莱姆
- **THEN** color_resonance 的+30%和 chromatic_sacrifice 的+40% SHALL 叠加生效

### Requirement: 共鸣回声BUFF (resonance_echo)
系统SHALL提供 resonance_echo 作为 pre_enemy_turn_buff，ALWAYS生命周期，价格5，resonance家族。回合结束时检查场上颜色数：≥3种颜色获得3金币，≤1种颜色失去2金币（金币下限0）。

#### Scenario: 多色奖励
- **WHEN** resonance_echo 激活且场上存在3种或4种颜色的史莱姆
- **THEN** 回合结束时 Current.coin += 3

#### Scenario: 少色惩罚
- **WHEN** resonance_echo 激活且场上仅存在1种颜色的史莱姆
- **THEN** 回合结束时 Current.coin -= 2（不低于0）

#### Scenario: 中间状态无效果
- **WHEN** resonance_echo 激活且场上存在2种颜色的史莱姆
- **THEN** 回合结束时金币不变

#### Scenario: 金币不会变负
- **WHEN** resonance_echo 激活且场上≤1种颜色，当前金币为1
- **THEN** 回合结束时金币变为0，而非-1

### Requirement: 色彩狂热BUFF (chromatic_frenzy)
系统SHALL提供 chromatic_frenzy 作为 pre_enemy_turn_buff，ALWAYS生命周期，价格7，resonance家族。场上≥3种颜色时攻击+15%，代价是每回合随机1个史莱姆变成随机不同颜色。

#### Scenario: 多色加成生效
- **WHEN** chromatic_frenzy 激活且场上≥3种颜色
- **THEN** 攻击得分额外+15%

#### Scenario: 少色无加成
- **WHEN** chromatic_frenzy 激活且场上<3种颜色
- **THEN** 攻击得分无额外加成

#### Scenario: 每回合强制变色
- **WHEN** chromatic_frenzy 激活，场上存在多个史莱姆
- **THEN** 每个 process_buff() 执行时，随机选择1个史莱姆，将其变为随机不同颜色（不影响点数）

#### Scenario: 变色不改变点数
- **WHEN** chromatic_frenzy 使1个3点绿色史莱姆变为红色
- **THEN** 该史莱姆点数仍为3，仅颜色改变

#### Scenario: 场上仅1色时仍变色
- **WHEN** chromatic_frenzy 激活且场上仅1种颜色
- **THEN** 仍执行变色操作（随机选1个变为其他颜色），但攻击不获得+15%加成
