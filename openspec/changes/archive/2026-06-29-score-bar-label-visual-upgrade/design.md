## Context

当前攻击预览 UI 由两部分组成：左上角的 score_bar（8段条形图 HBoxContainer）和 score_bar_label（纯白文字 Label）。score_bar 通过逐个点亮 TextureRect 表示分值等级，score_bar_label 显示具体数字。两者功能重叠，且 score_bar_label 视觉反馈不足——无论得分高低，文字始终是 14px 白色，缺乏冲击力。

项目已有 `addons/vfx_library/shaders/burning.gdshader`（canvas_item 类型），可直接用于 Label 的燃烧特效。

涉及文件：
- `scenes/main.tscn`：score_bar 节点树（8个TextureRect + score_bar.png ext_resource + 8个AtlasTexture子资源）
- `scripts/game_manager.gd`：`@onready var score_bar` 和 `@onready var score_bar_label`
- `scripts/skill_system.gd`：`_show_dice_panel()` 和 `_reset_dice_panel()` 中的分值显示逻辑

## Goals / Non-Goals

**Goals:**
- 删除 score_bar 及其全部关联代码和场景节点
- 实现 4 区段分值视觉分级（颜色、大小、动画幅度递增）
- 1000+ 区段启用燃烧 shader 特效
- 分数出现时有 Tween 弹跳过渡动画
- shader 可通过 material 赋值/清空开关

**Non-Goals:**
- 不调整 score_bar_label 的位置/锚定（后续手动调整）
- 不添加音效（后续再加）
- 不删除 `res://images/score_bar.png` 图片文件（保留）
- 不修改骰型框线等其他 UI 逻辑

## Decisions

### D1: score_bar_label 视觉属性设置方式

**选择**：`add_theme_font_size_override("font_size", N)` + `add_color_override("font_color", Color)`

**理由**：直接操作 theme override 不影响其他 Label 实例，无需创建/切换 LabelSettings 资源。LabelSettings 是共享资源，动态修改会影响所有引用者。

**替代方案**：动态切换 LabelSettings → 放弃，因为需要预创建 4 个 LabelSettings 资源且共享资源有副作用风险。

### D2: 燃烧 shader 实现方式

**选择**：方案A——ShaderMaterial 直接挂到 Label 上

**理由**：项目已有 `burning.gdshader`（canvas_item 类型），Label 的文字纹理会被 shader 的 fragment 函数处理，产生火焰颜色混合和热浪扭曲效果。实现最简单，只需 material 赋值/清空。

**替代方案**：
- 方案B（叠加背景 TextureRect）→ 放弃，结构更复杂且火焰背景与文字分离，视觉一致性差
- 方案C（RichTextLabel + BBCode）→ 放弃，字体大小仍需代码设置，且 shader 兼容性不如普通 Label

### D3: ShaderMaterial 资源管理

**选择**：在 game_manager.gd 中预加载 ShaderMaterial，通过 `@onready` 引用

**理由**：避免每次 1000+ 分数时动态创建 ShaderMaterial，预加载一次即可。重置时设 `material = null` 关闭。

**实现**：新建 `shaders/score_burn_material.tres`，引用 `burning.gdshader`，预设 `burn_amount = 0.7`，配置 NoiseTexture2D 作为 `distortion_texture`。

### D4: Tween 弹跳动画设计

**选择**：两段式 Tween——先放大再回弹，区段越高弹跳幅度越大

| 区段 | 放大目标 | 持续时间 |
|------|---------|---------|
| 0-99 | 1.1 | 0.08s → 0.12s |
| 100-299 | 1.2 | 0.1s → 0.15s |
| 300-999 | 1.35 | 0.1s → 0.15s |
| 1000+ | 1.5 | 0.12s → 0.18s |

**理由**：弹跳幅度与视觉强度成正比，高分更有冲击感。两段式（弹出→回弹）比单段缩放更有动感。

### D5: score_bar 删除范围

**选择**：删除场景节点 + 代码引用 + tscn 内联子资源，保留图片文件

**理由**：score_bar.png 可能被其他资源引用或未来复用，保留文件无副作用。tscn 中的 AtlasTexture 子资源和 ext_resource 引用在节点删除后成为死代码，应一并清理。

## Risks / Trade-offs

- **[Label 文字区域较小]** → burning.gdshader 的火焰边缘效果在 14-36px 的小文字上可能不够明显。缓解：1000+ 区段 font_size=36px 增大文字面积，且 burn_amount 设为 0.7 增强效果。
- **[Tween 动画与快速操作冲突]** → 玩家快速切换攻击目标时，前一个 Tween 可能未完成。缓解：每次调用前先 kill 已有 Tween（`if tween: tween.kill()`），再创建新 Tween。
- **[score_bar_label 的 MarginContainer scale=0.7]** → 当前 MarginContainer 有 0.7 缩放，会影响 font_size 的实际显示大小。暂不调整，后续手动处理。
