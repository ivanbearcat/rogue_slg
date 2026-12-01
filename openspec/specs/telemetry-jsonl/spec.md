# telemetry-jsonl 规格

## Purpose

将战局遥测数据以 JSONL 事件流落盘：每局一个文件、逐事件一行，为结算画面与数据分析端提供完整、可解析、崩溃安全的战局记录。

## Requirements

### Requirement: 事件流 JSONL 落盘
系统 SHALL 将战局遥测数据以 JSON Lines 格式逐事件一行写入 `user://telemetry/run_<yyyyMMdd_HHmmss>_<runid8>.jsonl`(每局一个文件,追加写)。每行 MUST 包含公共信封字段:`schema_ver`、`event`、`ts`、`device_id`、`run_id`、`stage`、`round`、`coins`、`hp`、`score`。

#### Scenario: 每个事件即时落盘
- **WHEN** 任意遥测事件被触发
- **THEN** 对应 JSON 行立即追加到当前 run 的文件并关闭文件句柄,不依赖退出时机 flush

#### Scenario: 公共信封完整
- **WHEN** 任意事件行被写入
- **THEN** 该行包含全部信封字段,且 stage/round/coins/hp/score 取自触发时刻的 Current 状态

### Requirement: run 生命周期记录
系统 SHALL 在英雄确认进入战局时产生 `run_start` 事件(含所选英雄),并在失败或胜利时产生 `run_end` 事件(含 result)。新 run MUST 生成新的 run_id 与新文件。

#### Scenario: 正常一局
- **WHEN** 玩家在选人画面确认后经过若干关并最终失败
- **THEN** 该 run 文件首行为 run_start,末尾出现 run_end(result="fail")

#### Scenario: 胜利一局
- **WHEN** 玩家通过第 12 关
- **THEN** 该 run 文件出现 run_end(result="win")

#### Scenario: 崩溃容忍
- **WHEN** 游戏在 run 中途崩溃退出
- **THEN** 已写入的事件行保持有效(每行独立 JSON),分析端可将无 run_end 的文件识别为中断局

### Requirement: 关卡结算记录
系统 SHALL 在每关开始时产生 `stage_start` 事件(含目标分、等级、经验、血瓶数),并在过关时产生 `stage_clear` 事件。`stage_clear` MUST 包含:本关用时(duration_sec)、使用回合数(rounds_used)、金币收入分解(coins_earned: 固定/HP奖励/最高骰奖励)、当前 buff 清单(含来源与获得关数)、本关金币技能使用明细(含使用回合)、本关血瓶使用次数。

#### Scenario: 过关记录完整
- **WHEN** 玩家达成目标分过关
- **THEN** 产生 stage_clear,其中 duration_sec、rounds_used、coins_earned 三项分解、buffs 列表、coin_skills_used 列表均非缺失字段

#### Scenario: 每关开始有起点记录
- **WHEN** 玩家进入第 N 关(N≥2,经商店过渡)
- **THEN** 商店关闭、新关目标分设置后产生 stage_start

### Requirement: 商店与消费记录
系统 SHALL 记录关键消费与获取事件:`shop_tx`(buff 购买 / 金币技能购买 / buff 刷新,含类型、物品 id、实际价格)、`buff_acquired`(含 buff/debuff id 与来源 shop/elite/boss/stage)、`coin_skill_used`(含技能 id,以玩家点击收口为准,含替换后的技能)、`potion_used`。

#### Scenario: 购买 buff
- **WHEN** 玩家在商店花费金币购买一个 buff
- **THEN** 产生 shop_tx(tx_type="buff_buy", item_id=buff_id, price=折后实际价格)与 buff_acquired(source="shop")

#### Scenario: 使用金币技能
- **WHEN** 玩家点击并确认生效一个金币技能
- **THEN** 产生 coin_skill_used 事件,携带该技能的 coin_skill_id

#### Scenario: 精英/BOSS 施加 debuff
- **WHEN** 精英或 BOSS 关卡生成并施加 debuff
- **THEN** 每个被施加的 debuff 产生一条 buff_acquired(source="elite"/"boss")

### Requirement: 只存配置 id 与 schema 版本
记录 MUST NOT 内嵌 buff/金币技能/关卡的名称或数值明细,只引用配置 id(`buff_id`、`coin_skill_id`、`stage_num`);每行 MUST 携带 `schema_ver` 常量(初始 1),后续字段演进 MUST 递增该版本。

#### Scenario: schema 演进兼容
- **WHEN** 未来为记录新增字段
- **THEN** 新旧行通过 schema_ver 区分,旧数据无需迁移即可继续解析

### Requirement: 落盘失败静默降级
遥测写盘失败(磁盘满、权限等)SHALL NOT 影响游戏运行:首次失败时记录一次警告,之后禁用遥测写入,不重复报错、不阻塞游戏流程。

#### Scenario: 磁盘写入失败
- **WHEN** 某次事件写盘抛出错误
- **THEN** 游戏流程不受影响,输出一次警告后后续事件不再尝试写盘

### Requirement: run_end 记录单次最高得分
系统 SHALL 在 `run_end` 事件的 payload 中记录本局单次最高得分（`max_once_score`），该值 SHALL 为本局所有单次得分中的最大值，且 MUST 在 run 结束清空引用前写入对应 JSON 行。

#### Scenario: 正常一局带有最高得分
- **WHEN** 一局结束（胜利或失败）产生 `run_end` 事件
- **THEN** 该 JSON 行包含 `max_once_score` 字段，值等于本局内曾达到的最大单次得分

#### Scenario: 无得分局
- **WHEN** 玩家整局未产生任何单次得分即结束
- **THEN** `max_once_score` 为 0 且该字段不缺失
