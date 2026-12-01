## Why

token 上"来源图标 + 数字"的视觉间隔随来源图标漂移：领主图标为呼吸光特效服务、内容满铺画布（overlord-pulse-border 规格"图标 sprite 满铺"），普通图标内容留透明边（实测最大占画布仅 53%，四周透明 6~9px）。token 的排版对齐的是画布 rect 而非可见内容，导致领主 token 观感"数字紧贴图形"、普通 token 观感"隔得远"。另有一个历史回写笔误——`ICON_LABEL_GAP` 定稿 -2 被写成 -36（该诊断基于 `_center_visual` 的 pivot=rect 中心修复**之前**的几何：那时 -36 使数字真压在图标上）；实现期渲染实测发现 pivot 修复反转了 GAP 的视觉语义（节点间排版距离不随 0.25 缩放），-36 在当代码下反而是"贴合"观感、-2 才产生 34.75px 大缝——GAP 已按当代码视觉口径重新定稿 -37（详见 design 勘误），且旧断言只查中心 x 大小关系，两类回归均无拦截。

## What Changes

- **修复 GAP 视觉口径（C）**：`score_token.gd` 的 `ICON_LABEL_GAP` 按 pivot 语义渲染实测定稿 -37.0（视觉压叠 0.25px，恢复"并排轻微压叠"定稿观感；原文"定稿 -2 被写成 -36"的笔误诊断属旧 pivot 几何，实测渲染推翻——设计文档载勘误）。
- **图标内容裁剪归一化（A）**：编排器 `_load_icon` 加载图标纹理时按 alpha 内容 bbox 包一层 AtlasTexture（region = 内容区），使 token 图标的**可见内容**统一拉满 36×36 显示 rect——图标-数字的视觉间隔从此唯一由排版常量决定，与来源图标的美术留白彻底解耦。
- **收紧探针断言**：`score_show_probe.gd` 的"并排"断言从"中心 x 大小关系"升级为视觉投影断言（数字 ink 左缘与图标墨迹右缘的屏幕距离按渲染变换投影计算、贴合区间 ±2px），大缝与真压叠两类回归均不再可能通过。

## Capabilities

### New Capabilities

（无）

### Modified Capabilities

- `post-attack-score-balloon`：新增 requirement「token 图标与数字排版归一」——token 图标按纹理可见内容裁剪显示、内容拉满与数字同高，图标-数字间隔恒定不随来源图标纹理的透明边距变化；数字与图标并排不重叠。既有 5 条 requirement 不变。

## Impact

- `scripts/ui/score_token.gd`：`ICON_LABEL_GAP` 按渲染实测视觉口径定稿 -37.0（一行 + 注释勘误）。
- `scripts/ui/score_balloon_orchestrator.gd`：`_load_icon` 增加内容 bbox 裁剪（AtlasTexture 包装，按 icon_path 缓存，零每帧开销）。
- `test/scripts/buff/score_show_probe.gd`：token 并排断言收紧。
- 美术资源（`images/buff_icon/*.png`）不改动；领主呼吸光、脉冲边框等特效不改动。
- 风险面：AtlasTexture 裁剪后内容区长宽比非 1:1 的纹理会被等比拉变形（全部 59 张实测均为近方内容，变形不可感知；非正方形内容可在裁剪时保持 1:1 region 补透明边规避）。
