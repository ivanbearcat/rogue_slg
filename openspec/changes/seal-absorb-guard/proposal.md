# Proposal

## Why

封印系 debuff（点数封印/骰型封印）的"增量吸收"语义目前只靠回合边界时序清扫兜底：同一边界内 ELITE 封印先归零、ALWAYS 累加型 buff（如随机蜕变）后掷点，增量会穿透封印落在计分板显示值与倍率配置表上，直到下一个边界才被吸回。玩家实测：封印：同顺生效期间同顺显示 6% 且结算按 6% 计分（应为 0），且每次重置回合重建封印实例时弹出假性 "-6%" 飘字。`debuffs` 域「封印系参数化条目」已成文要求吸收语义，此为实现欠账；写入侧无统一守卫，未来新增累加型 buff/debuff 会复发。

## What Changes

- `BuffSystem` 新增封印态查询与吸收入口：按目标（骰型/点数）判定是否处于封印态；处于封印态时增量直接并入活动封印实例的记账值，不触碰显示值与倍率配置表（即吸收即时生效，不再依赖下一次边界清扫）。
- 累加型写入者改为经该入口写入（骰型倍率类：random_type_boost / drop_type_boost / kill_score_empower / evolution_overlord 倍率掷点；点数基础分类：random_base_boost / drop_base_boost / kill_base_boost / evolution_overlord 点数掷点）。完整写入者清单与取舍在 design.md 定稿。
- 卡牌效果（`_apply_card_effect` 对倍率/基础分的写入）与负向写入者（dice_decay）同口径纳入守卫。
- 附带收益：封印实例在重置回合/读档重建时 `set_buff` 的归零写入不再产生非零 delta，重置路径的假性 "-6%" 飘字随根因消失（恢复路径静音兜底由并行的直接修复落地，见 design 依赖说明）。

## Capabilities

### New Capabilities

（无——bug 修复不新建能力）

### Modified Capabilities

- `debuffs`：「封印系参数化条目」需求澄清吸收的即时性——封印期间（含同一边界内后置时序 buff/debuff 与回合内写入）产生的增量 SHALL 即时吸收进记账值，显示值与倍率表列保持归零，不出现"穿透显示/穿透计分"窗口。

## Impact

- `scripts/autoload/buff_system.gd`：新增封印态查询与吸收入口（按实例注册表检索活动封印）。
- `scripts/buff/`：random_type_boost / drop_type_boost / kill_score_empower / evolution_overlord / random_base_boost / drop_base_boost / kill_base_boost 等累加型写入路径。
- `scripts/game_manager.gd`：`_apply_card_effect`（卡牌对倍率/基础分的写入口径）。
- `scripts/debuff/`：dice_decay（负向基础分写入）。
- 行为变化：封印生效期间被封印目标一律按 0 显示、按 0 计分（当前实现存在穿透窗口）；掷点数值不丢失——并入记账值，封印清除时归还。
- 不改数据目录结构、不改存档格式（封印记账 `data` 已随存档持久化）；不改 `combat-and-turns` 重置回合规格（其违反项由并行直接修复处理）。
