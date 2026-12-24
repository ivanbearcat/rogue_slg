# Design

## Context

封印系 debuff 的吸收语义现由 `type_seal_buff` / `point_seal_buff` 的"set_buff 记账归零 + process_buff 边界清扫 + clear_buff 归还"实现。清扫只在回合边界（pre_hero_turn ELITE 时序）执行一次，而管线处理顺序为 ONCE → STAGE → ELITE → ALWAYS：同一边界内 ALWAYS 时序的累加型 buff 掷点落在清扫之后，穿透两处存储直到下一边界；回合内写入（升级卡牌）同样存在穿透窗口。`BuffSystem` 现有查询 API（is_buff_registered / get_buff_instance / get_buffs_by_tag）均按 buff_id/标签检索，没有"按封印目标检索"的能力。背景与动机见 proposal.md。

## Goals / Non-Goals

**Goals:**

- 封印期间对被封印目标的任何增量**即时**并入活动封印实例的记账值，显示值与倍率表列保持归零（含同边界后置时序掷点与回合内写入）。
- 提供统一的封印态查询/吸收入口，未来新增累加型写入者有单一遵守路径。
- 不改存档格式（记账 `data` 结构不变，旧档兼容）；不改规格数据目录。

**Non-Goals:**

- 不改 `combat-and-turns` 重置回合域的任何行为（重置飘字的恢复静音兜底属并行直接修复，见决策 D4）。
- 不重构封印脚本本身的记账/归还实现（只在其外层加写入守卫）。
- 不处理"封印期间存档/读档"以外的新持久化需求（记账已随存档走）。

## Decisions

**D1 写入时守卫，而非调整清扫时序。**
备选：把封印清扫挪到 ALWAYS 之后（或边界末尾追加一次清扫）。否决理由：只堵得住"同边界掷点"一类，回合内写入（升级卡牌对倍率/基础分的改写）仍有穿透窗口；且依赖管线时序的隐式约定，未来新增时序会再次破防。写入时守卫与 spec「即时吸收」文本一致，且与写入点一一对应、审计直观。

**D2 入口放在 BuffSystem，只做"封印分支"，未封印路径保持调用方原实现。**
新增两个查询 + 两个吸收入口（点数/骰型两族存储结构不同：基础分单值 vs 倍率表整列）：

- `is_point_sealed(point: int) -> bool` / `is_type_sealed(type: String) -> bool`
- `absorb_base_delta(point: int, delta: int) -> bool` / `absorb_type_delta(type: String, delta: int) -> bool`

封印态：增量并入活动封印实例记账（点数并入基础分记账值；骰型并入倍率表记账整列每一档），返回 true，调用方不再触碰 Current/倍率表。未封印：返回 false，调用方走原有写入路径（Current 写 + `_update_multiplier_dict` 同步）。不放 BuffSystem 全包所有写入的理由：改动面最小、每处写入点的 diff 语义清晰（"先问封印、否则原样"），避免入口成为新的单点真相而重写既有计分口径。
活动封印实例的检索：扫描 ELITE/STAGE 管线中的封印类实例（按脚本类与 `data.disabled_types`/封印列表匹配目标），复用既有管线遍历惯例；封印唯一性规格保证同窗口至多一条，若检出多条打印告警并取首条。

**D3 写入者全量清单（proposal 遗留清单在此定稿）。**
骰型倍率：random_type_boost(+6)、drop_type_boost(+6)、kill_score_empower(+3)、evolution_overlord(+1)。点数基础分：random_base_boost(+2)、drop_base_boost(+2)、kill_base_boost(+1)、evolution_overlord(+1)。负向：dice_decay（每 3 只史莱姆全点数 −1）。卡牌：`_apply_card_effect`（percent 与 score 目标）。其余已核对不写两处存储（预览/重置面板写显示值属展示口径，受既有「预览重置不破封印」场景约束，不纳入）。

