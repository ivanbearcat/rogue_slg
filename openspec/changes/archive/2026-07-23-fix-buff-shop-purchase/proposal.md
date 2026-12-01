## Why

商店BUFF购买系统存在多个交互BUG：金币足够时按钮却灰色不可点（能量扩容等），金币不足时却能购买导致金币变负数。同时锁定功能、税吏折扣与购买状态的交互存在隐藏的状态泄漏和重复购买问题。这些问题直接影响核心玩法循环，玩家无法正常购买BUFF或被错误扣费。

## What Changes

- **修复按钮状态时序错位**：`_set_shop_buff()` 更新商品数据后，刷新购买按钮的启用/禁用状态，确保按钮状态基于最新的buff价格和金币数量
- **添加购买防御性检查**：所有商店购买处理函数开头检查金币是否足够，不够则直接return（参照已有的 `_on_shop_coin_skill_button_pressed` 模式）
- **引入已购买状态标记**：新增 `shop_buff_bought` 数组标记3个槽位的购买状态，防止重复购买、已购buff复活、setter链错误重置按钮
- **修复锁定buff重复出现**：`_set_shop_buff()` 抽取时从池中排除已锁定的buff，避免同一buff出现在多个槽位
- **修复购买后按钮未禁用**：购买后禁用购买按钮和锁按钮，防止重复购买和已购buff通过锁定复活
- **统一价格计算逻辑**：折扣价格计算在按钮状态检查和购买处理中保持一致，修复价格标签与按钮状态不同步问题
- **BREAKING**：删除瓶子物品系统（能量瓶、经验瓶、血瓶）及相关UI、代码逻辑

## Capabilities

### New Capabilities

- `shop-buff-purchase`: 商店BUFF购买流程的状态管理、金币检查、按钮禁用、已购买标记逻辑
- `shop-buff-lock`: 商店BUFF锁定功能与购买状态的交互逻辑（锁定排除、跨关卡保留、已购槽位不复活）

### Modified Capabilities

- `buff-price-discount`: 税吏折扣与按钮状态、价格显示的一致性，setter链不再错误重置已禁用的购买按钮
- `potion-system`: 删除商店购买血瓶需求（瓶子物品系统移除）

## Impact

- **scripts/autoload/current.gd**: `total_coins` setter 中删除瓶子按钮逻辑，添加已购买标记检查；`buff_price_discount` setter 适配
- **scripts/game_manager.gd**: `_set_shop_buff()` 修复锁定排除逻辑和按钮状态刷新；3个购买函数添加金币检查和按钮禁用；删除瓶子按钮处理函数和节点引用
- **scenes/main.tscn**: 删除瓶子按钮节点及信号连接
- **scripts/buff/tax_collector_buff.gd**: 无需修改，折扣逻辑通过统一的已购买标记自然解决
