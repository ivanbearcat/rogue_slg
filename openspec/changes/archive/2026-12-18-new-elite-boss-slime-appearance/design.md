# Design

## Context

精英/BOSS 史莱姆与普通史莱姆共用 4 个场景（`slime_small*.tscn` + `slime_small.gd`），tier 是实例化之后才赋值的运行时标志，视觉上只靠 fire_outline shader 的描边参数区分（精英红 / BOSS 紫）。三条标志注入路径：精英生成（game_manager `_spawn_elite_slime`）、BOSS 生成（`_spawn_boss_slime`）、读档重建（`_rebuild_slimes_from_data`，**只按颜色选场景**，标志事后灌入）。颜色即场景实例：`SLIME_COLOR_DICT` + 场景名正则被 tooltip/技能同色判定/存档导出依赖。

美术已交付 8 张 480×32 精灵表（`images/character/elite_Slime*.png`、`boss_Slime*.png` ×四族色），帧布局与 `Slime.png` 完全一致：idle x=0..160 六帧、die x=288..416 五帧（32×32/帧）。

## Goals / Non-Goals

**Goals:**
- 精英/BOSS 显示独立新形象（四族色保持），读档自动兼容
- 重掷类金币技能与史莱姆混沌 debuff 不再以精英/BOSS 为目标，且不白耗技能
- 红紫描边退场，能量青色描边不受影响

**Non-Goals:**
- 不改 4 个现有场景的结构与普通史莱姆贴图
- 不改存档格式（elite/boss 标志已入库）
- 不改交换技能（精英/BOSS 仍可为交换目标）、骰子调整、tooltip 内容与文字色
- 不动 BGM 动态切曲、出现公告、击杀飘字等既有演出

## Decisions

### D1 形象切换挂在 slime_small.gd，不开新场景

`is_elite`/`is_boss` 从普通变量改为带 setter 的属性，setter 触发 `_apply_tier_visual()`；`_ready()` 按当前标志统一刷一次作为兜底。SpriteFrames 按 `(tier, 颜色)` 键运行时构建（AtlasTexture 切帧矩形与现有 .tscn 完全一致）并缓存。

- **为什么**：所有注入路径（含测试直接赋标志）都是"先实例化、后赋标志"，setter + _ready 兜底让全部路径零调用方改动；读档重建按颜色选场景后灌标志，换装自动发生，旧档即得新形象。
- **落选**：8 个新场景方案——要动 `SLIME_COLOR_DICT`、读档选场景、重掷、4 处生成点，且每份 .tscn 约 380 行样板；调色板 shader 方案——族色是玩法判定依据（同色门槛），换色精度风险高。
- **时机守卫**：读档路径"先赋标志、后入树"，@onready 引用尚空——setter 仅在节点就绪时立即换装，否则只存标志交由 `_ready()` 兜底。
- **契约不变**：动画名保持 `idle`/`die`（`FRAME_SFX` 死亡音效、击杀结算、动画信号连接均按名工作）；新形象不做 roll 帧（重掷不再作用于精英/BOSS，见 D3）。

### D2 颜色沿用场景名映射，不新增数据源

颜色经现有 `Tools.fetch_slime_scene`（场景名正则）→ `SLIME_COLOR_DICT` 取得，tier 表按文件名后缀约定取 `elite_Slime[_{color}].png` / `boss_Slime[_{color}].png`（绿色为无后缀主表）。不在实体上新增颜色字段，避免与场景名映射双源漂移。

### D3 重掷豁免收口在 slime_reroll，并保证"不生效即不消耗"

现状：`reroll_all_clicked` / `reroll_dice_clicked` / `reroll_color_clicked` / 史莱姆混沌 debuff 四个调用方都汇入 `game_manager.slime_reroll`，随后 `_clicked_public_action` **无条件**消耗技能。

- `slime_reroll` 改为返回是否实际执行；入口处目标是精英/BOSS 即拒绝。
- 单体重掷/重掷颜色：目标为精英/BOSS → 不执行、**不消耗**技能（调用方据返回值跳过 `_clicked_public_action`）。
- 重掷所有：跳过精英/BOSS、其余史莱姆照常重掷，整体消耗一次（与"重掷所有"单次使用的语义一致）。
- 史莱姆混沌 debuff：同样跳过精英/BOSS 实体，按剩余可重掷数继续。
- **为什么收口在入口**：四个调用方分散，在调用方逐个过滤易漏；入口拒绝是唯一可靠收口，消耗语义因"单体/全体"差异只能由调用方按返回值处理。

### D4 红/紫描边移除范围

`_spawn_elite_slime`、`_spawn_boss_slime` 的描边参数两处删除；`_rebuild_slimes_from_data` 恢复链中 boss/elite 两分支删除（power 青色分支与其优先级保留）。精英/BOSS 的 tier 识别完全由新形象剪影承担（精英带角、BOSS 戴冠且体型更满），tooltip 标题文字色（精英红 / BOSS 紫）不变。

### D5 体型缩放预留

新表仍为 32×32 帧，初始沿用场景现有 scale 0.6；在 `_apply_tier_visual` 预留 tier 级 scale 常量（如精英 0.7 / BOSS 0.8），实现后视觉跑一遍四族色同屏再定值，不作为本变更的验收门槛。

## Risks / Trade-offs

- [运行时构建的 SpriteFrames 漏掉 die 动画名 → 死亡音效/击杀结算失效] → 切帧矩形与 .tscn 逐帧对齐；tasks 加冒烟步（击杀精英/BOSS 看动画、听音效）
- [setter 时序踩 @onready 空窗（读档路径）] → setter 节点就绪守卫 + `_ready()` 兜底，tasks 覆盖读档回归
- [boss 四张 PNG 尚无 .import，无头测试资源加载失败] → 实现前置项：编辑器开一次项目完成导入
- [重掷所有跳过精英，玩家可能误以为漏杀] → 豁免写入 spec 与 tooltip 之外，靠剪影差异传达"精英不可重掷"；不做额外提示（保持提示系统现状）
- [新形象与普通史莱姆同屏时族色可读性] → 美术按既有族色四变体出图；视觉校验步覆盖同色门槛同屏判定场景

## Migration Plan

无存档迁移、无配置变更。资产导入一次（打开编辑器）→ 代码落地 → 冒烟（生成/读档/击杀/重掷四路径）→ 视觉校验四族色。回滚即 revert 代码，资产留存无副作用。