**D4 与已落地直接修复（重置飘字静音兜底 + 配置回退）的关系。**
假性 "-6%" 飘字根因 = 显示值被穿透成 6 → 重置重建封印时 `set_buff` 写 0（6→0 非零 delta 经 setter 弹字）。直接修复已在工作区落地：恢复全程静音窗口（`_restore_run_from_save`）压住飘字文本、`_find_save_config` 回退查原始配置修跨关购买消失。本 change 落地后显示恒 0，写 0→0 无 delta，飘字随根因消失；静音窗口仍作为兜底保留（防未来新写 0 路径），两者不冲突、无依赖先后。

**D5 设值族操作在封印态下跳过。**
卡牌效果中 set / swap / copy_from / set_to_max / set_to_avg 是"覆盖"语义，与"增量吸收"语义冲突（无自然 delta，且覆盖记账值会让清除时归还出被改写的值）。决策：封印态下此类效果对被封印目标**不生效**（跳过该条效果）；add / sub / mul 按 delta 吸收（mul 的 delta = 记账值 × (k−1)，逐档计算）。当前卡牌配置中 percent 目标仅用 mul，score 目标存在设值族——按本决策兜底。

**D6 快照锚定类型稳定：restore 不得原地改写快照行（顺带发现项并入）。**
根因 = `_export_shop` 存货架行活引用（`buff_rows: [gm.shop_buff_1, ...]`）+ `_restore_shop_from_data` 对 `buff_price` 的 int 归一化原地写入共享行对象 → 活体快照行 `5.0 → 5` 类型漂移（值相等、行为无感，但快照不再是不可变单一来源，严格锚定断言失效——由 reset_turn_test 新增跨关用例捕获）。方案：**池摄入归一**——战局 `_ready` 顶部对 `buff_json_data` 全行 `buff_price` 归一 int（`_find_save_config` 回退命中行同样归一，tooltip/后续消费口径一致）；共享引用架构保持不变，快照行先天 int → 恢复写回成为无内容变化的无害写入 → 严格锚定成立。金币技能行非池行（导出时已 `duplicate(true)`），采用**导出副本归一**（`coin_skill_shop_cost` int）。落盘数值表示 int 化（等值）：SAVE_VERSION 不变，旧档解码后由恢复路径既有归一化兜底。
否决案 1（导出副本化 buff_rows）：快照 int 副本 vs 池 float 原行深度相等失配 → 回填把副本重复入池（同一 buff 可占两货架位）、锁定排除失效。
否决案 2（恢复路径去原地化）：镜像移除与锁定排除依赖 `shop_buff_X` 与池行同引用/同型，解耦需连带改多处相等语义，爆炸半径大于收益。

## Risks / Trade-offs

- [漏改写入者导致个别路径仍穿透] → tasks 按写入者清单逐项列验收；回归用例覆盖各时序掷点、卡牌写入、负向 debuff 三类。
- [设值族跳过被视为"卡牌变弱"] → 行为变化显式记录于本文件与规格场景；发生频率低（需同时满足封印生效 + 抽到针对被封印目标的设值卡）。
- [mul 逐档 delta 的取整误差] → 沿用 `_modifiy_value` 的 roundi/maxi(0) 口径，与未封印路径一致。
- [多封印并存（未来配置放宽）] → 入口对多封印打印告警并取首条；规格「封印唯一性」仍为唯一真值源。
- [池行归一遗漏未来新增入口] → 摄入归一收口在 _ready 单点 + 回退命中行归一；tasks 验收含"池全行 buff_price 为 int"断言。
- [锚定断言收紧后误报] → 收紧以两用例实际通过为验收；漂移消除前维持宽容比较（直接修复已引入 `_snap_equal`，任务 5.3 收紧后移除）。

## Migration Plan

两条修复线（封印吸收守卫 / 快照锚定类型稳定）可合并提交或各自单 commit；回归用例随线落地。无存档迁移（记账 data 结构不变，快照行数值表示 int 化且旧档解码兼容）；回滚即 revert，无残留状态。

## Open Questions

（无）
