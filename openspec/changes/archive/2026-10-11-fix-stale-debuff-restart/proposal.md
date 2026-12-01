# fix-stale-debuff-restart

## Why

玩家带着 debuff 死亡后点击"再玩一次"，新战局 `_ready` 的重置链调用 `BuffSystem.clear_run_buffs()` → 旧 buff 实例 `clear_buff()` → `debuff_texture.queue_free()`，而该贴图已随旧战局场景释放，报错 `Cannot call method 'queue_free' on a previously freed instance`。同一问题也会污染新局状态：旧 debuff 的"恢复"逻辑（如 fragile 将 `Current.player_defense` 恢复为旧局快照值）会在新局 reset 之后执行，且防御值之后无人重设。"退出到 splash 再开局"路径同理受影响。

## What Changes

- `BuffSystem.clear_run_buffs()` 语义改为"静默丢弃"：不再调用旧 buff 实例的 `clear_buff()`（新局 `Current.reset_run_state()` 已兜底恢复 boot 默认值，旧局"恢复"在新局语义上无意义且有害）；仅清空 pipeline 数组与 `_initialized_buff_ids`。贴图节点已随旧场景释放，无需（也不应）触碰
- `Buff` 基类新增统一释放辅助方法（内聚 `is_instance_valid` 守卫），16 个 debuff 脚本的 `clear_buff()` 释放贴图改为调用该辅助方法，防止未来任何清路径在贴图已释放时崩溃（纵深防御）
- 清理仓库遗留临时文件 `scripts/game_manager.gd~RFebb08ad9.TMP`

## Capabilities

### New Capabilities

- `buff-run-cleanup`: run 级 buff 清理（死亡重开 / 退出重开 / 新局进入）的清理语义：新局清理 SHALL 为静默丢弃而非执行旧实例的恢复逻辑，且 SHALL NOT 触碰已随旧场景释放的展示节点

### Modified Capabilities

（无——`debuff-texture-scene` 规范的是共享贴图场景资源加载与降级行为，本变更不改变其需求；`data-driven-buff-pipeline` 规范的是注册/时序/家族查询 API，`clear_run_buffs` 的 run 级清理语义未被任何现有能力覆盖）

## Impact

- `scripts/autoload/buff_system.gd`：`clear_run_buffs()` 语义拆分
- `scripts/buff/buff.gd`：新增释放辅助方法
- `scripts/debuff/*.gd`（16 个文件）：释放贴图改调基类辅助方法
- 连带修复：fragile 在死亡重开后将新局防御污染为旧局快照值的边缘问题（由语义拆分一并消除）
- 行为兼容性：过关路径（`clear_stage_buff` / `clear_elite_buff`）保持现状不动，恢复语义仅在 run 级清理中停用
