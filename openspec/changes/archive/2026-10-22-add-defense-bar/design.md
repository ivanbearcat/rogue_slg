## Context

- `scripts/hp_bar.gd`（60 行）是唯一的同款参考实现：HBoxContainer 上逐点创建 `TextureRect` 图标（满/空两张图），由 `Current._update_hp_ui()` 在 HP 变化处调用 `update_hearts(hp, max_hp)` 触发刷新。
- `player_defense` 的修改点共 4 处 buff/debuff 脚本 + 1 处初始化（`current.gd:151` 重置为 2）。`thorn_armor` 走 `iron_wall` 同款 +1 逻辑，`iron_wall_buff.gd:9` 是其变更点。
- 场景节点 `main.tscn` 的 `round_process_bar/defense_bar`（HBoxContainer）与素材 `images/ui_icon/shield.png` 均已在仓库中，节点尚未挂脚本。
- 已有 spec `defense-mechanic` 覆盖 `player_defense` 数据与 buff/debuff 行为；本变更为其 UI 展示层。

## Goals / Non-Goals

**Goals:**

- 每点防御一个盾牌图标，防御归零时清空
- 复用 hp_bar 的"清空重建"模式，刷新即全量重绘（图标数量极少，无性能压力）
- 初始化 + 全部 4 处防御变更点触发刷新

**Non-Goals:**

- 不引入 `update_shields(defense, max_defense)` 的最大值概念（防御无自然上限，逐点渲染不需要"满格"）
- 不添加抖动/闪烁/发光等特效（防御变化无单次增减的独立事件语义，且无对应视觉需求）
- 不改动 `defense-mechanic` 的数据行为

## Decisions

1. **逐图标 TextureRect，仿 hp_bar**（而非 TextureProgressBar 填充条）——与 hp_bar 视觉语言一致；防御无上限，逐图标天然支持任意数量；hp_bar.gd 模式可直接复用。备选：TextureProgressBar 需要另定"满条"语义，与用户已确认的设计不符。
2. **`update_shields(defense: int)` 单参数**——无 max 概念，接口最简。
3. **无空位图标**——防御为 0 时清空而非渲染"空盾"（hp_bar 有 empty_heart 空心；盾条无此素材，且防御 0 的表达"没有盾"语义已足够）。备选：需要额外素材，超出本次目标。
4. **刷新封装为 `Current._update_defense_ui()`，各变更点显式调用**——不挂在 `_update_hp_ui()` 里顺带调用：HP 变化不等于防御变化（HP 变化点远多于防御变化点），显式调用保证防御值每一次变化都有对应刷新，语义清晰。节点查找沿用 hp_bar 的 `has_node + has_method` 防御式判空。
5. **盾牌尺寸沿用 `HEART_SIZE` 同款常量 `SHIELD_SIZE`**——像素风 UI，与心形同规格（8x8），具体值以 shield.png 实际尺寸为准，实现时确认。
6. **`main.tscn` 中为 defense_bar 节点设置脚本**——编辑器挂载 `res://scripts/defense_bar.gd`（对 .tscn 做 `[ext_resource]` + script 属性的最小文本改动，与 hp_bar 同款）。

## Risks / Trade-offs

- [变更点遗漏] 防御修改分散在 4 个 buff/debuff，漏改会导致图标与实际值不符 → 实现后 grep `player_defense` 全量核对，与 spec 场景逐一对应。
- [shield.png 尺寸与心形不一致导致排版偏差] → 实现时读图片实际尺寸，`SHIELD_SIZE` 取像素原尺寸，需要时再调。
- [Defense 变化发生时 UI 可能尚未就绪（如 stage 切换时序）] → 沿用 hp_bar 的 `has_node` + `has_method` 防御式判空，节点缺失时静默跳过（与现有代码一致）。
- [更新威仪表] thorn_armor 的变更点在 `iron_wall_buff.gd` 同款逻辑中确认（grep 已列出 5 处赋值点），实现时以 grep 结果为准，不凭记忆。
