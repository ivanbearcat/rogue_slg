## REMOVED Requirements

### Requirement: dice_add_1 金币技能
**Reason**: 与 dice_sub_1 功能高度重复，合并为 dice_adjust 单一技能。
**Migration**: dice_add_1 和 dice_sub_1 合并为 dice_adjust，玩家通过弹出▲/▼按钮选择+1或-1。

### Requirement: dice_sub_1 金币技能
**Reason**: 与 dice_add_1 功能高度重复，合并为 dice_adjust 单一技能。
**Migration**: 同上。

## ADDED Requirements

### Requirement: dice_adjust 替换原有技能
系统SHALL将 dice_add_1 和 dice_sub_1 从 coin_skill.json 中移除，替换为单一 dice_adjust 条目。dice_adjust 的 coin_skill_id 为 "dice_adjust"，价格2，商店价格4。

#### Scenario: coin_skill.json 配置
- **WHEN** 游戏加载 coin_skill.json
- **THEN** 不包含 dice_add_1 和 dice_sub_1 条目，包含 dice_adjust 条目

### Requirement: 金币技能系统适配
coin_skill_system.gd SHALL 移除 dice_add_1/dice_sub_1 的事件订阅和函数，替换为 dice_adjust 的事件订阅和函数。grid.gd SHALL 合并对应的 match case 分支。

#### Scenario: EventBus 事件订阅
- **WHEN** coin_skill_system._ready() 执行
- **THEN** 订阅 "dice_adjust" 和 "dice_adjust_clicked" 事件，不再订阅 "dice_add_1"/"dice_sub_1" 相关事件

#### Scenario: grid.gd match case
- **WHEN** grid.gd 处理技能类型
- **THEN** dice_add_1 和 dice_sub_1 的 match case 合并为 dice_adjust