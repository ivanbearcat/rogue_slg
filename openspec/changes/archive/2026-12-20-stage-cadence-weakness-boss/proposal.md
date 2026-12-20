# Proposal

## Why

现行 12 关的精英/BOSS 出场节奏存在结构性冗余：特殊关占 7/12（58%），第 10/11 关是两场无任何差异的孪生精英关，第 7/8 关重播了第 3/4 关已完成的教学配对，而 BOSS 与精英机制同型（boss_id 不驱动任何独有行为，只是数值旋钮）。同时诅咒负担曲线锯齿化（1,1,0,0,1,2,0,1,1,5），与关卡推进无相关。精英/BOSS 需要"负担递增的等距节奏 + 单一终盘高潮 + 物种差异"的重构。

## What Changes

- **关卡节奏重构**（BREAKING，配置结构变化）：精英关移至第 3/6/9 关，随机诅咒抽取数量按 1/2/3 递增（新增精英关配置字段）；BOSS 仅保留第 12 关（混沌王）；去掉额外精英；第 4/8 关转为普通关。
- **封印唯一性**：封印类 debuff（点数封印/骰型封印）同一时间至多存在一条——单次抽取批次内抽中封印后，其余候选排除全部封印条目。
- **精英击杀奖励**：击杀第 3/6/9 关精英额外获得 5/10/15 金币（配置字段驱动），局中即时入账并弹飘字。
- **BOSS 重设计**（BREAKING，行为语义变化）：BOSS 不可被击杀，分数是唯一通关路径；原门槛达成改为"弱点"——该次攻击得分 ×2，并驱散 BOSS 的诅咒，弱点一次性（触发后永久失效，状态入存档）；BOSS 携带常驻固定能力"混沌变换"（每个敌人回合随机将全场史莱姆变色或变点数，二选一，含 BOSS 自身骰子，特效复用现有重掷变换表现）；固定诅咒仅"攻击削弱"（可被弱点驱散）；不再抽取随机诅咒。
- **BGM 改名**：`精英或小BOSS.ogg` → `精英.ogg`、`最终BOSS.ogg` → `BOSS.ogg`（选曲规则不变，仅曲名与常量名更新；"非最终 BOSS"概念随节奏重构退场）。

## Capabilities

### New Capabilities

（无——全部落入既有能力域）

### Modified Capabilities

- `slimes-and-bosses`：精英关诅咒数量改为按关卡配置抽取（1/2/3）并新增击杀金币奖励与飘字；BOSS 史莱姆需求整体重写（不可击杀、一次性弱点 = 得分×2 + 驱散固定诅咒、常驻混沌变换能力含自身、无随机诅咒、无额外精英）；BOSS/精英关卡配置契约字段更新（精英行新增 elite_curse_count、elite_kill_coin；BOSS 行语义改为弱点 + 常驻能力 + 可驱散固定诅咒）。
- `debuffs`：新增封印唯一性约束——随机抽取批次内至多一条封印类条目（与跨关卡不重复抽取并行生效）。
- `platform-meta`：场景 BGM 调度需求中的曲名改为"精英曲 / BOSS 曲"并移除"非最终 BOSS"概念；数据驱动关卡配置需求补充精英关新字段（诅咒数量、击杀金币）。
- `scoring-and-dice`：精英/BOSS 门槛判定需求拆分 BOSS 分支——门槛达成对 BOSS 不再判死，改为触发一次性弱点（本次攻击得分 ×2 为结算末端最终乘区，并驱散 BOSS 固定诅咒）。
- `tooltips`：精英/BOSS tooltip 格式化需求——BOSS 的"击杀条件"行改为"弱点"行（含一次性语义与已失效态显示）。

## Impact

- `config/stage_info.json`：12 关节奏重排（精英 3/6/9、第 4/8 关转普通）、精英行新增 `elite_curse_count`/`elite_kill_coin`、第 12 关字段更新（无随机诅咒、额外精英 0、弱点语义）、金币重排后关卡奖励区间 54～84（现状固定 68，精英全击杀 84、全放走 54）。
- `scripts/game_manager.gd`：精英生成支持按配置抽取多条诅咒 + 封印唯一性过滤 + 击杀金币即时入账与飘字；BOSS 生成改为常驻能力 + 固定诅咒；BGM 路径常量改名（`STAGE_BGM_ELITE_PATH`/`STAGE_BGM_FINAL_PATH`）。
- 新增 `scripts/debuff/chaos_transform_buff.gd`（混沌变换，pre_enemy_turn 时序、ELITE 生命周期、复用 `_execute_slime_reroll` 执行体；BOSS 自身变换走原位换肤不走重生成）。
- `scripts/skill_system.gd`：门槛判定 BOSS 分支（不判死、弱点 ×2、驱散固定诅咒、弱点失效标记）。
- `scripts/autoload/save_manager.gd`：boss 行新增 `weakness_used` 字段（旧档缺省 false）。
- `scripts/tooltip_formatter.gd`、`scripts/ui/help_ui.gd`：弱点文案与已失效态。
- `audio/bgm/`：两曲文件改名（含源格式文件与 .import 重生成）。
- 遗留清理：`game_manager.gd` 中"原精英关 3/6/9"过期注释随本次重构自然转正。
