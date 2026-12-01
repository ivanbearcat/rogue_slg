## REMOVED Requirements

### Requirement: BuffSystem family query API extension
**Reason**: 该需求唯一的"霸主闪同族图标"使用场景随之作废（触发闪烁统一为霸主闪自身图标，不再遍历同族 texture），且"SHALL 新增"的措辞属历史引入语句而非长期契约。
**Migration**: API 本身保留并可继续使用，见 ADDED 的 BuffSystem family query API；霸主触发闪烁契约见 buff-overlord 的 Overlord self-trigger flash。

## ADDED Requirements

### Requirement: BuffSystem family query API

BuffSystem SHALL 提供 `get_family_buffs(family_name: String) -> Array` 方法，返回所有 family 匹配的已注册 buff 实例（遍历所有时序与生命周期的 pipeline 数组，收集 `buff.family == family_name` 的实例）。

#### Scenario: get_family_buffs returns all family members
- **WHEN** swarm 族有 swarm_tithe（post_attack/ALWAYS）、swarm_call（pre_enemy_turn/ALWAYS）、tide_crusher（post_attack/ALWAYS）、swarm_overlord（post_attack/ALWAYS）共 4 个已注册 buff
- **THEN** `BuffSystem.get_family_buffs("swarm")` SHALL 返回包含 4 个 buff 实例的数组

#### Scenario: get_family_buffs empty for unknown family
- **WHEN** 调用 `get_family_buffs("nonexistent")`
- **THEN** SHALL 返回空数组 `[]`
