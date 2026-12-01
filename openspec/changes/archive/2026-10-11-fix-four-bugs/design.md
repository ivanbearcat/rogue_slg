## Context

运行时诊断（godot game_eval 插桩 + 游戏日志）已确认四项根因：

1. **封印失效（BUG2）**：`scenes/debuff_texture.tscn:3` 引用已删除的 `res://images/enemy_icon/current_score_down.png` → 场景 parse error → `SceneManager.create_scene("debuff_texture")` 失败 → `point_seal_buff.gd:8` 后续语句中断（buffer.data 空、未注册管线、分值未清0、攻击照常得分）。该场景为全部 debuff 共享，属系统性资源断链。
2. **刷新按钮样式回退（BUG1）**：`.tscn` 默认文本为图片样式 `[img=24]refresh.png[/img] [img=16]coin.png[/img] 1`（用户在第1关手动设置），但每次商店打开执行 `game_manager.gd:2254` 的 `buff_refresh_cost = 1` 及免费刷新、付费抬升都会触发 setter 重写为 `tr("换一批[img=14]coin.png[/img]%d")` 文本样式 → 第2关起样式回退。
3. **0金币免刷被禁（BUG3）**：`current.gd:279` 仅按 `v < buff_refresh_cost` 禁用刷新按钮，未检查 `Current.zero_coin_refresh_times`（运行时复现：coins=0 + 免刷1次 → disabled=true）。
4. **回退重叠（BUG4）**：`hero_move()`（`game_manager.gd:1128-1130`）只快照英雄 position/grid_index/total_score；`skill_system.skill_move()` 可在移动后把史莱姆平移进英雄"移动前原位"；`_on_undo_move_button_pressed`（`game_manager.gd:1340`）仅回滚英雄 → 与该史莱姆重叠。

约束：Godot 4.7 / GDScript；关卡不重建场景（商店与战场同场景常驻）；费用逻辑与存档结构不变。

## Goals / Non-Goals

**Goals:**
- 全关卡商店刷新按钮统一为图片样式且费用/免刷逻辑不变
- 免刷次数>0 时刷新按钮在任何金币下可用
- 封印系 debuff 语义完整生效（清0、不得分、可与展示节点解耦）
- 撤回移动升级为全量回合位置快照恢复
- 封印账本简化，消除累积错账风险

**Non-Goals:**
- 不重构 BuffSystem / 管线时序
- 不修改费用数值曲线（仍是刷新后 +1）
- 不清理翻译表中残留的"换一批"key（留待后续本地化清洗）
- 不处理其他 debuff 的独立语义（仅共享场景链路）

## Decisions

**D1. debuff_texture.tscn 直接修资源引用（而非加防御分支）**
将第3行 ext_resource 指向存在的贴图（如 `res://images/debuff_icon/point_seal.png`；该 texture 初始化值无实际意义，`set_buff()` 第9行会立即用 debuff 自身图标覆盖）。同时删除 TextureRect 上对它的引用依赖解读——保留 TextureRect 结构。
替代方案（放弃）：给 `create_scene` 加 null 兜底 + try/catch 式语义保障。防御可以让 spec 的"加载失败不中断语义"成立，但会把断链长期藏住。最终：修引用为主，`point_seal_buff.set_buff()` 不额外加兜底（YAGNI；若未来再断链会立刻表现为可见错误）。
> 权衡注记：specs 中"加载失败不得中断语义"的 scenario 靠 D1 保证引用存在间接达成；本设计选择不加运行时防御，理由是项目现有 debuff 脚本同构、加兜底会引入分叉差异。

**D2. 刷新 label setter 文本与 .tscn 用户样式逐字节一致**
```gdscript
buff_refresh_rlabel.text = "[img=24]res://images/ui_icon/refresh.png[/img]   [img=16]res://images/ui_icon/coin.png[/img] %d" % cost
```
不含 tr()（新文本无可翻译语义词）。翻译表残留 key 不清理（Non-Goal）。免费/付费分支的 %d 取值沿用现状（0 / buff_refresh_cost）。

**D3. 禁用判断前置免刷检查（current.gd）**
```gdscript
if Current.zero_coin_refresh_times <= 0 and v < game_manager.buff_refresh_cost:
```
点击路径（`_on_buff_refresh_button_pressed`）已有免刷分支，无需改。

**D4. 回退快照容器与恢复点**
- `current.gd` 新增 `undo_snapshot`（Array[Dictionary]）：每项 `{node, position, grid_index}`，[0] 为英雄。
- `hero_move()` 在现有 3 行快照处同时写入：英雄一项 + `Current.all_enemy_array`（有效实例过滤）全部史莱姆，另存 `pre_move_position/grid_index/total_score`（保留，别处引用不断）。
- `_on_undo_move_button_pressed`：遍历快照恢复 position + grid_index，随后 `reset_astar_solid()`、清空快照。
- 关卡/回合边界清洗：`reset_run_state()` 与 `_pre_hero_turn_begin()` 的按钮重置点顺带清空快照，防止跨回合残留 stale 恢复。
替代方案（放弃）：只增记录"新增占用网格"的差量回滚——差量需要理解技能/生成路径全集，复杂度高于全量快照且易漏（能量史莱姆会在回合开始生成）。

**D5. point_seal 账本简化**
`set_buff()`：`data[key] = 当前值`（一次性记账）→ 清0。`process_buff()`：仅 `Current.set(key, 0)`（幂等清零，不再累加 Current 现值进账本）。`clear_buff()`：有 key 则恢复并删除。消除多回合累积/顺序交错错账。

**D6. TMP 残留文件不动**：`scripts/game_manager.gd~RFebb08ad9.TMP` 为编辑器临时残留，不属本次变更。

## Risks / Trade-offs

- **[全量快照恢复可能受玩家干预] 存在，但范围受限** — 撤回条件 `is_moved && !is_attacked && hero_turn` 限制窗口极短（英雄回合内未攻击前），快照期间史莱姆不会自行移动（敌方移动在回合结束才发生）。能量史莱姆在 `_turn_process` 生成，同样在快照之外。
- **[account-style 其他封印类 buff（type_seal 等）账本同构] 不在本次改** — `type_seal_buff.gd` 同样存在累积记账风格，若确认存在同一错账模式可后续复用 D5；本次仅修用户实测的 point_seal，避免扩散影响。
- **[i18n] 翻译表残留"换一批"key 未清理** — 无功能性影响；后续本地化清洗时一并处理。
- **[发票式回归] 刷新 label 样式由"逻辑重写"根除** — setter 内不再调用 tr()，任何路径触发赋值都产出一致样式；无更多分支。

## Migration Plan

单次提交内完成；旧状态无迁移（快照变量运行时内存态，下回合/下局自动重建）。回滚 = revert 提交。

## Open Questions

无。四项根因均已在运行时实证，无需延迟决策。
