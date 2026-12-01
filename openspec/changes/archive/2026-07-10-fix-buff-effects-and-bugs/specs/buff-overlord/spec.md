## MODIFIED Requirements

### Requirement: Overlord buff definition

系统 SHALL 定义族主 Buff，每个对应一个家族，稀有度 legendary（auto_activate=true，不贡献族数）。8个领主定义如下：

| buff_id | 名称 | family | 效果（以代码实现为单一真相源） |
|---------|------|--------|------|
| swarm_overlord | 潮涌霸主 | swarm | 潮涌系Buff≥4时激活，每有1个史莱姆存活，以这次得分为基础额外增加3%倍率的分数 |
| gold_empire | 金元帝国 | coin | 铸币系Buff≥4时激活，每有5个金币，击杀获得1%的得分加成 |
| resonance_overlord | 共鸣霸主 | resonance | 共鸣系Buff≥4时激活，正向贡献时永久+1%叠层，下次攻击额外获得once×叠层倍率的得分 |
| desperation_overlord | 绝境霸主 | desperation | 绝境系Buff≥4时激活，获得1次全局免死 |
| vitality_overlord | 生机霸主 | vitality | 生机系Buff≥4时激活，过关时hp+1；若满血则max_hp+1 |
| hunt_overlord | 猎杀霸主 | hunt | 猎杀系Buff≥4时激活，猎杀系累积得分额外+50% |
| swift_overlord | 疾风霸主 | swift | 疾风系Buff≥4时激活，能量上限+1，攻击时本回合每移动过1格+5%得分 |
| evolution_overlord | 进化霸主 | evolution | 进化系Buff≥4时激活，每回合随机1个点数基础分+1，随机1个骰型倍率+1% |

#### Scenario: Overlord buff registration
- **WHEN** swarm_overlord 从 buff.json 加载并注册到 buff_system
- **THEN** 其 `buff_meta["family"]` 为 `"swarm"`，`buff_meta["auto_activate"]` 为 `true`

#### Scenario: resonance_overlord 不再使用 ≥4 门槛与 ×1.5 乘法
- **WHEN** resonance_overlord 已注册，共鸣系 buff 数量 < 4
- **THEN** resonance_overlord SHALL 仍执行 `process_buff()`（若 ramp > 0 则加分），SHALL NOT 受 ≥4 门槛阻断
- **AND** SHALL NOT 对累积加成施加 ×1.5 乘法（resonance_overlord 豁免于通用 ×1.5 规则）

#### Scenario: desperation_overlord 不再施加 +8%/debuff 得分
- **WHEN** desperation_overlord 已注册，绝境系 buff 数量 ≥ 4，且场上有 debuff
- **THEN** desperation_overlord.process_buff() SHALL NOT 施加任何基于 debuff 数量的得分加成
- **AND** desperation_overlord 的效果仅保留 set_buff() 中的全局免死授予

### Requirement: Overlord accumulation tracking

buff_system.gd SHALL 在每个 `do_*_buff()` 方法中实时追踪每个 Buff 的累积得分贡献，用于族主 ×1.5 计算。累积值 SHALL 存储在成员变量 `_current_family_accumulation` 中（非 local 变量），在 `do_buff()` 开始时清空，由 `_track_family_contribution()` 实时写入。`get_family_accumulation(family)` SHALL 读取 `_current_family_accumulation`（当前轮实时值），使同一次 `do_buff()` 调用中后执行的霸主能读到当前轮的累积。

#### Scenario: Accumulation per family
- **WHEN** do_post_attack_buff 执行完毕
- **THEN** buff_system 内部记录了每个 family 在本次执行中各 Buff 贡献的 total_score 增量

#### Scenario: 霸主在同一 do_buff 调用中读取当前轮累积
- **WHEN** do_post_attack_buff 执行中，hunt_pursuit 先执行并贡献了 100 分到 hunt 族累积，随后 hunt_overlord 执行
- **THEN** hunt_overlord 调用 get_family_accumulation("hunt") SHALL 返回 100（当前轮实时值），而非上一轮的陈旧值

#### Scenario: 首次触发霸主加分
- **WHEN** 玩家凑齐4个猎杀系 buff 后首次攻击，hunt_pursuit 贡献了 50 分
- **THEN** hunt_overlord 调用 get_family_accumulation("hunt") SHALL 返回 50，bonus = roundi(50 * 0.50) = 25

### Requirement: Overlord auto-registration on family threshold

当玩家购买一个 buff 并注册到 pipeline 后，系统 SHALL 检查该 buff 的 family 是否已达到 4 个已注册 buff（不含霸主自身，因霸主此时还未注册）。若达到 4，系统 SHALL 自动查找 `buff_json_data` 中同 family 且 `auto_activate: true` 的霸主条目，加载其 `buff_res` 脚本，实例化并注册到霸主条目 `buff_type` 字段指定的时序的 `ALWAYS` 生命周期。

