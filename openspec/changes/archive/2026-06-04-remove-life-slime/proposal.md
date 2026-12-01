## Why

生命史莱姆机制（HP穿过≤3时触发生命史莱姆，击杀+3HP）存在结构性设计缺陷：前期可故意掉血循环回满血（扣2HP→击杀+3HP→净赚1HP），后期每关自动触发变成白送+3HP导致血量压力过低，且与绝境系BUFF的"低血量=高风险高回报"哲学冲突。血瓶系统已提供充足的主动回血手段，生命史莱姆的被动回血功能冗余且可被利用。

## What Changes

- **BREAKING**: 删除生命史莱姆触发逻辑（`_apply_hp_damage()`中HP穿过≤3的触发条件）
- **BREAKING**: 删除`_create_life_slime()`函数
- **BREAKING**: 删除`slime_small.gd`中`is_life_slime`属性和击杀+3HP回血逻辑
- 删除`current.gd`中`life_slime_spawned_this_stage`变量
- 删除`game_manager.gd`中4处`not _slime.is_life_slime`排除条件（所有史莱姆恢复计入扣血数量）
- 删除关卡切换时`life_slime_spawned_this_stage`的重置
- 更新vitality霸主spec：增幅范围移除"生命史莱姆击杀回血"
- 清理测试代码中所有`is_life_slime`和`life_slime_spawned_this_stage`引用

## Capabilities

### New Capabilities

（无新增能力）

### Modified Capabilities

- `vitality-buffs`: 生机霸主增幅范围移除"生命史莱姆击杀回血"

## Impact

- `scripts/game_manager.gd`: 删除`_create_life_slime()`函数、删除触发条件、4处扣血计数条件简化、删除重置逻辑
- `scripts/slime_small.gd`: 删除`is_life_slime`属性和击杀回血逻辑
- `scripts/autoload/current.gd`: 删除`life_slime_spawned_this_stage`变量
- `test/scripts/buff/`: 8个测试文件删除`is_life_slime`赋值、2个mock文件删除相关属性
- `openspec/specs/vitality-buffs/spec.md`: 霸主增幅范围移除生命史莱姆
- 后期HP压力上升（可通过微调血瓶参数补偿：降低`score_heal_base_threshold`或减少`score_heal_threshold_increase`）
