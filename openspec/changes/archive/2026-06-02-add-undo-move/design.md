## Context

当前玩家回合流程：idle → move → 移动完成(is_moved=true) → 选择技能攻击 → end。移动前可右键/ESC取消回idle，但移动完成后位置锁定，无法撤回。玩家若移动到不佳位置，只能硬着头皮攻击或结束回合，挫败感强。

当前 `do_post_hero_move_buff` 事件在移动后触发，但**目前无任何buff注册此类型**，因此暂无需回滚具体buff效果。设计需要为未来可能出现的 post_hero_move buff 预留回滚能力。

现有取消UI先例：`cancel_replace_button`（替换技能取消）、`cancel_direction_button`（方向选择取消）。

## Goals / Non-Goals

**Goals:**
- 允许玩家在移动后、攻击前撤回移动，恢复到移动前位置
- 回滚移动后触发的buff副作用（当前为空操作，预留接口）
- 新增UI按钮，放置在血瓶按钮和回合结束按钮之间
- 不限制撤回次数
- 与现有状态机(idle/move/end)无缝集成

**Non-Goals:**
- 不支持攻击后撤回（攻击是真正的commitment point）
- 不支持金币技能的撤回（金币技能是独立系统）
- 不改变现有移动前右键取消的行为
- 不添加移动预览/攻击范围预览功能

## Decisions

### 1. 位置保存策略：在 Current 中存储移动前快照

**选择**：在 `Current` autoload 中新增 `pre_move_position: Vector2` 和 `pre_move_grid_index: Vector2`，在 `game_manager.hero_move()` 计算路径前保存。

**理由**：
- `Current` 是全局状态单例，所有系统都能访问
- 与现有 `is_moved`、`is_attacked` 等状态变量放置一致
- 保存时机在 `hero_move()` 中最合理——此时已确认是有效移动，而非进入move状态时（可能只是选中英雄）

**替代方案**：在 `move.gd` 的 `enter()` 中保存 — 不合适，因为进入move状态不一定移动，只是显示移动范围。

### 2. Buff回滚策略：记录total_score差值并恢复

**选择**：在 `do_post_hero_move_buff` 触发前后记录 `total_score` 差值，撤回时扣回差值。为buff扩展 `undo_buff()` 接口（当前无注册buff，暂不实现具体undo）。

**理由**：
- 当前无注册 `post_hero_move` buff，最简方案是记录分数差值
- 未来如果有buff需要复杂回滚（如修改hero_movement），可扩展 `undo_buff()` 方法
- 族主(overlord)乘法也在 `do_post_hero_move_buff` 管线中，记录差值可一并回滚

**替代方案**：为每个buff实现 `undo_buff()` — 过度设计，当前无此需求。

### 3. 撤回按钮的UI位置和样式

**选择**：在血瓶按钮和回合结束按钮之间新增 `undo_move_button`，使用 TextureButton + Label 组合，与血瓶按钮UI风格一致。文字暂用"撤回移动"。

**理由**：
- 三个按钮在同一行形成操作区：血瓶(恢复) | 撤回(重试) | 回合结束(提交)
- 与血瓶按钮风格一致，视觉统一
- 使用 unique name `%undo_move_button` 方便代码引用

### 4. 撤回后状态机恢复

**选择**：撤回时调用 `hero.hero_state_machine.transition_to("idle")`，恢复英雄到idle状态，重新显示移动范围。

**理由**：
- idle是move的前置状态，回到idle后玩家可重新点击英雄进入move
- 与移动前右键取消的路径一致（move → idle）
- `exit()` 时的 `hide_move_range` 信号已在 move.gd 中处理，无需额外清理

### 5. 撤回按钮的启用/禁用控制

**选择**：在 `Current` 的 `is_moved` setter 中控制按钮状态。`is_moved == true && is_attacked == false` 时启用，其余时候禁用。

**理由**：
- `is_moved` 和 `is_attacked` 的setter已在 `Current` 中触发UI更新
- 集中控制比分散在多处设置更可靠
- 敌人回合期间 `turn != "hero_turn"` 也可作为额外守卫

## Risks / Trade-offs

- **[未来buff回滚不完整]** → 当前无注册buff，风险为零。未来新增 `post_hero_move` buff时，需同步实现 `undo_buff()` 或在撤回逻辑中处理。**缓解**：在 `buff_system.gd` 中添加注释说明此约束。
- **[撤回按钮误触]** → 玩家可能不小心点撤回。**缓解**：撤回操作可再次移动到原位（无限撤回=可逆），无永久损失。
- **[coin_skill_move 交互]** → 金币技能移动是独立路径（`coin_skill_move.gd`），撤回按钮不应影响。**缓解**：撤回按钮仅在普通移动后(`is_moved==true`)且未攻击时启用，金币技能走不同逻辑。
- **[A* 路径重建]** → 撤回后 `astar` 的 solid 点需要重置。**缓解**：`_pre_hero_turn_begin()` 中已有 `reset_astar_solid()`，撤回时也可调用。
