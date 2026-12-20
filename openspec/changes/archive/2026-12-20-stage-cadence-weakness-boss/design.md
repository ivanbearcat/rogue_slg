# Design

## Context

现行实现：`stage_info.json` 为 12 关配置（特殊关 3/4/7/8/10/11/12）；`_spawn_elite_slime`/`_spawn_boss_slime` 各自硬编码"1 条随机诅咒"与额外精英循环；`_pick_random_debuff` 为 run 级去重的单条抽取入口；`clear_elite_buff` 全局清除 ELITE 管线（5 时序 × 4 生命周期的 pipelines 结构）；门槛达成在 `skill_system` 中统一走死亡名单（精英/BOSS 同路径）；重掷执行体 `_execute_slime_reroll` 已有变色（queue_free 重生成场景、保点数）与变点（保色换骰面）两条路径，且入口 `slime_reroll` 对精英/BOSS 豁免（design D3 遗产）；tier 形象由 `slime_small.gd` 按 `is_elite/is_boss` 运行时换装（族色贴图原位映射，见已归档变更 2026-12-18-new-elite-boss-slime-appearance）。动机与行为契约见 proposal 与五个 delta spec。

## Goals / Non-Goals

**Goals:**

- 节奏落位：精英 3/6/9（诅咒 1/2/3、击杀金币 5/10/15），BOSS 仅 12 关，额外精英退场
- BOSS 物种分化：不可击杀 + 一次性弱点（×2 + 驱散固定诅咒）+ 常驻混沌变换（含自身）
- 封印唯一性、精英击杀即时金币与飘字、BGM 曲名与常量改名
- 全部新参数走 `stage_info.json`（数据驱动，不改代码即可调参）

**Non-Goals:**

- 不做存档迁移（缺字段兜底即可，见 Migration）
- 不动英雄技能、计分核心、普通史莱姆生成与移动规则
- 不引入 severity 三级分层（封印唯一性已覆盖 RNG 翻车风险，见 D2 备选）
- 不新增遥测事件类型（击杀金币计入既有金币收入口径）

## Decisions

**D1 关卡配置结构与金币口径**：`stage_info.json` 重排为普通(1,2,4,5,7,8,10,11) + 精英(3,6,9) + BOSS(12)。精英行新增 `elite_curse_count`（缺省 1）、`elite_kill_coin`；第 12 关 `boss_curse_count` 移除、`boss_extra_elites: 0`，守门人/变色龙 BOSS 行退役为普通行。关卡结算奖励不做递增重排（维持普通 3 / 精英 5 / BOSS 15），递增由击杀奖励承担——总盘从固定 68 变为 54～84 区间，中位 ≈ 现状，杀与不杀形成真实经济决策。备选"精英结算 5/7/9 递增"被否：与击杀奖励功能重叠，两套递增互相稀释。

**D2 批量抽取与封印唯一性**：`_pick_random_debuff` 保持单条语义不变，新增批量包装（循环调用 + 批内封印过滤）：抽中任一封印类条目后，剩余候选排除 `point_seal_*` 与 `type_seal_*`。封印识别按 debuff_id 前缀判定，不改 debuff.json 结构（封印条目已参数化，动结构违背"契约化数据目录、仅特殊机制单列"纪律）。备选 severity 三级分层被否：字段扩展 + 池重分类成本高，唯一性一条过滤即消除"3 连骰型封印"翻车。

**D3 精英击杀即时金币**：击杀金币不走 `count_add_coins`（那是过关结算累计器），击杀瞬间直加本局金币余额并弹飘字；飘字复用"精英击杀！"float 通道，文本合并为"精英击杀！ +N[金币图标]"（避免双 float 叠排队列）。遥测不新增事件类型，金币流入既有 stage_clear 金币收入口径。

**D4 BOSS 不可击杀与弱点结算**：`skill_system` 门槛判定分支——`is_boss` 时门槛达成不入死亡名单，改为：记录本次攻击 ×2 乘区（走申报演出，作为结算末端最终乘区）→ 按 ID 驱散 BOSS 固定诅咒实例 → 置 `weakness_used`。驱散 SHALL NOT 调用全局 `clear_elite_buff`（会连混沌变换一起清）：生成 BOSS 时记录其固定诅咒的 buff 实例引用，弱点命中按实例移除。×2 与 attack_weaken(-15%) 为乘法可交换，无顺序歧义；score_ceiling 不可能在场（BOSS 无随机诅咒），"末端乘区"契约仅为未来兜底。`weakness_used` 挂 boss 实例并随存档持久化（boss 行新增字段，旧档缺省 false）。

