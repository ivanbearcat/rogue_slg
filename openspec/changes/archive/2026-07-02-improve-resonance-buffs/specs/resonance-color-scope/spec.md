## ADDED Requirements

### Requirement: 共鸣系颜色判定范围统一为攻击范围
所有共鸣系 (family=resonance) 基于颜色的 buff SHALL 使用 `Current.skill_attack_range`（本次攻击覆盖的格子）作为颜色判定来源，SHALL NOT 使用 `Current.all_enemy_array`（全场）判定颜色。颜色判定 SHALL 遍历 `Current.all_enemy_array` 中 `enemy_grid_index` 存在于 `Current.skill_attack_range` 中的史莱姆，通过 `Tools.fetch_slime_scene` 获取场景名后映射为颜色。

#### Scenario: 仅攻击范围内的史莱姆参与颜色判定
- **WHEN** 场上有 3 个绿色史莱姆在攻击范围内，2 个红色史莱姆在攻击范围外，任一共鸣系颜色 buff 执行 `process_buff()`
- **THEN** 颜色判定 SHALL 只识别出 1 种颜色（绿色），攻击范围外的红色史莱姆 SHALL NOT 被计入

#### Scenario: 攻击范围为空时无颜色判定
- **WHEN** `Current.skill_attack_range` 为空数组，任一共鸣系颜色 buff 执行 `process_buff()`
- **THEN** 颜色数 SHALL 为 0，buff SHALL NOT 触发任何加成

### Requirement: color_resonance 触发需攻击范围内至少 2 个同色史莱姆
`color_resonance` buff SHALL 仅当攻击范围内存在 **≥2 个**史莱姆且全部为同一颜色时触发 +35% 倍率加成。当攻击范围内仅有 1 个史莱姆时，SHALL NOT 触发（单个不构成"共鸣"）。

#### Scenario: 2 个同色史莱姆触发
- **WHEN** 攻击范围内有 2 个绿色史莱姆，`Current.once_total_score` 为 100
- **THEN** `color_resonance` SHALL 加 `int(100 × 0.35) = 35` 到 `Current.total_score`

#### Scenario: 3 个同色史莱姆触发
- **WHEN** 攻击范围内有 3 个绿色史莱姆
- **THEN** `color_resonance` SHALL 触发 +35% 加成

#### Scenario: 单个史莱姆不触发
- **WHEN** 攻击范围内仅有 1 个黄色史莱姆
- **THEN** `color_resonance` SHALL NOT 修改 `Current.total_score`

#### Scenario: 混合色不触发
- **WHEN** 攻击范围内有 1 个绿色和 1 个红色史莱姆
- **THEN** `color_resonance` SHALL NOT 触发（非全同色）
