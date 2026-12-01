## Why

玩家的 `player_defense` 会被多个 buff/debuff（iron_wall、thorn_armor、life_barrier、armor_break、fragile）动态修改，但 UI 上没有任何可见反馈，玩家无法直观看到当前防御值。`round_process_bar` 下已手动添加了 `defense_bar` 节点（HBoxContainer）和 `images/ui_icon/shield.png` 素材，需要补上填充逻辑。

## What Changes

- 新增 `scripts/defense_bar.gd`，仿照 `scripts/hp_bar.gd` 的逐图标渲染方式：每 1 点 `player_defense` 渲染一个盾牌图标（`TextureRect`），防御为 0 时清空显示
- 新增 `Current._update_defense_ui()`（仿 `_update_hp_ui()`），查找 `round_process_bar/defense_bar` 并调用 `update_shields(player_defense)`
- 在游戏初始化（`player_defense` 重置为 2 处）以及 4 个修改 `player_defense` 的 buff/debuff 变更后触发 `_update_defense_ui()`
- 不引入"最大值"概念（设计上防御值较低），不添加特效（无对应事件语义）

## Capabilities

### New Capabilities

- `defense-bar-ui`: 玩家防御值在 HUD 的可视化展示——defense_bar 按当前 `player_defense` 逐个渲染盾牌图标，初始化与每次防御值变化时刷新

### Modified Capabilities

<!-- 不修改现有能力：defense-mechanic 覆盖的是 player_defense 数据与 buff/debuff 行为，本次仅新增其 UI 展示层 -->

（无）

## Impact

- 新增文件：`scripts/defense_bar.gd`
- 修改文件：`scripts/autoload/current.gd`（新增 `_update_defense_ui()` 及调用点）
- 修改文件：`scripts/buff/iron_wall_buff.gd`、`scripts/debuff/fragile_buff.gd`、`scripts/debuff/armor_break_buff.gd`、`scripts/buff/life_barrier_buff.gd`（各加一处 UI 刷新调用）
- 场景节点：`main.tscn` 的 `round_process_bar/defense_bar` 需挂载 `defense_bar.gd`（节点与图片已在仓库中，仅需设置脚本）
- 复用素材：`res://images/ui_icon/shield.png`