**D5 混沌变换能力**：新脚本 `scripts/debuff/chaos_transform_buff.gd`（`debuff_type: pre_enemy_turn_buff`、`severity: boss` 防误入随机池），以 ELITE 生命周期注册——自动获得"击杀/过关清除"之外的自然常驻语义，且随存档恢复免费。`process_buff` 照抄 `slime_chaos_buff` 模式（public_lock + 逐只 await + 完成计数）：每回合 `pick_random(["color","point"])` 二选一。普通史莱姆直调 `_execute_slime_reroll` 执行体（绕过 `slime_reroll` 入口豁免——该豁免面向玩家途径，BOSS 能力是新增类别，不与 D3 遗产冲突）；**BOSS 自身必须原位变换**：变色走 `slime_small.gd` 族色贴图原位映射，变点走骰面帧替换——不走 queue_free 重生成（新实例会丢 `is_boss/gate_type/weakness_used`，破坏读档与弱点）。时序沿用现有敌方回合管线顺序（pre_enemy_turn buffs → 精英/BOSS 移动），无需新时序点。

**D6 BGM 改名**：文件 `精英或小BOSS.ogg` → `精英.ogg`、`最终BOSS.ogg` → `BOSS.ogg`（连同源格式文件；.import 开编辑器重生成）；常量改名 `STAGE_BGM_ELITE_PATH`/`STAGE_BGM_FINAL_PATH`（旧名 `STAGE_BGM_BOSS_PATH` 将指向精英曲，名实必须分离）；`pick_stage_bgm_path` 的"非最终 BOSS"分支随节奏重构合并为精英分支。选曲规则本身不变。

**D7 tooltip 与文案**：`format_elite_slime` 增加弱点分支（is_boss → "弱点："句式 + 一次性说明；`weakness_used` 为真 → 灰色"弱点已失效"替换条件行），`hover_tracker` 传实例状态；帮助界面"精英/BOSS 击杀可提前清除 DEBUFF"条目改写为"精英击杀可提前清除 DEBUFF；BOSS 不可击杀且弱点达成（得分 ×2）可驱散其诅咒"。

## Risks / Trade-offs

- [BOSS 自身变换误走重生成路径会丢标记/门槛/弱点状态，读档与弱点双双损坏] → 变换脚本内对 BOSS 走独立原位分支 + 冒烟覆盖"生成/读档/弱点命中/变换后读档"四路径
- [弱点驱散若图省事调用全局清除会连常驻能力一起清，终盘被"白嫖"] → 按实例驱散 + 冒烟断言弱点命中后下一敌方回合变换照常执行
- [旧存档跨节奏读取（旧档存于已退役的 10/11 精英关或 12 关旧 BOSS 规则）] → 不迁移：10/11 关按现配置（普通）跑，场上 elite 标记史莱姆按标志恢复不受关卡类型影响；12 关 BOSS 按新规则跑，`weakness_used` 缺省 false；门槛字段缺失已有重掷兜底
- [金币上限 84 造成商店通胀] → 纯配置参数（`elite_kill_coin`），遥测可观测后单点调参，不动代码
- [BOSS 每回合全场变换的演出时长（场上 ~6-10 只逐只 await）] → 复用混沌的批量 lock 模式（同波骰子音只播一组的既有纪律沿用），实测超 2s 再引入并行分段
- [一次性弱点与"重置回合"叠加刷弱点] → 重置回合恢复到回合边界快照，`weakness_used` 已在快照口径内随实体状态回滚/恢复——实现时确认弱点标记进快照链（与门槛字段同路径）

## Migration Plan

无存档迁移：新字段全部缺省兜底（`elite_curse_count` 缺省 1、`elite_kill_coin` 缺省 0、`weakness_used` 缺省 false、`boss_curse_count` 缺省 0）。资产改名一次性完成（git mv + 编辑器重导入）。回滚策略：revert 代码 + 恢复 `stage_info.json` 与音频文件名即可，无数据残留。

## Open Questions

（无——节奏、诅咒数量、BOSS 套装、驱散语义、BGM 命名均已在探索会话拍板。）
