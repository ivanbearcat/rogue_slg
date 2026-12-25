# Spec Delta

## MODIFIED Requirements

### Requirement: BOSS 史莱姆

关卡类型为 BOSS 的关卡开始时 SHALL 按该关配置生成 1 只 BOSS 史莱姆（随机空格、随机颜色与点数）：生成数据 SHALL 以 run 选中的 BOSS（`Current.selected_boss`）查 BOSS 注册表取得（见 BOSS 关卡配置契约需求；选中值或条目缺失时回退该关 boss_id 对应条目，仍缺失回退默认：同对/同顺随机、需 3 骰、无固定诅咒）；以所选 BOSS 的独立精灵表呈现（区别于普通史莱姆的身体贴图，四族色变体保持，无描边高亮）；生成时按该条目施加固定诅咒（从全量 debuff 数据按 ID 查找，不限严重度池）并注册该条目配置的常驻能力，以 ELITE 生命周期注册并显示"BOSS 出现！"提示；SHALL NOT 抽取随机诅咒、SHALL NOT 生成额外精英（条目配置除外）。BOSS 不可被击杀：门槛达成不判死（弱点结算见 scoring-and-dice 域），不存在击杀演出与击杀清除；移动行为与精英一致，其骰子始终参与计分并计入在场结算口径，实体与能力直至过关清除。

#### Scenario: 按配置生成

- **WHEN** BOSS 关开始且 run 选中的 boss_id 在注册表中命中条目
- **THEN** BOSS 史莱姆按该条目的弱点门槛、固定诅咒与常驻能力生成，形象使用该条目配置的精灵表，不施加随机诅咒、不生成额外精英

#### Scenario: 配置缺失回退

- **WHEN** 生成 BOSS 时选中值未命中条目且关卡行 boss_id 对应条目缺少门槛字段
- **THEN** 门槛从默认类型集随机选取且需 3 骰，不施加固定诅咒

#### Scenario: 门槛达成不判死

- **WHEN** BOSS 的弱点门槛在攻击中被达成
- **THEN** BOSS 不死亡、不播死亡动画，按弱点规则结算（见 scoring-and-dice 域）

#### Scenario: BOSS 击杀清除诅咒

- **WHEN** BOSS 的弱点达成（原击杀条件：门槛满足且需包含自身）
- **THEN** BOSS 不死亡，其固定诅咒（攻击削弱）被驱散、弱点置为已失效；混沌变换等常驻能力不受影响

#### Scenario: 每回合随机移动

- **WHEN** 敌人回合处理 BOSS 移动
- **THEN** 从四方向随机选一，目标为空且在界内则移动 1 格，否则原地不动

#### Scenario: 生成与读档即新形象

- **WHEN** BOSS 史莱姆生成或从存档恢复（boss 标志为真）
- **THEN** 显示选中 BOSS 对应的族色精灵表形象，无紫色描边高亮

### Requirement: BOSS 关卡配置契约

BOSS 专属数据以 BOSS 注册表（config/ 下 boss_info.json）为唯一真值源，按 boss_id 键控，每个条目 SHALL 包含：独立精灵表名、弱点门槛骰型（boss_gate_type，五骰型之一）、弱点门槛骰数（boss_gate_count）、固定诅咒 debuff ID 列表（boss_fixed_curses）、常驻能力 debuff ID 列表（boss_abilities）、随机诅咒数量（boss_curse_count，缺省 0）、额外精英数量（boss_extra_elites，缺省 0）。关卡配置文件的 BOSS 关配置行 SHALL 携带 boss_id 作为兜底；BOSS 的生成、弱点驱散与读档重建 SHALL 统一按 run 选中的 boss_id 查注册表取数（见 BOSS 史莱姆需求），SHALL NOT 混用其他来源。精英关配置行 SHALL 包含：随机诅咒数量（elite_curse_count，缺省 1）与击杀金币（elite_kill_coin）。普通关配置行 SHALL NOT 包含上述字段（或生成时忽略）。当前唯一 BOSS 为混沌王（表名带 chaos 前缀、弱点门槛同顺 3 骰、固定诅咒攻击削弱且可被弱点驱散、常驻能力混沌变换、无随机诅咒、无额外精英）；当前精英关为第 3/6/9 关（诅咒 1/2/3、击杀金币 5/10/15）。攻击削弱（attack_weaken）作为 BOSS 专属固定诅咒 SHALL 标记为 boss 严重度，SHALL NOT 进入普通随机池。

#### Scenario: 守门人配置

- **WHEN** 第 4 关开始（守门人已随节奏重构退役为普通关）
- **THEN** 不生成 BOSS，按普通关流程进行，不施加固定诅咒

#### Scenario: 混沌王配置

- **WHEN** 第 12 关（混沌王）开始
- **THEN** 生成弱点门槛为同顺 3 骰的 BOSS，施加固定诅咒攻击削弱（可被弱点驱散），注册混沌变换能力，不施加随机诅咒、不生成额外精英

#### Scenario: 选中决定取数

- **WHEN** BOSS 关开始且选人格已选择某个 boss_id
- **THEN** 生成数据与形象均取自注册表中该 boss_id 条目，不取关卡行内联字段

#### Scenario: 精英关配置

- **WHEN** 第 6 关（精英）开始
- **THEN** 精英按配置施加 2 条随机诅咒；击杀时按配置获得 10 金币

#### Scenario: 攻击削弱不进随机池

- **WHEN** 精英的随机诅咒候选池构建
- **THEN** 攻击削弱（boss 严重度）不出现在候选池中，仅作为固定诅咒按 ID 施加

### Requirement: 混沌变换能力

混沌变换 SHALL 为 BOSS 生成时按选中 BOSS 注册表条目的常驻能力列表注册的常驻固定能力（混沌王条目配置 chaos_transform；其他 BOSS 条目未配置时不注册）：每个敌人回合随机选择"变换颜色"或"变换点数"之一，对全场全部史莱姆（含 BOSS 自身骰子）执行该模式的变换；变换表现 SHALL 复用重掷变换演出并批量执行，完成前 SHALL 阻塞回合推进（与史莱姆混沌的等待契约一致）。BOSS 自身被变换时 SHALL 保持 BOSS 标记、弱点门槛与弱点已触发状态不变。弱点驱散与过关前的任何结算 SHALL NOT 移除该能力，其持续至过关清除。

#### Scenario: 每回合二选一变换

- **WHEN** 敌人回合混沌变换触发
- **THEN** 随机执行"全场史莱姆变换颜色"或"全场史莱姆变换点数"之一，作用对象含 BOSS 自身骰子

#### Scenario: BOSS 自身变换保态

- **WHEN** BOSS 自身的颜色或点数被变换
- **THEN** BOSS 标记、弱点门槛与弱点已触发状态保持不变

#### Scenario: 常驻不受驱散影响

- **WHEN** 弱点命中驱散攻击削弱后进入下一敌人回合
- **THEN** 混沌变换照常执行

#### Scenario: 批量完成前阻塞

- **WHEN** 混沌变换正在批量变换全场史莱姆
- **THEN** 敌人回合后续流程等待全部变换完成后再继续

#### Scenario: 未配置常驻能力的 BOSS 不注册

- **WHEN** 未来某 BOSS 条目的常驻能力列表为空时生成该 BOSS
- **THEN** 不注册混沌变换等常驻能力，仅施加其固定诅咒
