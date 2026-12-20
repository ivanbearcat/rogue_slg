# Tasks

## 1. 配置与资产

- [x] 1.1 重排 `config/stage_info.json`：精英 3/6/9（`elite_curse_count` 1/2/3、`elite_kill_coin` 5/10/15）、第 4/8 关转普通（`reward_coin` 3）、第 12 关移除随机诅咒数量、`boss_extra_elites` 0；验证：读取配置直调断言 12 行类型/字段与缺省兜底（精英行缺字段回退 1/0）
- [x] 1.2 BGM 文件改名：`audio/bgm/精英或小BOSS.ogg`（含源格式）→ `精英.ogg`、`最终BOSS.ogg`（含源格式）→ `BOSS.ogg`；验证：文件存在、打开编辑器后 `.import` 重生成、试听可用
- [x] 1.3 `game_manager.gd` 常量改名 `STAGE_BGM_ELITE_PATH`/`STAGE_BGM_FINAL_PATH`，`pick_stage_bgm_path` 合并"非最终 BOSS"分支为精英分支并更新注释，修正第 922 行附近"原精英关 3/6/9"过期注释为新节奏；验证：直调 `pick_stage_bgm_path` 断言 普通/精英/最终关/缺省 四类映射

## 2. 随机诅咒批量抽取与封印唯一性

- [x] 2.1 新增批量抽取包装：循环调用 `_pick_random_debuff` + 批内封印过滤（按 `point_seal_*`/`type_seal_*` 前缀识别，抽中后候选排除全部封印条目），不改 debuff.json 结构；验证：函数级测试——3 条批次抽中封印后剩余候选不含任何封印条目、非封印条目照常
- [x] 2.2 `_spawn_elite_slime` 按关卡配置 `elite_curse_count` 循环施加（缺省 1），批量入口统一；验证：第 3/6/9 关冒烟——debuff 栏分别出现 1/2/3 个图标且跨关不重复

## 3. 精英击杀奖励

- [x] 3.1 门槛击杀分支按 `elite_kill_coin` 即时直加本局金币余额（不经 `count_add_coins` 结算累计器），合并飘字"精英击杀！ +N[金币图标]"（复用现有精英击杀 float 通道）；验证：第 3 关击杀精英断言金币余额 +5 且飘字出现
- [x] 3.2 确认击杀金币流入既有金币收入口径（stage_clear 结算展示与遥测金额包含击杀币）；验证：过关结算页金币收入数值含本关击杀币

## 4. BOSS 生成改造

- [x] 4.1 `_spawn_boss_slime`：随机诅咒与额外精英循环保留通用性但当前配置为 0 时自然跳过；按配置注册混沌变换能力脚本；验证：第 12 关冒烟——BOSS 带"攻击削弱"与"混沌变换"图标，无随机诅咒、无额外精英
- [x] 4.2 生成时记录 BOSS 固定诅咒的 buff 实例引用（供弱点按实例驱散，不走全局清除）；验证：实例可按 ID 查询、随存档行恢复后引用重建有效

## 5. 混沌变换能力

- [x] 5.1 新增 `scripts/debuff/chaos_transform_buff.gd`（pre_enemy_turn 时序、severity boss、ELITE 注册）：`process_buff` 每回合随机二选一（变色/变点）批量变换全场史莱姆（直调 `_execute_slime_reroll` 执行体绕过玩家豁免入口），public_lock + 完成计数等待模式照抄史莱姆混沌；验证：函数级——注入固定选择断言模式与执行对象集合（含 BOSS 自身）
- [x] 5.2 BOSS 自身原位变换：变色走 `slime_small.gd` 族色贴图原位映射、变点走骰面帧替换，不重生成实例；验证：变换后断言 `is_boss`/门槛/弱点状态不变、外观族色或点数已变
- [x] 5.3 变换常驻与存档：能力随 ELITE 管线存读；验证：存档→读档后能力图标在场、下一敌方回合照常执行（弱点驱散后同样照常——断言驱散未波及）

## 6. 弱点结算

- [x] 6.1 `skill_system` 门槛判定分支：`is_boss` 门槛达成不入死亡名单，改为本次攻击得分 ×2（结算末端乘区、走申报演出）+ 按实例驱散固定诅咒 + 置 `weakness_used`；验证：第 12 关冒烟——门槛达成攻击得分翻倍入账、"攻击削弱"图标消失、BOSS 存活
- [x] 6.2 一次性语义：`weakness_used` 后再达成无翻倍无驱散、BOSS 骰子照常计分；验证：二次达成断言得分无 ×2、诅咒保持已驱散态
- [x] 6.3 存档链：`save_manager` boss 行新增 `weakness_used`（旧档缺省 false）、读档恢复、确认进"重置回合"快照口径；验证：弱点命中后存读等值保持失效、旧版存档加载不报错且按未触发处理

## 7. tooltip 与帮助文案

- [x] 7.1 `tooltip_formatter.format_elite_slime` 弱点分支（"弱点："句式 + 一次性说明）与失效态（灰色"弱点已失效"替换条件行），`hover_tracker` 传入实例 `weakness_used`；验证：悬停断言未触发/已触发两态文本与配色
- [x] 7.2 帮助界面"精英/BOSS 击杀可提前清除 DEBUFF"条目改写为"精英击杀可提前清除 DEBUFF；BOSS 不可击杀且弱点达成（得分 ×2）可驱散其诅咒"并登记翻译表；验证：语言切换后帮助 tooltip 各配置语言查表命中

## 8. 集成冒烟

- [x] 8.1 全链冒烟：3/6/9 生成与诅咒数量、精英击杀金币、12 关变换循环（连续 3 回合二选一执行）、弱点全流程（达成→×2+驱散→失效→再达成无效）、读档四路径（新开局/读档/弱点命中后存读/变换后存读）；验证：冒烟脚本全部通过 + 手工完整一局
- [x] 8.2 BGM 调度回归：普通/精英/最终关选曲、精英在场动态切换与击杀回常规、最终关守卫不切换；验证：既有 bgm 路由测试按新曲名更新后通过

## Workflow follow-up

- 归档前先执行 `openspec sync` 把五个 delta 并入主 spec（项目规则：归档不得跳过 sync）。
- Archive the change after the project's review requirements are satisfied.
- Verify the archived result.
