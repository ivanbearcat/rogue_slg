## MODIFIED Requirements

### Requirement: Overlord auto-registration on family threshold

当玩家购买一个 buff 并注册到 pipeline 后，系统 SHALL 检查该 buff 的 family 是否已达到 4 个已注册 buff（不含霸主自身，因霸主此时还未注册）。若达到 4，系统 SHALL 自动查找 `buff_json_data` 中同 family 且 `auto_activate: true` 的霸主条目，加载其 `buff_res` 脚本，实例化并注册到霸主条目 `buff_type` 字段指定的时序的 `ALWAYS` 生命周期。

注册前 SHALL 通过 `BuffSystem.is_buff_registered(buff_id)` 检查霸主是否已注册，避免重复注册。

霸主注册后，其 `set_buff()` SHALL 被调用以执行初始化逻辑（如绝境霸主设置免死标记、创建霸主图标与家族色脉冲边框并挂入 BUFF 栏）。

#### Scenario: Fourth swarm buff triggers overlord registration
- **WHEN** 玩家购买第 4 个 family="swarm" 的 buff（如 swarm_tithe + swarm_call + tide_crusher + 第4个），且 swarm_overlord 未被注册
- **THEN** 系统 SHALL 自动加载 `swarm_overlord_buff.gd`，实例化并注册到其 buff_type 指定的时序 / `ALWAYS`
- **AND** `swarm_overlord.set_buff()` SHALL 被调用，创建 swarm_overlord 图标挂入 BUFF 栏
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

## REMOVED Requirements

### Requirement: Overlord visual feedback
**Reason**: 触发闪烁契约由"同族联动闪烁（霸主 texture 为 null 被跳过）"重构为"霸主创建并闪烁自身图标"，旧需求文本与全部场景与新契约冲突；且该契约与 overlord-pulse-border 中的同主题需求历史上已两次失同步，触发视觉收敛为单一契约。
**Migration**: 新行为见本能力 ADDED 的 Overlord self-trigger flash；霸主图标的存在与样式见 overlord-pulse-border 能力；绝境免死特殊闪光见 overlord-pulse-border 的 Desperation immunity trigger flash。

## ADDED Requirements

### Requirement: Overlord self-trigger flash

任一产出得分加成的霸主（`process_buff()` 中 `bonus > 0`）SHALL 闪烁其自身图标（`EffectManager.buff_pop_effect()` 作用于霸主自身的 `buff_texture`，不 await）。SHALL NOT 触发同族其他 buff 图标的联动闪烁。金币霸主等此前无触发闪光的霸主 SHALL 同样被覆盖，8 个霸主中产出得分者触发视觉统一。生机霸主的触发点在过关结算分支中，SHALL 闪自身图标一次，替代原有"闪同族全部图标"的实现。被动不产出得分的霸主（如绝境霸主）不适用本条，其特殊触发时刻的闪光另行规定。

#### Scenario: Overlord flashes its own icon
- **WHEN** swarm_overlord.process_buff() 计算出 bonus > 0，且 swarm 族已有 4 个普通 buff（均有 buff_texture）
- **THEN** SHALL 仅对 swarm_overlord 自身的 buff_texture 调用 `EffectManager.buff_pop_effect()`
- **AND** 4 个 swarm 普通 buff 图标 SHALL NOT 闪烁

#### Scenario: gold_empire 首次获得触发闪光
- **WHEN** gold_empire.process_buff() 计算出 bonus > 0
- **THEN** SHALL 对 gold_empire 自身的 buff_texture 调用 buff_pop_effect（此前该霸主触发无任何视觉反馈）

#### Scenario: 生机霸主过关触发闪自身
- **WHEN** 过关结算中生机家族触发（vitality 家族生效：hp+1 或满血时 max_hp+1）
- **THEN** 生机霸主自身图标 SHALL 闪一次
- **AND** 原有"闪同族全部图标"的联动 SHALL NOT 再发生

#### Scenario: 加成为零时不闪烁
- **WHEN** 霸主 process_buff() 未产出得分加成（bonus <= 0）
- **THEN** 无图标闪烁；加分与飘字的原有行为不变
