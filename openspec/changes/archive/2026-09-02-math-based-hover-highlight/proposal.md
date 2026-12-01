# 数学换算悬停高亮（根治碰撞拾取白框问题）

## Why

格子悬停高亮（白框/红框）目前完全依赖 Area2D 物理拾取（`mouse_entered`/`mouse_exited`），存在两个结构性缺陷：碰撞盒 13×13 小于格子 16×16，格间存在约 3px 死区导致白框时有时无；拾取按物理帧 60Hz 采样，白框永远落后鼠标 1~2 帧，快速扫动时中间格子的进入事件整个丢失，玩家感知为"特别卡、有时有框有时没框"。同时技能武装态下每跨一格都触发全棋盘遍历 + 骰子面板重置，放大卡顿感。

## What Changes

- 新增 `hover_tracker.gd`（game_manager 子节点）：每渲染帧用 `position_to_grid_index()` 数学换算鼠标所在格子，仅在格子索引变化时更新，替代全部 Area2D 鼠标拾取
- 悬停状态集中管理：`Current.grid_index`、`Current.within_grid_area`、`Current.slime`、当前悬停格子（cursor 白框）由 tracker 统一写入
- 保留全部既有模式行为（default / reroll_dice / reroll_color / dice_adjust / swap / reroll_all / mouse_up/down/left/right / add_power 下的 cursor 与 attack 框显示规则）作为行为矩阵迁移到 tracker
- 移除碰撞拾取链路：`grid.tscn` 的 mouse_entered/exited 连接与 `grid.gd` 悬停处理、4 个史莱姆场景的 mouse_entered/exited 连接与 `slime_small.gd` 悬停处理（含精英/BOSS tooltip 触发迁移到 tracker）、`main.tscn` TileMapLayer 边界 Area2D 的连接与 `game_manager._on_area_2d_mouse_entered`
- 消除时序补丁：`grid.gd` 中的 `await Tools.time_sleep(0.05)`（史莱姆设置延迟）与 `while Current.action_lock` 轮询在 tracker 中改为同步判定/事件化处理
- 史莱姆死亡/移动时的悬停状态自愈：`is_instance_valid` 校验 + `enemy_grid_index` 查找，不再依赖退出事件
- 不改动点击结算链路（点击移动、金币技能点击、技能施放仍读取 `Current.grid_index`/`Current.slime`，语义不变）

## Capabilities

### New Capabilities

- `grid-hover-highlight`：格子悬停高亮与悬停状态（cursor 白框、attack 红框、悬停格子/史莱姆状态、进出棋盘边界行为）由渲染帧数学换算统一驱动，覆盖移动、攻击、待机及全部技能/金币技能鼠标模式

### Modified Capabilities

- `elite-boss-tooltip`：tooltip 的触发源从史莱姆 Area2D 的 `mouse_entered`/`mouse_exited` 改为悬停追踪器（显示时机与内容不变，触发链路变化属于需求级行为承载方变更）

## Impact

- **代码**：新增 `scripts/hover_tracker.gd`；修改 `scripts/grid.gd`（删除悬停处理）、`scripts/slime_small.gd`（删除悬停处理与 tooltip 触发）、`scripts/game_manager.gd`（创建 tracker、删除边界 Area2D 处理与 `grid_cmd` 连接）
- **场景**：`scenes/grid.tscn`、`scenes/slime_small*.tscn`（4 个）删除 mouse 信号连接；`scenes/main.tscn` 删除 TileMapLayer/Area2D 连接（节点与碰撞形状一并移除）
- **状态契约**：`Current.grid_index` / `Current.within_grid_area` / `Current.slime` / `Current.has_attack_grid` 的写入方变更为 tracker，读取方（`idle.gd` 点击移动、`skill_system.gd` 技能瞄准、`coin_skill_system.gd` 各技能、`cursor_manager.gd`）不受影响
- **风险**：Area2D 节点在 grid/slime 场景中保留（仅解除 mouse 信号），避免误删动画 finished 等其他连接；`main.tscn` 体积大，采用编辑器工具操作而非手改文本
