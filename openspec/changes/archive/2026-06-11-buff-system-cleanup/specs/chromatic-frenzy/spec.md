## MODIFIED Requirements

### Requirement: 色彩狂热(chromatic_frenzy)效果
色彩狂热buff SHALL 在pre_attack时序触发，提供基于颜色数量的双向条件加成：≥3色时+20%攻击倍率，≤1色时-10%攻击倍率。去掉原来的每回合随机变色1个史莱姆的副作用。

#### Scenario: 3色以上加成
- **WHEN** 场上史莱姆颜色种类≥3，拥有chromatic_frenzy
- **THEN** 攻击倍率 += 20%

#### Scenario: 1色以下减益
- **WHEN** 场上史莱姆颜色种类≤1，拥有chromatic_frenzy
- **THEN** 攻击倍率 += -10%（即-10%）

#### Scenario: 2色无效果
- **WHEN** 场上史莱姆颜色种类=2，拥有chromatic_frenzy
- **THEN** 无加成无减益

#### Scenario: 不触发变色副作用
- **WHEN** 拥有chromatic_frenzy，每回合结束
- **THEN** SHALL NOT改变任何史莱姆的颜色
