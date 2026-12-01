# Design: end-settlement-ui

## Context

- `main.tscn:17181` 已有空的 `end_ui` CanvasLayer（`process_mode=2`，`unique_name_in_owner=true`，`visible=false`），无任何脚本引用。
- 胜利收口点：`game_manager.gd:1974-1978`，`run_end ["win"]` 发出后仍继续走 `_set_shop_buff()` 等商店流程；失败点：`game_manager.gd:1428-1432`，`run_end ["fail"]` 后 `get_tree().paused = true`，无 UI。
- 单次得分现状：`Current.once_total_score`（current.gd:118）在每次攻击结算时赋值（skill_system.gd:119），随后被清零（game_manager.gd:1205）；没有任何最大值累积。
- 遥测现状：`telemetry.gd` `_on_run_end` 只写 `{"result": result}`，随后清空 `run_id`/`run_file_path`；`_run_buffs` 缓存本局 buff（`clear_stage_buff` 事件会滤掉非 shop 生命周期的条目）。
- buff 快照问题：`stage_clear` 里记录的 buffs 是当时的 `_run_buffs`，而通关/失败时 `clear_stage_buff` 可能已裁剪清单，运行时 buff 池也不完整。
- 可复用模板：`clear_stage_ui.tscn`（纸底图 + 标题条 + 打字机逐行 + 数字滚动 + 确定按钮）、EffectManager（top_to_bottom/typewriter/label_num_rolling/big_flow，全部 `TWEEN_PAUSE_PROCESS`）。

## Goals / Non-Goals

**Goals:**
- 结算画面（胜利/失败两态）四个节点式 UI，置于 `end_ui` 下，视觉/动效沿用 clear_stage_ui 模板。
- 单次最高得分的运行时累积与 jsonl 落盘。
- 胜利后不再进商店；失败有 UI 收尾。

**Non-Goals:**
- 史莱姆击杀数统计与 jsonl 记录（需求已删除）。
- 结算画面的排行榜、重开一局按钮、成就系统等扩展。
- 遥测信封字段变更（`schema_ver` 保持 1，仅 run_end payload 新增字段）。

## Decisions

### D1: 数据源——buff 用遥测快照，其余读 Current
结算数据取数：

| 统计项 | 来源 | 理由 |
|---|---|---|
| buff 列表 | `Telemetry._run_buffs`（run 级完整清单，含 id/source/acquired_stage） | 运行时 buff 池在过关时被 `clear_stage_buff` 裁剪，不完整；遥测缓存是唯一 run 全量。图标经 `BuffSystem.get_buff_instance(id)` 或 `config/buff.json` 的 `buff_icon` 键映射到 `images/buff_icon/*.png` |
| 总金币 | `Current.total_coins` | 结束时点当前值，信封字段同源 |
| 单次最高得分 | `Current.max_once_score`（新增） | 见 D2 |
| 总得分 | `Current.total_score` | 结束时点当前值 |

备选"结算前从 BuffSystem 枚举实时池"被否决：时间窗口上通关清理事件先于结算画面，会出现少 buff。

### D2: 单次最高得分——Current 新增累积变量，攻击结算处同步
`current.gd` 新增 `max_once_score: int`；在单次得分落定处（skill_system.gd:119 `once_total_score = dice_type_point` 附近的攻击结算收口）执行 `max_once_score = max(max_once_score, once_score)`。
备选"只在 telemetry 内累积"被否决：UI 与遥测双读同一 Current 值，避免两处维护相同逻辑。重开新局时随现有状态重置点一并清零（对齐 run_start 重置链）。

### D3: jsonl 只在 run_end payload 加字段，schema_ver 不动
`_on_run_end` 写 `{"result": result, "max_once_score": Current.max_once_score}`。payload 在 `run_id` 清空前写入（同一函数内先后顺序天然保证）。旧文件解析不受影响（每行独立 JSON，增量字段向后兼容）。
备选 A（每刀发 `attack_settled` 新事件）信息量大但仅为一项统计过重；备选 C（信封加字段）需 bump `schema_ver`，侵入最大。均否决。

### D4: 结算 UI 做独立子场景，实例化挂到 end_ui
新建 `scenes/end_settlement_ui.tscn`（CanvasLayer 根 + `end_settlement_ui.gd`，模式照抄 `clear_stage_ui.gd` 用 `%unique_name` 自持引用——这是项目"子场景化后 main 无法直接 % 引用"的既有解法）。main.tscn 中将其实例化到 `end_ui` 节点下。
复制 clear_stage_ui 的视觉骨架：全屏黑 0.98 Panel → 纸底图（shelves_announcements region 158,110,71,65）→ 标题条 NinePatch（同图 region 154,249,88,22）→ 内容行 → 确定按钮（4 态 atlas）。

### D5: 两态通过 setup(result: String) 注入，不复制场景
`setup(result, stats)` 由 game_manager 在 `run_end` 收口处调用：胜利传标题"通关达成"，失败传失败文案；两态共用布局，仅标题（及可选文案色）不同。触发改用订阅 `EventBus "run_end"`（telemetry 同款模式）而非在 game_manager 硬编码 show/hide，收口逻辑（胜利跳过商店）仍在 game_manager 分支内改。

### D6: 动效序列复用 EffectManager，注意共享状态的串行限制
面板 `top_to_bottom_effect` → 标题/行 `typewriter_effect` → 数值 `label_num_rolling_effect`（金币/最高分/总分）→ buff 图标 `buff_pop_effect` 逐个 → 确定按钮 show。EffectManager 的 typewriter/rolling 用共享成员变量，非并发安全，动效序列用 `await` 串行驱动（与 `_do_stage_clear_effect` 同款写法）。

### D7: buff 图标展示复用 buff_texture.tscn 条目
结算面板内的 buff 行用 `HFlowContainer` + `scenes/buff_texture.tscn` 实例（PanelContainer+TextureRect），tooltip 走现有 `rich_tooltip.gd`/TooltipFormatter 通路，与 buff_ui 区域展示一致。

## Risks / Trade-offs

- [遥测禁用降级时 `_run_buffs` 仍有值但 jsonl 无记录] → UI 数据读内存累积（不受 `_disabled` 影响），仅分析端看不到该 run 数据，属既有可接受降级。
- [`_run_buffs` 是遥测内部变量] → 结算画面读取它属于模块内既有职责（其语义本就是"本 run buff 清单"），如担心边界，可在 telemetry.gd 提供只读 getter；实现时倾向加 getter 而非直接扒私有成员。
- [胜利分支改后需确认商店流程不残留（shop_ui 误显示）] → 任务中为胜利路径加显式验证：胜利画面打开后 shop_ui 保持 hidden。
- [失败时 `clear_stage_buff` 不触发，`_run_buffs` 天然全量；胜利时若在 12 关清理后才开画面也因快照取数而不受影响] → 无需额外处理，但验收用例覆盖"最后一次 clear 后 buff 数量正确"。
- [EffectManager 动效在 `paused=true` 下播放依赖 `TWEEN_PAUSE_PROCESS`，沿用现成实现] → 若结算时 paused 时序与 clear_stage 不同（先暂停再显示），照抄 `_do_stage_clear_effect` 的 while-waited 处理即可。

## Migration Plan

纯新增 + 局部收口修改，无数据迁移。回滚即移除 end_ui 下实例与新累积字段（jsonl 旧数据继续可解析）。

## Open Questions

无——击杀数已明确不做，触发范围（胜/负均显示）与口径已由用户确认。
