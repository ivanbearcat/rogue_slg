## Context

见 proposal.md - Why。**实现期勘误（4.1 目测发现）**：原文"排版几何现状"一节基于 `_center_visual` pivot=rect 中心修复**之前**的几何诊断——那时 `ICON_LABEL_GAP=-36` 使 Label 与 Icon rect 同起点、数字整段压在图标上（截图分析属实）。但 `_center_visual` 的"视觉居中"修复同时引入了 `pivot = rect 尺寸一半`：0.25 缩放从此只缩小各 rect 内部，**节点间 position 差（= ICON_HEIGHT + GAP）不随 LABEL_SCALE 缩放**。渲染实测（gap_debug_probe 像素测量）换算公式：**视觉间隔 = (36 + GAP) + 0.75 像素**——GAP=-2 产生 34.75px 大缝（数字孤悬）、GAP=-36 恰为 0.75px 贴合、GAP=-37 为 0.25px 轻微压叠。故原"回写笔误"诊断方向在当代码下反转：要恢复"并排轻微压叠"定稿观感需 GAP≈-37 而非 -2，GAP 定稿已在实现中按视觉口径改为 -37。

资源事实：59 张图标画布全部 32×32、边缘一圈全透明，内容 bbox 从 17×19（dice_mastery）到 29×30（gold_overlord）不等；领主族因呼吸光规格要求"sprite 满铺"而内容普遍 ≥78%。token Icon 为 36×36 rect + STRETCH_SCALE（5.3 定稿；KEEP_ASPECT 历史坑见 score_token.gd 注释）。`score_balloon_orchestrator._load_icon` 已有按 icon_path 的纹理缓存。

## Goals / Non-Goals

**Goals:**

- token 图标-数字视觉间隔唯一由排版常量决定，与来源图标美术留白解耦（spec「token 图标与数字排版归一」）
- 恢复 -2 定稿口径，数字与图标并排不压叠遮挡
- 重叠类排版回归被探针几何断言拦截

**Non-Goals:**

- 不改 `float_number` 飘字系统排版（另一套几何：Icon rect (7,0)-(43,36) + KEEP_ASPECT_CENTERED，属 buff-float-icon 能力）
- 不改美术资源、不改领主呼吸光/脉冲边框特效
- 不动 token 发射节奏（`TOKEN_INTERVAL` / `BURST_WINDOW` / `MAX_INDIVIDUAL_TOKENS`）

## Decisions

1. **GAP 按视觉口径定稿 -37**：渲染实测证明 pivot=rect 中心语义下节点间排版距离不随 0.25 缩放，视觉间隔 = (36+GAP)+0.75 像素——GAP=-37 为 0.25px 轻微压叠（贴合"并排轻微压叠"定稿观感）。原文"恢复定稿 -2"否决：-2 在当代码下产生 34.75px 大缝，恰是 proposal 要消除的"隔得远"观感；-36 笔误诊断属旧 pivot 几何（那时数字真压图标），pivot 修复反转了 GAP 语义。`_center_visual` 的 pivot 语义不改动——它承载"视觉中心=原点（起飞对准）"已定稿行为。

2. **裁剪位置在编排器 `_load_icon` 返回处**：按纹理 alpha 内容 bbox 包 AtlasTexture（region = 内容区），token 侧无感。单一入口、`_icon_cache` 就位（同 icon_path 只算一次，零每帧开销）。备选"token setup 内裁剪"否决——两处调用场景（正常/探针）各自复制逻辑，且 token 不该知道来源纹理的美术差异。

3. **裁剪后保持 STRETCH_SCALE 拉满 36×36**：与 5.3 "SCALE 填满"定稿同口径，保证内容与数字同高、水平间隔彻底归一。备选"内容等比居中（KEEP_ASPECT_CENTERED）"否决——高瘦内容仍留水平缝，间隔归一不彻底；且项目在 KEEP_ASPECT 上已踩过"rect 空白致间隔更大"的坑（同文件注释明载），不该重蹈。

4. **bbox 由运行时逐像素扫描**（`get_image()` 扫 alpha 边界）：逐 icon_path 一次、缓存复用。图标资源后续重画时裁剪自动跟随新边界，无需改代码。load 失败仍缓存 null 的既有回退路径不变（mock/测试环境不阻断）。

5. **探针断言升级为视觉投影断言**："token 图标与数字并排"从中心 x 大小关系升级为**渲染变换投影口径**——icon 墨迹右缘与 label ink 左缘的屏幕距离（各自按 `position + pivot×(1−scale) + scale×边缘` 投影）落在贴合区间 ±2px。双向拦截：GAP 类大缝回归（-2 的 34.75px）与 pivot 丢失类真压叠回归（pivot 归零时 -37 压叠 10px）均不可能通过。初版"源 rect 几何差 ≤2"断言已废弃——渲染实测证明源几何与视觉脱钩（-2 源压叠 2px 的同时视觉是大缝），该断言 PASS/FAIL 与观感好坏反向。

## Risks / Trade-offs

- [内容非近方纹理拉满变形（如 25×19 拉至 36×36 纵向拉伸）] → 59 张实测内容全部近方（17×19 ~ 29×30），像素风大块纯色下轻度拉伸不可感知；若个别图标变形可目测，单修该张美术、不动机制。
- [AtlasTexture 包装与既有 `ResourceLoader.exists` 回退交互] → 缓存值改存包装后纹理，key/回退语义不变，mock 行为不变。
- [透明边裁剪后图标视觉整体变大] → 这正是归一化意图（内容等大）；探针截图留档供目测对比。

## Migration Plan

单 commit 变更、无存档/数据迁移；回滚 = revert 该 commit。落地后跑 `score_show_probe` 全绿 + 截图目测定稿。

## Open Questions

- `float_number` 飘字系统是否引入同款内容裁剪归一（其 KEEP_ASPECT_CENTERED 对 32×32 正方形纹理当前恰好拉满无问题）？可延后独立评估，不影响本变更的规格与任务结构。
