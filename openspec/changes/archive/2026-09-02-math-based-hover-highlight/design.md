# 设计：数学换算悬停高亮（HoverTracker）

## Context

现状链路（全部基于 Area2D 物理拾取，60Hz 采样）：

```
grid.tscn Area2D (13×13 碰撞盒 / 16×16 格子)          grid.gd
  mouse_entered/exited ──────────────────▶ cursor 白框、attack 红框、
                                           EventBus show/hide_skill_attack、
                                           Current.grid_index / within_grid_area /
                                           has_attack_grid
slime_small.tscn Area2D                               slime_small.gd
  mouse_entered/exited ──────────────────▶ Current.slime、精英/BOSS tooltip
main.tscn TileMapLayer/Area2D (四条边界带)             game_manager.gd:1666
  mouse_entered ─────────────────────────▶ Current.within_grid_area = false
```

已确认的缺陷（见 proposal）：
1. 碰撞盒 13×13 居中于 16×16 格子 → 相邻格子间约 3px 死区，白框时有时无（`grid.tscn:8` vs `game_manager.gd:201`）。
2. 物理帧驱动拾取 → 白框落后鼠标 1~2 帧；快速扫动时中间格子事件丢失（`grid.gd:14-38`）。
3. 技能武装态每次跨格触发全棋盘 hide/show + `_reset_dice_panel` + `_update_drop_slot_ui`（`skill_system.gd:31-38, 565-596`）。
4. 时序补丁：`await 0.05s` 等史莱姆事件、`while Current.action_lock` 轮询（`grid.gd:28, 46-47`）。
5. 退出时无条件清 `Current.grid_index`，与新格子 enter 存在竞争（`grid.gd:40`）。

约束：
- 点击结算链路（点击移动 `idle.gd:11`、技能瞄准 `skill_system.gd`、金币技能 `coin_skill_system.gd`）读取 `Current.grid_index`/`Current.slime`/`Current.within_grid_area`，语义必须保持。
- `main.tscn` 约 1.1 万行，禁止徒手文本编辑节点结构。
- 模态暂停期（商店/升级/结算/云/骰子调整面板）树暂停，tracker 默认 PAUSABLE，行为与旧物理拾取一致（暂停期不更新）。

## Goals / Non-Goals

**Goals:**
- 白框/红框在渲染帧级响应鼠标，无死区、无丢格、无闪烁
- 保留全部 8 种鼠标模式下的悬停视觉行为（行为矩阵见 Decision 3）
- `Current.grid_index` / `Current.within_grid_area` / `Current.slime` / `Current.has_attack_grid` 语义不变（读取方零改动）
- 移除全部鼠标拾取连接与相关时序补丁

**Non-Goals:**
- 不改点击处理（点击移动、金币技能点击、技能施放的结算逻辑）
- 不改 Control GUI 悬停（技能按钮 tooltip、商店 tooltip 等走 Control mouse_entered，本就正常）
- 不改 Area2D 在战斗逻辑中的其他用途（grid/slime 的 Area2D 节点保留，仅解除 mouse 信号连接）
- 不动 `grid.tscn` 碰撞盒尺寸（方案 A 作废，拾取整体退役）

## Decisions

### Decision 1：tracker 归属与生命周期

`scripts/hover_tracker.gd`（extends Node2D），由 `game_manager._ready()` 创建并 `add_child`（代码创建，不改 main.tscn 结构），内部通过 `get_parent()` 直接引用 game_manager（不走 `Current.game_manager`，规避跨场景脏引用）。

- 备选：autoload 单例 → 生命周期与战局脱钩，需处理场景切换重置；子节点随战局销毁，天然干净。**选子节点。**
- 备选：并入 game_manager.gd（已 2185 行）→ 继续膨胀，悬停职责不内聚。**独立文件。**

### Decision 2：渲染帧换算，仅索引变化时工作

