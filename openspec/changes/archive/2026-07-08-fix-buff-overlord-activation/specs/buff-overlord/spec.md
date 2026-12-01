## MODIFIED Requirements

### Requirement: Overlord buff definition

系统 SHALL 定义族主 Buff，每个对应一个家族，配置为 `auto_activate: true`，不进入商店池，不创建 UI 图标。全部 7 个霸主 buff 注册在 `post_attack_buff` 时序：

| buff_id | family | 效果 |
|---------|--------|------|
| swarm_overlord | swarm | 每存活1只史莱姆，以 once_total_score 为基础 +3%/只 |
| resonance_overlord | resonance | ramp 延迟应用：共鸣系≥4 时，下次攻击额外获得 once×ramp 得分 |
| desperation_overlord | desperation | 首次注册设置全局免死标记；每有1个 debuff，绝境系累积加成 +8% |
| vitality_overlord | vitality | 过关时 hp+1，满血则 max_hp+1（在 `_check_stage_clear` 中手动检查） |
| hunt_overlord | hunt | 猎杀系得分额外 +50% |
| swift_overlord | swift | 移动力+1；移动时每回合每移动1格 +5% 得分 |
| evolution_overlord | evolution | 每回合随机基础分+1、随机倍率+1% |

霸主 buff 的 `set_buff()` SHALL 不创建 `buff_texture`（保持 `pass` 或仅做初始化逻辑如设置免死标记）。霸主 buff 的 `process_buff()` SHALL 在 `do_post_attack_buff` 时序被调用。

#### Scenario: Overlord excluded from shop pool
- **WHEN** `game_manager._set_shop_buff()` 构建商店池
- **THEN** 所有 `auto_activate: true` 的霸主条目 SHALL 被排除，不出现在商店可购买列表中

#### Scenario: Overlord set_buff creates no icon
- **WHEN** 霸主 buff 被注册到 pipeline 并调用 `set_buff()`
- **THEN** SHALL NOT 创建 `buff_texture`，`buff_texture` 保持 null
- **AND** `desperation_overlord` 的 `set_buff()` SHALL 设置 `Current.has_death_immunity = true`

### Requirement: Overlord activation condition

族主 buff 的 `process_buff()` SHALL 在开头检查 `BuffSystem.get_family_count(family) < 4`，若 true 则直接 return 不执行效果。由于霸主自身注册后也被计入 family count，注册后 count ≥ 5（4 个普通 + 1 个霸主），条件自然满足。

#### Scenario: Overlord not activated when family insufficient
- **WHEN** swarm_overlord 已注册（因曾达到 4 后关卡清理了部分 buff），当前 swarm 族 buff 数量为 3
- **THEN** `swarm_overlord.process_buff()` SHALL 在 `< 4` 检查处 return，不执行加分

#### Scenario: Overlord activated when family sufficient
- **WHEN** swarm_overlord 已注册，当前 swarm 族 buff 数量 ≥ 4
- **THEN** `swarm_overlord.process_buff()` SHALL 执行加分逻辑：`bonus = roundi(once_total_score * slime_count * 0.03)`

### Requirement: Overlord visual feedback

霸主 buff 的 `process_buff()` 在 `bonus > 0` 时，SHALL 触发同 family 所有已注册 buff 的 `buff_texture` 闪烁效果。闪烁通过 `EffectManager.buff_pop_effect(texture)` 实现，对每个 texture **不 await**（并行启动 tween，实现同族图标联动闪烁）。霸主自身的 `buff_texture` 为 null，SHALL 被跳过。

#### Scenario: Swarm overlord triggers family-wide flash
- **WHEN** swarm_overlord.process_buff() 计算出 bonus > 0，且 swarm 族有 swarm_tithe、swarm_call、tide_crusher 三个已注册 buff（均有 buff_texture）
- **THEN** SHALL 对这 3 个 buff_texture 调用 `EffectManager.buff_pop_effect()`
- **AND** 三个图标 SHALL 同时闪烁（tween 并行，不逐个 await）

#### Scenario: Overlord with no family buffs to flash
- **WHEN** swarm_overlord.process_buff() 计算出 bonus > 0，但 swarm 族其他 buff 的 buff_texture 均为 null 或无同族 buff
- **THEN** SHALL 跳过闪烁，仅执行加分和飘字

## ADDED Requirements

### Requirement: Overlord auto-registration on family threshold

当玩家购买一个 buff 并注册到 pipeline 后，系统 SHALL 检查该 buff 的 family 是否已达到 4 个已注册 buff（不含霸主自身，因霸主此时还未注册）。若达到 4，系统 SHALL 自动查找 `buff_json_data` 中同 family 且 `auto_activate: true` 的霸主条目，加载其 `buff_res` 脚本，实例化并注册到 `post_attack_buff` 时序的 `ALWAYS` 生命周期。

注册前 SHALL 通过 `BuffSystem.is_buff_registered(buff_id)` 检查霸主是否已注册，避免重复注册。

霸主注册后，其 `set_buff()` SHALL 被调用以执行初始化逻辑（如绝境霸主设置免死标记）。

#### Scenario: Fourth swarm buff triggers overlord registration
- **WHEN** 玩家购买第 4 个 family="swarm" 的 buff（如 swarm_tithe + swarm_call + tide_crusher + 第4个），且 swarm_overlord 未被注册
- **THEN** 系统 SHALL 自动加载 `swarm_overlord_buff.gd`，实例化并注册到 `post_attack_buff` / `ALWAYS`
- **AND** `swarm_overlord.set_buff()` SHALL 被调用（为 `pass`，无副作用）
- **AND** 下次 `do_post_attack_buff` 时 `swarm_overlord.process_buff()` SHALL 被执行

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
