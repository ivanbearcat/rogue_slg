## Context

现状与约束（动机见 proposal.md - Why）：

- 文案集中点：`scripts/tooltip_formatter.gd` 的 `GATE_KILL_HINTS`——5 条独立 BBCode 模板（"单次攻击中打出……"），占位符顺序按类型不同（duizi=[数量,点数]，shunzi/tongshun=[点数,数量]，tongse/tongdui=[数量]）。
- 判定语义（`ScoringAlgorithm.check_gate`）：以目标自身骰子 [颜色, 点数] 为锚点，目标骰子自身也在攻击骰子数组内一并计入；同顺=同色点数集合中含目标点数的连续段 ≥ N；顺子不限色。门槛数：精英 duizi/shunzi/tongse=3、tongdui/tongshun=2；BOSS 默认 3（`BOSS_GATE_COUNT`，关卡配置 `boss_gate_count` 可覆盖）。
- 渲染约束：`tooltip_popup.tscn` 的 RichTextLabel 内容宽固定 250px（超出换行）、`fit_content=true`；BBCode 可用 `[bgcolor]`、`[font_size]`、`[img]`、`[b]`（现 tooltip 已用 font_size/b/color）。
- 图标素材：`images/ui_icon/dice_{green|red|yellow|blue}_{1-6}.tres`（24×24 AtlasTexture 骰面）；`{duizi|shunzi|tongse|tongdui|tongshun}.tres`（22×10 抽象小图，过小过抽象，不采用）。
- `format_elite_slime` 现签名为 4 参（is_boss, gate_type, gate_count, dice_point），主 spec 场景写的是 5 参（含 dice_color）——本次实现补齐颜色参数。
- 文案走 `T()`（TranslationServer，源文本即 KEY）。

## Goals / Non-Goals

**Goals:**

- 五门槛统一句式 + 关键词徽章 + 骰型定义括号 + 自身骰面图标行，单次渲染完成全部信息
- 徽章样式可一处调整（辅助函数收口）
- 颜色/点数锚点信息完整（骰面图标），不依赖玩家记得帮助界面的骰型定义

**Non-Goals:**

- 不改 tooltip 固定位置、悬停判定、`TooltipManager` 挂接方式（「固定位置」需求不变）
- 不改门槛判定逻辑与门槛数配置
- 不新增骰型图标绘制/新素材

## Decisions

**D1 单一参数化模板替代 5 条独立模板**

`GATE_KILL_HINTS` 重构为：一条句式骨架 KEY + 按类型的 `{骰型词, 定义}` 映射字典。骨架：

```
[color=#FFD700]击杀条件：[/color]由 {badge N} 个或以上的史莱姆组成 {badge 骰型词} 骰型（{定义}，需包含自身）
```

- 理由：五种门槛只有"骰型词/定义"两个变量不同，句式完全一致；单模板消除五条文案的措辞漂移空间。替代方案（保持 5 条独立模板）被否——重复文本将来还会漂移。
- 未知门槛类型保留现有兜底分支（类型名 + ×N）。

**D2 徽章样式与辅助函数**

徽章 = `[bgcolor=#4a3800][color=#FFD700]…[/color][/bgcolor]`，封装为 `_badge(text)` 单一入口：

- 暗金底 #4a3800：亮金字的衬底，黑底 tooltip 上形成"色块徽章"观感
- 徽章内文字两侧留一个空格（"由 ␣2␣ 个"），防止背景块贴字边缘
- 与正文同字号、不加粗：owner 手测反馈"放大加粗后突兀，颜色 + 底色反差已足够显眼"（2026-11-26 手测定稿，覆盖初版"粗体 + 放大一档"方案）

**D3 自身骰面行与颜色参数**

- `format_elite_slime` 签名补第 5 参 `dice_color: String`（green/red/yellow/blue，与 `dice_%s_%d.tres` 资源前缀、`skill_system.slime_color_dict` 同一套英文小写命名）
- 骰面行：`自身骰子 [img=24]res://images/ui_icon/dice_{color}_{point}.tres[/img]`
- 资源加载失败兜底：降级为文字（颜色中文名 + 点数），不阻断 tooltip 渲染
- 调用处从史莱姆场景名解析颜色（与 `skill_system` 攻击路径同映射）

**D4 翻译键策略**

源文本即 KEY：骨架、骰面行、5 条定义映射各自成 KEY；徽章 BBCode 内嵌于骨架 KEY（与现状 GATE_KILL_HINTS 整条含 BBCode 作 KEY 的惯例一致）。实现时检查 `locale/mt` 下旧 KEY 的清理与新 KEY 覆盖。

## Risks / Trade-offs

- [`[bgcolor]` 在当前 Godot 版本 RichTextLabel 的渲染表现未实测] → 实现第一步先在 tooltip 手测验证徽章渲染；异常则降级为"金色加粗"（去底色，层级感略降，句式与信息量不变）
- [250px 内容宽下主句换行点不可控，徽章可能被拦腰截断] → 手测观察；必要时把徽章词调整为行首/行尾安全位置（微调句内空格），文案本身不动
- [骰面图标 24×24 与正文行高混排的基线对齐] → `[img=24]` 定高，观察行距；不对齐则骰面行独立成行（本设计已独立成行，风险低）
- [旧文案 KEY 在 locale/mt 的翻译残留] → 实现时清理旧 KEY 引用，避免孤儿翻译条目

## Migration Plan

1. `tooltip_formatter.gd`：新模板 + `_badge()` + 签名扩展（含兜底分支）
2. 调用处传颜色（悬停路径解析史莱姆颜色）
3. `locale/mt` 键同步
4. 手测：五门槛 × 精英/BOSS 全组合截图定稿徽章观感

回滚：单文件 revert `tooltip_formatter.gd` + 调用处参数，无数据/存档影响。

## Open Questions

（无——句式、括号定义、骰面行、对子措辞均已由 owner 拍板）
