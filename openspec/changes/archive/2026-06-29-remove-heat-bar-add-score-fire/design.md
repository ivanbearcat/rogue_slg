## Context

当前左上角 UI 有两层分数信息：
1. `score_bar`（8格 HBoxContainer）—— 显示攻击时的分值强度，按阈值 `[10,50,100,200,400,800,1200,2400]` 点亮格子
2. `total_score`（Label）—— 纯白色静态文本显示当前累计分数

score_bar 的信息与骰型板重叠，且其8格视觉表现力有限。total_score 没有任何视觉反馈，无法传达"分数越高越热"的游戏感觉。

现有的燃烧效果实现：
- `electricity.gdshader` —— 被 `fire_outline.tres` 材质使用，用于技能图标赋能效果。核心是通过噪声纹理扭曲UV + 边缘颜色叠加，由 `bool enable` 控制
- `burning.gdshader`（vfx_library）—— 完整的燃烧效果，`burn_amount` 控制火焰覆盖，有热浪扭曲和火焰颜色动画

## Goals / Non-Goals

**Goals:**
- 删除 score_bar 及其所有逻辑代码，减少 UI 复杂度
- 为 total_score Label 实现动态颜色渐变：白色→金黄→橙色→燃烧橙
- 高分区间（300+）添加脉动、UV扭曲和 glow 视觉效果
- 超过1000分后燃烧效果持续增强
- 使用绝对值分数区间驱动（0-99, 100-299, 300-999, 1000+），不依赖 target_score

**Non-Goals:**
- 不修改 score_bar.png 资源文件（仅从场景中移除引用）
- 不改动骰型板（dice panel）的任何逻辑
- 不修改 target_score Label 的表现
- 不添加音效或其他感官反馈

## Decisions

### 1. 新建专用 shader 而非复用 electricity.gdshader

**选择**: 新建 `score_fire.gdshader`

**理由**: electricity shader 是 `bool enable` 开关式，没有渐变强度控制，无法表达从白色到燃烧橙的连续变化。需要一个以 `float intensity` 为核心驱动力的 shader，能同时控制颜色渐变、脉动幅度、扭曲强度和 glow 强度。

**备选方案**:
- 复用 electricity + 代码控制 `edge_color`：只能改颜色，无法做到渐变过渡和强度递增
- 复用 burning.gdshader：设计为 dissolve 式燃烧，不适合 Label 文本
- 纯代码 Label.add_color()：无动态效果，高分无燃烧感

### 2. 绝对值区间映射到 intensity

**选择**: 分数→intensity 的分段线性映射

| 分数区间 | intensity 范围 | 视觉效果 |
|---|---|---|
| 0 ~ 99 | 0.00 ~ 0.25 | 白色纯色 |
| 100 ~ 299 | 0.25 ~ 0.50 | 白→金黄渐变 |
| 300 ~ 999 | 0.50 ~ 0.75 | 金黄→橙色 + 微脉动 |
| 1000 ~ 1499 | 0.75 ~ 1.00 | 橙→燃烧橙 + 中脉动 + 微扭曲 + glow |
| 1500+ | 1.00 ~ 1.50 | 燃烧橙增强 + 强脉动 + 强扭曲 + 强glow |

**理由**: 绝对值区间让效果在任何关卡都一致，不因 target_score 差异导致低分就燃烧或高分仍白字。

### 3. intensity 计算放在 current.gd setter 中

**选择**: 在 `total_score` 的 setter 中计算 intensity 并 `set_shader_parameter`

**理由**: total_score 变化是唯一的驱动时机，setter 是最直接的位置。不需要额外的 `_process` 或定时器。

### 4. 噪声纹理复用方案

**选择**: shader 内用 `hint_default_white` + 程序化噪声（sin/hash），不依赖外部噪声纹理

**理由**: 减少资源依赖，Label 文字较小不需要高精度噪声。electricity shader 的外部噪声是给大尺寸技能图标用的。

## Risks / Trade-offs

- **[shader 性能]** Label 挂载 shader 会增加每帧 GPU 开销 → Label 文本区域小，且仅在 total_score 节点可见时生效，影响可忽略
- **[shader 在 Label 上的兼容性]** canvas_item shader 作用于 Label 时，UV 覆盖整个文字纹理区域，扭曲可能影响文字可读性 → intensity > 0.75 时才启用扭曲，且扭曲幅度控制在文字仍可辨识的范围内
- **[删除 score_bar 后的信息缺失]** 玩家失去攻击时直观的"分值强度"格子可视化 → 分值信息已由骰型板和 score_bar_label 文本覆盖，且新的 total_score 燃烧效果部分补偿了视觉反馈
- **[极端高分值]** intensity 可能超过 1.5（如分数 3000+） → shader 内 clamp 上限为 2.0，避免过度扭曲导致文字不可读
