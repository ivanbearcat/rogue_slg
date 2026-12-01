## MODIFIED Requirements

### Requirement: 色彩狂热(chromatic_frenzy)效果


色彩狂热 buff SHALL �?post_attack 时序触发，基�?*攻击范围�?*（`Current.skill_attack_range`）的史莱姆颜色数量提供双向条件加成：�? 色时 +30% 攻击倍率，≤1 色时 -5% 攻击倍率。SHALL NOT 改变任何史莱姆的颜色（无变色副作用）。颜色判�?SHALL 仅遍�?`enemy_grid_index` 存在�?`Current.skill_attack_range` 中的史莱姆�?


#### Scenario: 3 色以上加�?- **WHEN** 攻击范围内史莱姆颜色种类 �?3，拥�?chromatic_frenzy，`Current.once_total_score` �?100


- **THEN** 攻击倍率 SHALL 增加 30%，即�?`int(100 × 0.30) = 30` �?`Current.total_score`





#### Scenario: 1 色以下减�?- **WHEN** 攻击范围内史莱姆颜色种类 �?1，拥�?chromatic_frenzy，`Current.once_total_score` �?100


- **THEN** 攻击倍率 SHALL 减少 5%，即�?`int(100 × -0.05) = -5` �?`Current.total_score`（飘字显示为红色负数�?


#### Scenario: 2 色无效果


- **WHEN** 攻击范围内史莱姆颜色种类 = 2，拥�?chromatic_frenzy


- **THEN** SHALL 无加成无减益，`Current.total_score` 不变





#### Scenario: 攻击范围外颜色不计入


- **WHEN** 攻击范围内有 2 色史莱姆，攻击范围外有第 3 色史莱姆


- **THEN** 颜色判定 SHALL 仅计攻击范围内，颜色数为 2，SHALL NOT 触发加成或减�?


#### Scenario: 不触发变色副作用


- **WHEN** 拥有 chromatic_frenzy，每�?`process_buff()` 执行


- **THEN** SHALL NOT 改变任何史莱姆的颜色
