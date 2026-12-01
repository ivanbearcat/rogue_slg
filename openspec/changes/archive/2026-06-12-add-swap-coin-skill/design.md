## Context

当前金币技能系统通过 `coin_skill_system.gd` 统一处理，每个技能有唯一的 `coin_skill_id`，既是 EventBus 事件名也是 `Current.mouse_status` 状态名。激活流程为：点击按钮 → `CursorManager.change_cursor()` 切换鼠标 → `EventBus.event_emit()` 触发技能逻辑 → 点击目标后触发 `{id}_clicked` 事件 → 执行并消耗。

现有的目标选择机制（`grid.gd` 的 `target`/`attack` 蓝框/红框 + `CursorManager._input()` 左键触发 `_clicked`）只支持单次选择。交换技能需要两次选择，这是核心挑战。

史莱姆的颜色不是属性而是场景实例类型（4个不同 .tscn），位置交换意味着两个史莱姆互换 `position`，颜色和点数随实例移动。

## Goals / Non-Goals

**Goals:**
- 新增 `swap` 金币技能，允许玩家选择2个史莱姆互换物理位置
- 实现两阶段目标选择交互，符合现有技能系统的视觉语言（蓝框/红框/自定义光标）
- 第1个选中史莱姆上方显示选中标记图标
- 交换时两个史莱姆同时移动到对方位置，1秒完成，可穿越障碍
- 动画期间禁止玩家操作
- 全流程支持 ESC/右键取消
- 包含精英/BOSS史莱姆作为可选目标

**Non-Goals:**
- 不改变现有技能的交互模式
- 不实现交换后的回退/撤销功能
- 不实现三阶段或更多阶段的选择
- 不为选中标记做复杂动画（仅显示/隐藏）

## Decisions

### D1: 两阶段状态变量放在 `coin_skill_system.gd`

**选择**：在 `coin_skill_system.gd` 中新增 `_swap_first_target: Slime` 变量追踪第一阶段选择。

**替代方案**：
- A) 在 `Current` autoload 中新增状态 → 污染全局状态，且交换是技能内部逻辑
- B) 新建独立脚本 → 增加文件复杂度，且现有所有技能逻辑都在 `coin_skill_system.gd`

**理由**：现有 `_dice_adjust_target` 已经在 `coin_skill_system.gd` 中作为技能内部状态存在，保持一致。

### D2: 交换动画使用 Tween 而非 target_position

**选择**：使用 `create_tween()` 并行 tween 两个史莱姆的 `position` 属性，持续1秒。

**替代方案**：
- A) 使用 `target_position` + `_process()` → 速度太慢(15*delta)且会被A*碰撞阻挡
- B) 直接赋值 `position` 无动画 → 体验差

**理由**：Tween 保证精确1秒完成、可穿越障碍、且不依赖A*寻路系统。动画期间设 `Current.action_lock = true` 禁止操作。

### D3: 选中标记用 Sprite2D 子节点（方式A）

**选择**：在4个史莱姆场景的 Area2D 下新增 `selected_marker` Sprite2D 子节点，默认隐藏。

**替代方案**：
- B) 代码动态创建 → 不用改场景但不够直观，且需管理节点生命周期

**理由**：用户选择方式A，且与现有 `warning`/`dice`/`animated_sprite_2d` 等子节点模式一致。

### D4: 选中标记图标复用 icon.svg

**选择**：使用项目根目录的 `icon.svg` 作为临时选中标记图标，放置在史莱姆上方偏移位置。

**理由**：用户指定。后续可替换为专门的选中标记美术资源。

### D5: 光标复用 mouse_target.png

**选择**：`CursorManager.change_cursor()` 中 `swap` 映射到 `mouse_target.png`。

**理由**：用户指定，且与 `reroll_dice`/`reroll_color`/`dice_adjust` 等目标选择技能一致。

### D6: 技能费用 cost=2, shop_cost=4

**选择**：使用费用2，商店费用4。

**理由**：交换是精准位置操控，比重掷单骰子(2)同级灵活度但影响范围更大，比吹风(3)更精准但影响范围更小。2是合理中间点。

## Risks / Trade-offs

- **[两阶段状态泄漏]** → 如果第一阶段选中后技能被其他操作中断（如回车结束回合），`_swap_first_target` 可能残留。Mitigation：在 `reset_cursor()` 和回合结束时清除 `_swap_first_target`，确保选中标记隐藏。
- **[交换动画期间操作]** → 1秒动画期间 `action_lock=true`，但右键/ESC事件由 `CursorManager._input()` 处理，不受 action_lock 影响。Mitigation：动画期间额外设置 `Current.mouse_status = "default"` 禁止技能点击事件触发，动画结束后恢复。
- **[A*碰撞不同步]** → 交换后两个史莱姆位置变了但 A* solid 点可能未更新。Mitigation：动画结束后调用 `game_manager.reset_astar_solid()`。
- **[精英/BOSS门槛位置变化]** → 交换后精英/BOSS史莱姆位置变了，不影响门槛检查（门槛基于攻击范围而非位置）。无风险。
