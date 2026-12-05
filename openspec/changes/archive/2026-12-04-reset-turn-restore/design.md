# Design: reset-turn-restore

## Context

现状三条事实决定了方案形态：

1. **撤回移动是纯位置撤销**（`game_manager.gd` `_on_undo_move_button_pressed`）：恢复移动时拍的 `undo_snapshot`（英雄+史莱姆位置/格子索引）并回滚 `total_score`/毛收入累计器，其余一切不回滚。
2. **回合边界已存在全量内存快照**：`SaveManager.capture()` 在每个敌人回合结束后拍 `_snapshot`（run 级状态 + 棋盘实体 + buff 注册行 + 商店），`get_last_snapshot()` / `apply()` / 战局侧 `_restore_run_from_save()` 均为现成链路，读档路径已保证"停在我方回合可操作、赋能图标同步、灌入无演出副作用"。
3. **快照时点有缺口**：当前 `_capture_turn_boundary()` 在 `do_pre_hero_turn_buff` **之前**调用，且 `BuffSystem.do_buff` 内部是 `await buff.process_buff()`（异步）——直接复用该快照做重置会把回合前 buff 的效果（如移动力加成）冲掉。

## Goals / Non-Goals

**Goals:**

- 重置回合 = 回合边界快照的内存级整体恢复，单一快照同时服务存档与重置
- 快照时点收敛为"玩家真实可操作那一刻"（回合前 buff 完成之后）
- 门控简化为"玩家回合 && 未攻击"，锁外响应，不限次
- 移动时快照机制整体退役（`undo_snapshot`、`pre_move_*` 族字段）

**Non-Goals:**

- 不新增快照格式、不写字段级回滚清单、不做关卡级重置、不给重置加成本或次数限制、不改敌人回合流程
- 不改动存档加密/落盘/坏档处置链路（重置路径不落盘、不读文件）

## Decisions

### D1. 复用回合边界快照做恢复，而非扩展字段级快照

重置回合直接把 `SaveManager.get_last_snapshot()` 喂给现成读档恢复路径（`_restore_run_from_save`，剥离落盘/读档 I/O）。

- **为何不选字段级扩展（备选 A）**：80+ buff 中任何在玩家回合内改状态者都需人工记入快照清单，漏一个就是下一个"X 没有返还"；且半恢复（如恢复金币不恢复骰面）会打开刷资源漏洞（无限重掷）。快照整体恢复天然原子。
- **附带收益**：未来任何新状态只要进了存档快照，重置回合自动覆盖；快照完整性由既有存档测试守护。恢复逻辑只有一份（读档=重置共用），不复制第二份。

### D2. 快照时点移到回合前 buff 之后（含等待收口）

`_capture_turn_boundary()` 全部 5 处调用点成对调整：`emit do_pre_hero_turn_buff` → `await wait_for_buff_finish()` → `capture` → 启用回合按钮。等待收口沿用攻击路径对 `do_pre_enemy_turn_buff` 的既有惯例（`wait_for_buff_finish()` 轮询 buff 锁）。

- **为何不选"另抓第二份重置专用快照"（备选 b2）**：两份快照语义必然漂移（哪个时点、谁维护），且存档本身也更该是"玩家可操作那一刻"的状态（读档续玩不应丢失回合前 buff 的移动力加成）。
- **代价**：存档内容时点变化是行为级变更——规格 delta 与 `test/scripts/save` 的时点断言同步更新。

### D3. 恢复入口与门控

- 新增重置回合 handler：门控 `turn == "hero_turn" && !is_attacked` 且 `action_lock == false && public_lock_array 为空` 才执行；锁内按下无状态变化（与现有按钮惯例一致）。
- `_update_undo_move_button_state` 重写为重置回合门控：`is_moved` 不再参与（"只嘲讽未移动"也可重置）；玩家回合开始不再禁用/清空任何快照。
- 无变化时按下 = 恢复到相同状态（快照与当前一致），不做脏标记检测，避免再引入一套维护面。

### D4. 字段退役遵循成对修改纪律

`pre_move_position` / `pre_move_grid_index` / `pre_move_total_score` / `pre_move_score_earned` 从 `reset_run_state()` / `export_run_state()` / `apply_run_state()` 三处同步移除（互引注释同步更新）；`undo_snapshot` 及移动时快照赋值、旧撤回执行逻辑一并删除。旧档兼容依赖既有惯例：apply 侧 `data.get` 缺键兜底，旧档多出的字段自然被忽略。`grids_moved_this_turn`、`is_moved` 等运行时标记保留（疾风系计分等仍在用）。

### D5. 文案集中改

帮助项 key `reset_move` → `reset_turn`（`help_ui.gd` 字典文案改写为全量恢复语义），按钮 label（战局场景内）、主界面按键图例、`locale/translations.csv` 与 `locale/mt/*.json`（10 语言）同步；源文本即翻译 KEY，改源文本即改全部语言的查表键。

## Risks / Trade-offs

- [恢复路径重建英雄与史莱姆节点，回合中触发的引用悬挂（悬停追踪、当前选中史莱姆、tooltip、按钮 label 引用）] → 读档路径已有同款清理与 `refresh_all_ui` 收口，悬停状态契约含实例失效自动清理；重置后逐项验证并纳入回归测试。
- [`wait_for_buff_finish` 收口依赖 buff 登记锁，若存在不登记锁的回合前 buff，快照会拍到中间态] → 测试阶段以"快照含回合前 buff 效果"场景验证；发现遗漏补登记（与攻击路径同标准）。
- [重置频繁触发棋盘重建的性能开销] → 棋盘规模小（7×7、在场实体有限），读档路径已在续玩场景验证过；不预先优化，实测超预期再议。
- [b1 使存档测试中"capture 时点/内容"断言失效] → 时点断言随 b1 更新，作为本 change 的第一梯队任务先行落地。
- [重置成为常驻的全量回退工具，难度曲线变宽] → 有意的设计取舍（用户拍板：不限次、无成本）；原子回滚保证刷资源循环无收益（喝血瓶再重置，血量同样回到回合初）。

## Migration Plan

实施顺序：① b1 时序调整 + 存档测试更新 → ② 恢复入口 + 门控/按钮 → ③ 字段退役 → ④ 文案与翻译 → ⑤ 重置回合回归测试。①②逻辑耦合（无 b1 的重置会冲掉回合前 buff 效果），同批验证。回滚：任务粒度独立可退；字段退役后旧档读入不受影响（缺键兜底），无数据迁移负担。
