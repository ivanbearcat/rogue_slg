## Context

这是一个Godot roguelike SLG游戏，核心玩法包括：回合制战斗、史莱姆生成与击杀、能量系统、升级系统。当前存在3个BUG影响游戏平衡。

**当前状态**：
- 关卡切换流程：`_on_stage_clear_button_pressed()` → `_clear_all_slimes()` → `_pre_create_slime()` → 新关卡开始
- 能量增加流程：击杀能量史莱姆 → `slime_small.gd` 中 `Current.power += 1`（无上限检查）
- 攻击结算流程：`skill_attack()` → 等待升级完成 → `_apply_hp_damage()` → `_turn_process()`
- 升级流程：`add_exp()` → `_check_and_level_up()` → `Current.player_hp += 1` → 显示升级UI

## Goals / Non-Goals

**Goals:**
- 修复关卡切换时预生成史莱姆数量错误
- 修复能量突破上限
- 修复升级加血与扣血顺序

**Non-Goals:**
- 不改变能量系统的整体设计（max_power仍由buff控制）
- 不改变升级系统的经验值计算逻辑
- 不改变史莱姆生成的核心算法

## Decisions

### 决策1：关卡切换史莱姆重置

**问题**：`_on_stage_clear_button_pressed()` 中调用 `_clear_all_slimes()` 清空了 `_slime_create_array`，但随后 `_pre_create_slime()` 读取 `Current.slime_create_num` 时，该值仍为上一关后期回合的6（因为 `_turn_process` 中 `Current.slime_create_num = 6` 在8-10回合被设置）。虽然 `_on_stage_clear_button_pressed` 设置了 `Current.count_round = 0`，但 `_pre_create_slime()` 本身不重置 `slime_create_num`。

**方案**：在 `_on_stage_clear_button_pressed()` 中，在 `_clear_all_slimes()` 之后、`_pre_create_slime()` 之前，显式重置 `Current.slime_create_num = 3`。

**替代方案**：在 `_pre_create_slime()` 内部每次都重置——但这会破坏 `_turn_process` 中8-10回合翻倍的逻辑，因为 `_turn_process` 是先重置为3再条件设为6。

**选择理由**：在关卡切换处重置最安全，与 `_turn_process` 中的逻辑一致（每回合开始也重置为3）。

### 决策2：能量上限约束位置

**问题**：`slime_small.gd` 中 `Current.power += 1` 没有上限检查。

**方案A**：在 `current.gd` 的 `power` setter 中增加上限约束 `power = mini(v, max_power)`。
**方案B**：在 `slime_small.gd` 中改为 `Current.power = mini(Current.power + 1, Current.max_power)`。

**选择方案A**：在setter中统一约束是防御性编程的最佳实践。所有对 `power` 的赋值都会被约束，不会遗漏。当前setter已经有UI更新逻辑，加入上限约束是自然扩展。

**注意**：当前setter中没有 `mini(v, max_power)` 的约束，只有 `v == max_power` 时禁用按钮的UI逻辑。需要在setter开头加入 `_power = mini(v, max_power)` 来替代直接赋值。

### 决策3：升级加血与扣血顺序

**问题**：当前流程是：攻击击杀史莱姆 → `add_exp()` → `_check_and_level_up()` → `Current.player_hp += 1`（升级加血）→ ... → `_apply_hp_damage()`（场上扣血）。升级加血在扣血之前，导致玩家多回血。

**方案**：将 `_check_and_level_up()` 中的 `Current.player_hp += 1` 移到 `_apply_hp_damage()` 之后执行。

**具体实现**：在 `_check_and_level_up()` 中，将HP增加逻辑记录下来但不立即执行，而是在 `skill_attack()` 和 `_on_turn_button_pressed()` 中，在 `_apply_hp_damage()` 之后手动增加HP。

**替代方案**：将 `_apply_hp_damage()` 移到 `add_exp()` 之前——但这会改变游戏语义，因为扣血应该基于击杀后的场上史莱姆数量，而击杀动画和经验获取是同时发生的。

**选择理由**：保持"先扣血再加升级血"的语义最符合游戏设计意图。具体做法是在 `_check_and_level_up()` 中不直接加HP，而是设置一个标记 `_pending_level_up_hp`，在 `_apply_hp_damage()` 之后统一应用。

## Risks / Trade-offs

- [Risk] 修改 `power` setter 可能影响其他地方对 power 的赋值 → Mitigation: setter 中 `mini(v, max_power)` 只会阻止超过上限，不会影响正常范围内的值。`power -= 1` 的消耗逻辑不受影响。
- [Risk] 升级HP延迟应用可能在极端情况下导致玩家先被扣血至0再回血 → Mitigation: `_pre_hero_turn_begin()` 中检查 `player_hp <= 0` 判定游戏失败，需要确保升级HP在判定之前应用。
- [Risk] 关卡切换重置 `slime_create_num` 可能与buff加成冲突 → Mitigation: buff加成在 `_turn_process` 中每回合重新计算，关卡切换时重置为基础值3是正确的。
