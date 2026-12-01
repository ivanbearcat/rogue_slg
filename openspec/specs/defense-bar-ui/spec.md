# Defense Bar UI

## Purpose

在 HUD 上以逐图标（每 1 点防御一个盾牌）的形式可视化当前 `player_defense`，让玩家能直观看到防御随 buff/debuff 的动态变化。

## Requirements

### Requirement: 防御条图标数量与防御值一致

`round_process_bar/defense_bar` SHALL 按当前 `Current.player_defense` 渲染恰好相同数量的盾牌图标；防御为 0 时 SHALL 清空显示（不渲染任何图标）。

#### Scenario: 显示 2 点防御

- **WHEN** `Current.player_defense` 为 2 且防御条刷新
- **THEN** defense_bar 内 SHALL 显示 2 个盾牌图标（`res://images/ui_icon/shield.png`）

#### Scenario: 防御归零

- **WHEN** `Current.player_defense` 为 0 且防御条刷新
- **THEN** defense_bar 内 SHALL 不显示任何盾牌图标

#### Scenario: 防御减少时移除多余图标

- **WHEN** `Current.player_defense` 从 3 变为 1 且防御条刷新
- **THEN** defense_bar 内 SHALL 只剩 1 个盾牌图标

### Requirement: 防御条在初始化时刷新

游戏开始（`player_defense` 初始化/重置为 2）时，defense_bar SHALL 被刷新以反映初始防御值。

#### Scenario: 新游戏开始显示初始防御

- **WHEN** 新游戏开始且 `player_defense` 初始化为 2
- **THEN** defense_bar SHALL 显示 2 个盾牌图标

### Requirement: 防御条在防御值变化时刷新

每当 `Current` 的 `player_defense` 被修改（无论增减，包括 iron_wall、thorn_armor 等增益与 armor_break、fragile、life_barrier 的临时增减），防御值变化发生后 defense_bar SHALL 被刷新以反映新值。

#### Scenario: iron_wall 增加防御后刷新

- **WHEN** iron_wall buff 使 `player_defense` 增加 1
- **THEN** defense_bar SHALL 刷新为新的图标数量

#### Scenario: armor_break 误伤减少防御后刷新

- **WHEN** armor_break debuff 使 `player_defense` 减少 2（下限 0）
- **THEN** defense_bar SHALL 刷新为新的图标数量

#### Scenario: life_barrier 临时加成即时可见

- **WHEN** life_barrier 激活使 `player_defense` 临时 +2，随后回合并前移除该加成
- **THEN** 两次防御值变化后 defense_bar 均 SHALL 刷新（先增加后减少）
