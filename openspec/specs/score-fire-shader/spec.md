## Purpose

规约得分数字的 intensity 渐变火焰 shader 方案：绝对分数区间到 intensity 的映射、颜色渐变/脉动/UV 扭曲/glow 效果、分数变化实时更新参数，以及 score_bar UI 的删除。

该方案从未按此实施（现行实现为 zone 分档字色 + 摇摆/驻留抖窗，见 score-zone-visual）；需求原样保留作为后续实施候选，待后续变更决定实施或修订。

## Requirements

### Requirement: Score fire shader intensity 驱动颜色渐变
score_fire.gdshader SHALL 接受 `float intensity` uniform 参数（范围 0.0 ~ 2.0），根据 intensity 值在以下颜色锚点间分段线性插值：

| intensity 范围 | 颜色 |
|---|---|
| 0.00 ~ 0.25 | 白色 `#FFFFFF` |
| 0.25 ~ 0.50 | 白色 → 金黄色 `#FFD700` |
| 0.50 ~ 0.75 | 金黄色 → 橙色 `#FF8C00` |
| 0.75 ~ 1.00 | 橙色 → 燃烧橙 `#FF4500` |
| 1.00 ~ 2.00 | 燃烧橙（持续加深/增亮） |

#### Scenario: 低分白色
- **WHEN** intensity = 0.0
- **THEN** 文字颜色为纯白色 #FFFFFF

#### Scenario: 中等分数金黄色
- **WHEN** intensity = 0.375
- **THEN** 文字颜色为白色与金黄色的中间值

#### Scenario: 高分燃烧橙
- **WHEN** intensity = 1.0
- **THEN** 文字颜色为燃烧橙 #FF4500

### Requirement: Score fire shader 脉动效果
score_fire.gdshader SHALL 在 intensity >= 0.50 时添加颜色脉动效果。脉动频率和幅度 SHALL 随 intensity 增大而增强。

#### Scenario: 低分无脉动
- **WHEN** intensity < 0.50
- **THEN** 无脉动效果，颜色为静态插值

#### Scenario: 中等脉动
- **WHEN** intensity = 0.625
- **THEN** 文字颜色有轻微脉动（低频低幅）

#### Scenario: 强脉动
- **WHEN** intensity = 1.5
- **THEN** 文字颜色有强烈脉动（高频高幅）

### Requirement: Score fire shader UV 扭曲效果
score_fire.gdshader SHALL 在 intensity >= 0.75 时添加 UV 扭曲效果，使用程序化噪声。扭曲强度 SHALL 随 intensity 增大而增强。扭曲强度 MUST 不超过文字可辨识的阈值。

#### Scenario: 中等分数无扭曲
- **WHEN** intensity < 0.75
- **THEN** 无 UV 扭曲

#### Scenario: 高分微扭曲
- **WHEN** intensity = 0.875
- **THEN** 文字有轻微 UV 扭曲，文字仍完全可读

#### Scenario: 极高分强扭曲
- **WHEN** intensity = 1.5
- **THEN** 文字有明显 UV 扭曲，但文字仍可辨识

### Requirement: Score fire shader glow 效果
score_fire.gdshader SHALL 在 intensity >= 0.75 时添加边缘 glow 效果，在文字高 alpha 变化区域叠加火焰色。glow 强度 SHALL 随 intensity 增大而增强。

#### Scenario: 中等分数无 glow
- **WHEN** intensity < 0.75
- **THEN** 无 glow 效果

#### Scenario: 高分有 glow
- **WHEN** intensity = 1.0
- **THEN** 文字边缘有可见的火焰色 glow

### Requirement: 绝对分数区间到 intensity 的映射
系统 SHALL 根据以下绝对分数区间计算 intensity 值：

| 分数 | intensity |
|---|---|
| 0 ~ 99 | 0.00 ~ 0.25 |
| 100 ~ 299 | 0.25 ~ 0.50 |
| 300 ~ 999 | 0.50 ~ 0.75 |
| 1000 ~ 1499 | 0.75 ~ 1.00 |
| 1500+ | 1.00 + (score - 1500) / 500 * 0.1，上限 2.0 |

#### Scenario: 零分
- **WHEN** total_score = 0
- **THEN** intensity = 0.0

#### Scenario: 百分区间
- **WHEN** total_score = 200
- **THEN** intensity = 0.25 + (200-100)/200 * 0.25 = 0.375

#### Scenario: 千分区间
- **WHEN** total_score = 1000
- **THEN** intensity = 0.75

#### Scenario: 超高分
- **WHEN** total_score = 2000
- **THEN** intensity = 1.0 + (2000-1500)/500 * 0.1 = 1.1

### Requirement: 分数变化时实时更新 shader 参数
当 total_score 值变化时，系统 SHALL 立即重新计算 intensity 并设置到 total_score Label 的 shader material 上。

#### Scenario: 得分更新
- **WHEN** total_score 从 50 变为 150
- **THEN** total_score Label 的 shader intensity 从 ~0.125 更新为 ~0.3125

### Requirement: 删除 score_bar UI 节点
系统 SHALL 从 main.tscn 中删除以下节点：Control 节点（score_bar 的父级）、其下所有子节点（score_bar HBoxContainer 及其8个 TextureRect 子节点、MarginContainer、score_bar_label）。

#### Scenario: 场景中不再有 score_bar
- **WHEN** 场景加载后
- **THEN** 不存在名为 score_bar 或 score_bar_label 的节点

### Requirement: 删除 score_bar 相关逻辑代码
系统 SHALL 删除 game_manager.gd 中 score_bar 和 score_bar_label 的变量声明，以及 skill_system.gd 中 _show_dice_panel 和 _reset_dice_panel 里操作 score_bar 的代码行。

#### Scenario: 代码中无 score_bar 引用
- **WHEN** 搜索代码库
- **THEN** game_manager.gd 和 skill_system.gd 中不存在 score_bar 或 score_bar_label 的引用
