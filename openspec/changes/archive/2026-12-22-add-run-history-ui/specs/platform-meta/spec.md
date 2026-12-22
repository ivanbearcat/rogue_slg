# Spec Delta

## MODIFIED Requirements

### Requirement: 遥测 JSONL 事件流

战局遥测 SHALL 以 JSONL 逐事件一行落盘（每局一个文件，按时间戳与 run 标识命名），每行携带公共信封（schema 版本、事件名、时间戳、设备标识、run 标识、关卡、回合、金币、生命、得分）并即时写盘。事件覆盖：英雄确认进入战局（run_start，含所选英雄）与局终（run_end，含胜负结果、本局单次最高得分与本局总得分——总得分与结算画面同口径——以及本局总金币（毛收入，与结算画面同口径）与本局 buff/debuff 获得清单（id、来源、获得关））；每关开始（stage_start，含目标分等）与过关（stage_clear，含本关用时、回合数、金币收入分解（关卡/血瓶/骰型/击杀）、当关 buff 清单、金币技能使用明细、血瓶使用次数）；关键消费与获取（商店交易：类型/物品 ID/实际价格；buff 获得：ID 与来源 shop/elite/boss/stage；金币技能使用；血瓶使用）。记录 SHALL 只存配置 ID 不内嵌名称或数值明细；写盘失败 SHALL 静默降级（警告一次后禁用遥测，不阻塞游戏）。中途崩溃时已写入事件行保持有效（每行独立 JSON）。

#### Scenario: 正常一局事件链

- **WHEN** 玩家确认进入战局、历经多关后失败
- **THEN** 文件首行为 run_start，末尾为含失败结果、单次最高得分、本局总得分、本局总金币与本局 buff 清单的 run_end，各关 stage_start/stage_clear 与消费事件逐行落盘

#### Scenario: 磁盘写失败降级

- **WHEN** 某次写盘失败
- **THEN** 游戏流程不受影响，输出一次警告后不再尝试写盘

## ADDED Requirements

### Requirement: run 文件保留上限

遥测 run 文件（run_*.jsonl 命名的每局事件流文件）SHALL 设保留上限：新 run 开始时 SHALL 仅保留最近 50 个 run 文件（含新局文件），更旧的删除；遥测目录内非 run 文件（如设备配置）SHALL NOT 被修剪。

#### Scenario: 超限修剪

- **WHEN** 已有超过 50 个 run 文件后开始新的一局
- **THEN** 修剪后目录内 run 文件数量不超过 50（含新局文件），最旧的被删除

#### Scenario: 未超限不动

- **WHEN** run 文件数量未超上限时开始新的一局
- **THEN** 不删除任何既有 run 文件

#### Scenario: 非 run 文件保留

- **WHEN** 修剪执行时遥测目录内存在设备配置等非 run 文件
- **THEN** 这些文件保持原样，不随修剪删除
