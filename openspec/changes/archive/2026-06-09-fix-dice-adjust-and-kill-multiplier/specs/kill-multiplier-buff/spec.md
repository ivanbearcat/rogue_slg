## ADDED Requirements

### Requirement: Kill multiplier buff adds dice type percent based on kill count
系统 SHALL 提供一个击杀倍率Buff，当攻击结算后（post_attack时机），为每个已激活的骰型增加倍率：每个已激活骰型的倍率 += `Current.slime_die_sum * 2`。

#### Scenario: Multiple dice types activated with kills
- **WHEN** 攻击触发了 `["duizi", "tongse"]` 两种骰型，且 `slime_die_sum = 3`
- **THEN** `duizi_percent` 增加 6（3×2），`tongse_percent` 增加 6（3×2）

#### Scenario: No kills in attack
- **WHEN** `Current.slime_die_sum = 0`，且 `active_dice_types` 不为空
- **THEN** 所有已激活骰型的倍率均增加 0（0×2），Buff仍正常执行但不产生实际效果

#### Scenario: Kill multiplier buff is purchasable from shop
- **WHEN** 玩家在商店中购买击杀倍率Buff
- **THEN** Buff被注册为 `post_attack_buff` 且 `buff_type = ALWAYS`，图标显示在Buff容器中

#### Scenario: Buff pop visual effect on each dice type
- **WHEN** Buff执行且 `active_dice_types` 中有至少1个骰型
- **THEN** 对每个骰型执行 `EffectManager.buff_pop_effect(buff_texture)` 视觉反馈

### Requirement: Kill multiplier buff configuration in buff.json
系统 SHALL 在 `config/buff.json` 中包含击杀倍率Buff的完整配置条目，包含 `buff_id: "kill_multiplier"`、`buff_res: "res://scripts/buff/kill_multiplier_buff.gd"`、`buff_type: "post_attack_buff"`、`buff_price: 7`、`family: "combo"`。

#### Scenario: Buff loaded from config
- **WHEN** 商店系统读取 `buff.json` 初始化可选Buff列表
- **THEN** `kill_multiplier` 条目被正确加载，商店可展示该Buff的名称、tooltip和价格

### Requirement: Kill multiplier buff extends Buff base class
`kill_multiplier_buff.gd` SHALL 继承 `Buff` 基类，实现 `set_buff()`、`process_buff()` 和 `clear_buff()` 方法，遵循现有Buff生命周期模式。

#### Scenario: Buff lifecycle
- **WHEN** Buff被购买并注册
- **THEN** `set_buff()` 创建buff_texture并添加到buff_container；攻击结算时 `process_buff()` 执行倍率逻辑；Buff无需特别清理逻辑