```gdscript
func _process(_delta):
    var index = _resolve_hover_index()   # Vector2i 或 null（棋盘外/窗口外）
    if index == _hovered_index: return   # 每帧常态开销：一次换算 + 一次比较
    _apply_transition(_hovered_index, index)
```

- `_resolve_hover_index()`：`floori((get_global_mouse_position() - start_pos) / grid_size)` 逐轴计算 + 棋盘范围校验（`0 <= i < _removable_map_vec`）+ 视口可见域校验（鼠标离开游戏窗口时强制视为棋盘外）。
- **不用** `Tools.position_to_grid_index()`：其内部 `Vector2i()` 截断向零取整，棋盘外坐标（负数）会错误折回 0 而判为合法格；tracker 自带 floori 语义，不连带动 tools.gd 影响点击换算调用方。
- 备选：保留物理拾取只把碰撞盒改 16×16 → 死区消失但物理帧延迟、丢格、事件竞争仍在。**方案 B 为用户指定方向。**

### Decision 3：行为矩阵（旧 enter/exit → 新状态迁移）

悬停状态只有四类迁移，覆盖旧代码全部 enter/exit 分支：

| 迁移 | 语义 | 处理 |
|---|---|---|
| valid→valid | 格 A → 格 B | 先应用 A 的"退出语义"，再应用 B 的"进入语义"（与旧事件顺序一致） |
| valid→null | 离开棋盘/窗口 | 应用 A 的"退出语义"（其中"不在棋盘上"条件成立） |
| null→valid | 进入棋盘 | 应用 B 的"进入语义" |
| null→null | 棋盘外移动 | 无操作 |

进入/退出语义按 `Current.mouse_status` 分派（与 `grid.gd` match 分支一一对应）：

| 模式 | 进入语义（对格子 i） | 退出语义（对格子 i） |
|---|---|---|
| default | cursor.show(i)；若 i 格 target 可见且 `attack_animation_finished == 1` → EventBus `show_skill_attack` + `has_attack_grid=true` | 若 `has_attack_grid` → 等 `action_lock` 清除 → EventBus `hide_skill_attack` + `has_attack_grid=false`（带代数守卫，见 Decision 5） |
| reroll_dice / reroll_color / dice_adjust / swap | cursor.show(i)；若 i 格有史莱姆 → attack.show(i)【同步判定，删除旧 0.05s 延迟】 | EventBus `hide_skill_attack` |
| reroll_all / mouse_up / mouse_down / mouse_left / mouse_right | cursor.show(i)；全部格子 attack.show()【仅迁移时执行一次】 | 仅当本次迁移后悬停为 null → 全部格子 attack.hide() |
| add_power | cursor.show(i)；若 i == 英雄格 → attack.show(i) | EventBus `hide_skill_attack` |

无论哪种迁移，tracker 都同步刷新：`Current.grid_index`（null 时置 `Vector2.ZERO`）、`Current.within_grid_area`、cursor 白框切换。

### Decision 4：`Current.slime` 所有权移交 tracker

- 悬停索引变化时在 `Current.all_enemy_array` 中按 `enemy_grid_index == 悬停索引` 查找（n≤20，仅变化时执行）；找到 → `Current.slime = slime`，未找到 → `null`。
- 精英/BOSS tooltip 触发随之迁移：`is_elite or is_boss` → `TooltipManager.show_tooltip_at(slime.global_position + Vector2(-80, -40), TooltipFormatter.format_elite_slime(...))`；离开 → `hide_tooltip()`。字段（`gate_type`/`gate_count`/`dice_point`）直接读史莱姆实例。
- `slime_small.gd` 的 `_on_area_2d_mouse_entered/exited` 删除；`game_manager.gd:418`（回合清理时 `Current.slime = null`）保留不动。
- 旧 `await 0.05s`（等史莱姆事件先后）删除：数学判定无事件竞争。

### Decision 5：`action_lock` 等待的代数守卫