注册前 SHALL 通过 `BuffSystem.is_buff_registered(buff_id)` 检查霸主是否已注册，避免重复注册。

霸主注册后，其 `set_buff()` SHALL 被调用以执行初始化逻辑（如绝境霸主设置免死标记）。

#### Scenario: Fourth swarm buff triggers overlord registration
- **WHEN** 玩家购买第 4 个 family="swarm" 的 buff（如 swarm_tithe + swarm_call + tide_crusher + 第4个），且 swarm_overlord 未被注册
- **THEN** 系统 SHALL 自动加载 `swarm_overlord_buff.gd`，实例化并注册到其 buff_type 指定的时序 / `ALWAYS`
- **AND** `swarm_overlord.set_buff()` SHALL 被调用（为 `pass`，无副作用）
- **AND** 下次对应时序的 `do_*_buff` 时 `swarm_overlord.process_buff()` SHALL 被执行

#### Scenario: Overlord not registered when family < 4
- **WHEN** 玩家购买第 3 个 family="swarm" 的 buff
- **THEN** swarm_overlord SHALL NOT 被注册到 pipeline
- **AND** `BuffSystem.is_buff_registered("swarm_overlord")` SHALL 返回 false

#### Scenario: Overlord not double-registered
- **WHEN** 玩家购买第 5 个 family="swarm" 的 buff，且 swarm_overlord 已注册
- **THEN** 系统 SHALL 检测到 `is_buff_registered("swarm_overlord")` 为 true，跳过注册
- **AND** 不会出现两个 swarm_overlord 实例

#### Scenario: All 7 overlords respect family threshold
- **WHEN** 任意 family（swarm/resonance/desperation/vitality/hunt/swift/evolution）的已注册 buff 数量从 3 变为 4
- **THEN** 对应该 family 的霸主 buff SHALL 被自动注册

#### Scenario: evolution_overlord 注册到 pre_hero_turn 时序
- **WHEN** 玩家购买第 4 个 family="evolution" 的 buff，evolution_overlord 的 buff_type 为 "pre_hero_turn_buff"
- **THEN** evolution_overlord SHALL 被注册到 pre_hero_turn / ALWAYS 管线
- **AND** 每回合开始时 do_pre_hero_turn_buff 触发，evolution_overlord.process_buff() SHALL 被执行
- **AND** 非攻击回合（玩家不攻击直接结束回合）时 evolution_overlord SHALL 仍触发

### Requirement: Overlord tooltip effect description accuracy
`TooltipFormatter.OVERLORD_EFFECTS` 字典中每个领主的效果描述 SHALL 与对应领主 buff 脚本的 `process_buff()` 实际行为完全一致。当领主效果代码变更时，`OVERLORD_EFFECTS` 字典 SHALL 同步更新。`buff.json` 中各领主的 `buff_tooltip` 字段 SHALL 与 `OVERLORD_EFFECTS` 描述保持一致。

#### Scenario: coin 领主描述与代码一致
- **WHEN** gold_empire_buff.gd 的 process_buff 使用 `* 0.01` 倍率
- **THEN** OVERLORD_EFFECTS["coin"] SHALL 描述为"每有5个金币，击杀获得1%的得分加成"
- **AND** buff.json 中 gold_empire 的 buff_tooltip SHALL 包含"1%"而非"10%"

#### Scenario: hunt 领主描述与代码一致
- **WHEN** hunt_overlord_buff.gd 的 process_buff 使用 `accumulated * 0.50`
- **THEN** OVERLORD_EFFECTS["hunt"] SHALL 描述为"猎杀系累积得分额外+50%"

#### Scenario: swift 领主描述与代码一致
- **WHEN** swift_overlord_buff.gd 的 set_buff 增加 max_power 且 process_buff 使用 `moved * 0.05`
- **THEN** OVERLORD_EFFECTS["swift"] SHALL 描述为"能量上限+1，攻击时本回合每移动过1格+5%得分"

#### Scenario: evolution 领主描述与代码一致
- **WHEN** evolution_overlord_buff.gd 的 process_buff 随机基础分+1且随机倍率+1%
- **THEN** OVERLORD_EFFECTS["evolution"] SHALL 描述为"每回合随机1个点数基础分+1，随机1个骰型倍率+1%"

#### Scenario: desperation 领主描述与代码一致
- **WHEN** desperation_overlord_buff.gd 的 set_buff 授予全局免死且 process_buff 不再施加 +8%/debuff
- **THEN** OVERLORD_EFFECTS["desperation"] SHALL 描述为"绝境系Buff≥4时激活，获得1次全局免死"
- **AND** buff.json 中 desperation_overlord 的 buff_tooltip SHALL 不再包含"+8%"相关描述
