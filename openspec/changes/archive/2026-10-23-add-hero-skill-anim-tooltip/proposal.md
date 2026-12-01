## Why

BUFF 悬浮 tooltip 体系（TooltipManager + RichTextLabel）已经把"hover 图标 → 弹出自定义文本面板"做成了统一纪律，但英雄技能按钮目前只有 Godot 原生 tooltip（"使用能量"），既无风格统一、也无法展示技能的实际表现。玩家只能靠记忆使用技能。

第一张技能演示帧动画素材（`res://images/skill_sheets/soldier_skill1_sheet.png`，2000×792，10列×4行，单帧 200×198）已经入库但尚未被任何代码引用，正好以此把 hover 技能 → 循环播放技能演示动画的 tooltip 能力建立起来。

## What Changes

- TooltipManager 新增"技能动画 tooltip"：独立的技能 popup 场景（动画区 + 名称/描述文本区），与现有 BUFF 文本 tooltip 共用同一套显隐与视口边界定位纪律；同一时刻只显示一个 tooltip。
- 帧动画播放：运行时按网格把 sprite sheet 切成 AtlasTexture 帧序列生成 SpriteFrames，由 AnimatedSprite2D 循环播放（默认循环，帧数/帧率/显示缩放可配置）；切帧结果按 sheet 路径缓存复用。
- 新增 `config/hero_skill.json` 行数据：技能名称、描述文案、动画参数（sheet 路径、列数行数、帧范围、fps、loop、scale），动画字段缺失时 tooltip 自动退化为纯文本占位模式。
- 士兵技能 1/2/3 三个 TextureButton 接入该 tooltip；技能 1 配置真实动画素材，技能 2/3 暂无素材，先以纯文本占位（同时清理按钮上的原生 tooltip_text，避免双提示）。
- 现有 BUFF/coin 技能/商店文本 tooltip 行为不变。

## Capabilities

### New Capabilities

- `hero-skill-anim-tooltip`: hover 英雄技能按钮弹出技能 tooltip，内含循环播放的技能演示帧动画；动画参数由行数据驱动；无动画素材时退化为纯文本占位；隐藏时动画暂停。

### Modified Capabilities

- （无——现有文本 tooltip 能力的要求不变）

## Impact

- `scripts/autoload/tooltip_manager.gd`：新增 `set_skill_tooltip()`/`show_skill_tooltip()` 入口、持有第二个 popup 实例、定位边界逻辑抽公共函数。
- 新文件：`scenes/skill_tooltip_popup.tscn`（技能 popup）、`config/hero_skill.json`（行数据）。
- `scenes/soldier_skills.tscn` / `scripts/ui/skill_1_ui.gd`：三个技能按钮接入 hover，清理原生 `tooltip_text`。
- 动画节点需 `custom_minimum_size` 支撑布局、`mouse_filter=IGNORE` 防止抢收鼠标、隐藏时暂停动画。