default 模式退出需要等结算完成再隐藏攻击预览。旧实现悬挂协程轮询，且等待期间新格子的 enter 可能已重新 show，恢复后仍执行 hide，误杀新预览（遗留竞争）。新实现：

- tracker 维护 `_preview_generation`（int）：default 进入语义每次 show 预览时 +1。
- 退出语义捕获当前 generation，`await` 轮询 `action_lock`（保留轮询形式，最小改动），恢复后**仅当 generation 未变**才执行 hide。
- 悬停期间史莱姆死亡等导致的引用失效统一用 `is_instance_valid` 校验后清理。

### Decision 6：拾取链路拆除方式

- `grid.tscn`：删除末尾两条 `[connection signal="mouse_entered/mouse_exited" ...]`；Area2D 节点与碰撞盒保留（无其他连接，留作未来扩展，避免无谓的场景结构风险）。
- `slime_small*.tscn`（4 个文件同构）：删除 mouse_entered/mouse_exited 两条连接；**保留** `animation_finished` 两条连接（骰子/动画结算依赖）。
- `main.tscn`：删除 `TileMapLayer/Area2D` 整个子树（四条边界碰撞带唯一用途是置 `within_grid_area=false`，被 tracker 取代），用 Godot 编辑器/MCP 工具操作，不徒手改 1.1 万行文本。
- `grid.gd`：删除 `grid_cmd` 信号与两个悬停处理函数；`game_manager.gd` 删除 `grid_cmd` 连接（`:334`）与 `_on_grid_cmd`（`:1000`）——default 退出统一走 EventBus `hide_skill_attack`（与旧 fallback 分支 `grid.gd:57` 同路径，`skill_system` 已订阅）。

## Risks / Trade-offs

- [行为矩阵漏迁移某模式边角（如 swap 中途取消的框残留）] → tasks 按矩阵逐模式列手测清单；swap/select 框本就是点击驱动，不在本次改动面内，回归清单覆盖确认即可
- [史莱姆死亡瞬间 tooltip/红框残留] → 悬停状态变化与 slime 失效均走 `is_instance_valid` 校验；死亡路径已清 `Current.slime`（`game_manager.gd:418`）
- [main.tscn 节点删除引入意外损坏] → 仅删 TileMapLayer/Area2D 一个子树，编辑器工具操作 + 删除后立刻运行冒烟验证
- [reroll_all 等模式攻击框被其他系统隐藏后不再恢复] → 旧行为本就仅在 enter 时 show，等价；如实测出现，tracker 可在该模式下每次迁移重放 show（矩阵已按此定义）
- [`Current.grid_index` 语义微变：死区内不再闪烁为 ZERO] → 这是修复目标本身；读取方（点击移动/技能瞄准）在死区内读到的值从"ZERO/上一格抖动"变为"确定的相邻格"，实测确认无副作用
- [帧率极低时（<10FPS）悬停跟手性受限] → 换算在渲染帧执行，已是引擎可达的上限；不受物理帧限制

## Migration Plan

1. 新增 `hover_tracker.gd` + `game_manager._ready` 挂载（此刻旧拾取仍在，tracker 与旧链路并行，行为以旧链路为准的观察期）
2. 按行为矩阵验收 tracker 后，拆除旧链路：删 grid/slime 场景 mouse 连接 → 删 grid.gd/slime_small.gd 悬停处理 → 删 main.tscn 边界 Area2D → 删 grid_cmd
3. 冒烟：F6 直跑 main + 完整流程（splash → 选择英雄 → 战斗）各验一遍悬停；逐模式手测清单
4. 回滚：单提交粒度，步骤 2 各删除项独立可 revert；tracker 未挂载时旧链路完全可用

## Open Questions

- 无。行为矩阵以 `grid.gd` 现行代码为唯一事实来源；若手测发现矩阵外行为（历史遗留），按矩阵修正并在变更记录中注明。
