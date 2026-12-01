## Why

部分buff的族系归属和触发逻辑不够精确：`free_refresh_one_times`和`tax_collector`虽family已为空但tags仍带"coin"，导致按tag查询时仍归入金币系；`drop_hunter`在pre_attack时序检查掉落格子是否有骰子，但实际意图是"消耗了掉落格子骰子才加分"，当前实现只要格子有骰子就触发，不区分是否参与计分；`slime_explosion`归入hunt系但效果依赖史莱姆数量堆叠，更契合潮涌系定位，且当前每5只+20%起步门槛偏高。

## What Changes

- `free_refresh_one_times`: 去掉tags中的"coin"，彻底脱离金币系
- `tax_collector`: 去掉tags中的"coin"，彻底脱离金币系
- `drop_hunter`:
  - **BREAKING** 时序从`pre_attack`改为`post_attack`
  - **BREAKING** 触发条件从"掉落格子有骰子"改为"掉落格子骰子参与了骰型计分"
  - 需在Current中新增`drop_slot_consumed_this_turn`标记
  - 需在skill_system中配合设置该标记
- `slime_explosion`:
  - **BREAKING** family从`hunt`改为`swarm`
  - **BREAKING** 算法从`floor(史莱姆数/5) × 20%`改为`floor(史莱姆数/3) × 10%`
  - tags中`threshold`改为`linear`
  - tooltip更新

## Capabilities

### New Capabilities
- `drop-slot-consumed-tracking`: 追踪掉落格子骰子是否在本回合攻击中被消耗（参与骰型计分），为drop_hunter等buff提供判定依据

### Modified Capabilities
- `buff-family-tags`: free_refresh_one_times和tax_collector的tags去掉"coin"
- `coin-family-buffs`: 金币系buff的tag归属变化（2个buff脱离coin tag）
- `drop-slot`: drop_hunter触发条件从"有骰子"改为"消耗了骰子"，时序从pre_attack改为post_attack
- `data-driven-buff-pipeline`: slime_explosion的family、算法、tags变化

## Impact

- **config/buff.json**: 4个buff的配置项修改（family、tags、buff_type、buff_tooltip）
- **scripts/buff/drop_hunter_buff.gd**: 时序和触发条件重写
- **scripts/buff/slime_explosion_buff.gd**: 算法重写
- **scripts/autoload/current.gd**: 新增`drop_slot_consumed_this_turn`变量
- **scripts/skill_system.gd**: 在`_process_dropped_dice`中设置消耗标记，回合开始时重置
- **test/scripts/buff/**: 相关测试用例更新
- **族系计数影响**: hunt系buff减少1个（5个→仍可激活overlord），swarm系buff增加1个（6个→7个），coin系family计数不变（这2个buff的family本来就是空）
