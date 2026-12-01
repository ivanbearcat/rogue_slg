# design — fix-stale-debuff-restart

## Context

**双生命周期错位**是根因：`Buff` 实例（`extends Node2D` 但从不 `add_child` 进树）由常驻 autoload `BuffSystem` 的 pipeline 数组持有，活过场景切换；而它创建的 `debuff_texture` 挂在战局场景的 `debuff_container` 下，随场景一起释放。死亡路径没有任何清理（过关路径有 `clear_stage_buff` 在场景存活时收口），旧实例的引用在下一局 `game_manager._ready` → `clear_run_buffs()` → `clear_buff()` → `debuff_texture.queue_free()` 时踩雷。

**时序保证**：重开路径经过 `SceneTransition` 多帧转场（铺帘→等就绪→拉帘），保证新战局 `_ready` 执行时旧场景早已释放，悬空窗口必然存在。

**副作用审计结论**（探索期已完成，作为方案 C 安全性依据）：全部 69 处 `clear_buff` 实现（含基类与 .bak）的副作用仅三类——恢复 Current 快照值、重置实例自身状态、释放贴图（仅 debuff 侧）；无信号连接/断连、无跨系统副作用。正面 buff 均不释放贴图。

## Goals / Non-Goals

**Goals:**

- 消除死亡/退出后重开的 `previously freed instance` 报错
- 消除旧局"恢复"逻辑对新局状态的污染（fragile 防御值边缘案例）
- 对未来清理路径提供单点防御（不新增散落的逐点检查）

**Non-Goals:**

- 不重构 buff 实例的归属模型（不改成场景持有/随场景销毁的大改）
- 不动过关清理路径（`clear_stage_buff` / `clear_elite_buff`）的现有行为
- 不处理 buff 实例悬空的 `game_manager` 引用本身（当前所有清理代码路径实测不触碰它；收口验证不引入新触碰）

## Decisions

### D1：`clear_run_buffs()` 改为静默丢弃（主修复）

新局进入时只做：遍历清空各 pipeline 数组 + 清空 `_initialized_buff_ids`，**不调用**旧实例的 `clear_buff()`。依据：run 边界上 `Current.reset_run_state()` 已恢复 boot 默认值，旧局"恢复"语义在新局无意义（恢复成旧局快照反而是污染）；贴图已随旧场景死亡，无需释放。

- 备选一：继续调用 `clear_buff()` 并依赖守卫（仅方案 B）——报错消除但防御值污染仍在，且"新局 reset 先行、旧局恢复后写"的顺序耦合脆弱（现有重置链注释表明这种顺序防御是有意为之、依赖行序的，再多一层隐式依赖不可取）
- 备选二：buff 实例改为随场景销毁、cleanup 全走 `_exit_tree`——涉及归属模型重构，波及面大，超出本变更

### D2：`Buff` 基类统一释放辅助方法（纵深防御）

基类新增释放辅助（内聚 `is_instance_valid(debuff_texture)` 守卫，无效时静默跳过），16 个 debuff 脚本将 `debuff_texture.queue_free()` 改为调用该辅助。依据：`clear_buff()` 存在多个调用入口（关卡级、run 级、未来可能的 ONCE 生命周期），单点收口防止任何入口在节点已死时崩溃。

- 备选一：16 个文件各自内联 `is_instance_valid` 守卫——改动量相同但检查逻辑散落 16 处，未来调整要改 16 处
- 备选二：`set_buff` 统一改走基类创建入口并 `tree_exited` 置空引用——16 个文件的创建代码也要改，且置空后脚本里的 `queue_free()` 仍会对 null 报错（null 实例调用同样炸），还得配 null 检查，双重改动不划算

### D3：临时文件清理

删除 `scripts/game_manager.gd~RFebb08ad9.TMP`（编辑中断遗留的同文件旧快照，无引用）。

## Risks / Trade-offs

- [run 边界跳过 `clear_buff()`，若未来某个 buff 的清理逻辑含 run 边界必需的副作用（如断连外部信号）将被跳过] → 现状审计确认无此类副作用；在 `clear_run_buffs` 处留注释说明语义边界；tasks 中含收口检查项
- [16 个 debuff 文件的机械替换可能漏改或改错] → 变更模式完全一致（一行替换），grep `debuff_texture.queue_free()` 收口验证为零残留
- [静默跳过可能掩盖未来的新问题（静默失效）] → 跳过仅发生在"节点已随场景释放"的场景树事实之下，此时释放动作本无意义；不引入额外日志噪音

## Migration Plan

纯代码行为修复，无数据迁移。单次合入，回滚即恢复原 `clear_run_buffs` 行为。

## Open Questions

（无——审计已在探索期完成，方案 C 的前置条件已确认成立）
