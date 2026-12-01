# shop-buff-purchase Specification

## Purpose
TBD - created by archiving change fix-buff-shop-purchase. Update Purpose after archive.
## Requirements
### Requirement: 商店刷新后按钮状态同步

`_set_shop_buff()` 更新商品数据后，系统 SHALL 立即刷新3个buff购买按钮的启用/禁用状态，确保按钮状态基于最新的buff价格、折扣和金币数量。

#### Scenario: 商店首次打开按钮状态正确
- **WHEN** 商店首次打开，玩家有4金币，槽位1的buff价格3
- **THEN** 槽位1购买按钮启用（4 >= 3）

#### Scenario: 刷新后按钮状态反映新价格
- **WHEN** 玩家有4金币，槽位1旧buff价格2（按钮启用），刷新后新buff价格7
- **THEN** 槽位1购买按钮禁用（4 < 7）

#### Scenario: 免费刷新后按钮状态正确
- **WHEN** 玩家有免费刷新次数，执行免费刷新后新buff价格3，玩家有4金币
- **THEN** 购买按钮启用（4 >= 3）

### Requirement: 购买处理函数的金币防御性检查

所有buff购买处理函数（`_on_buff_shop_button_1/2/3_pressed`）SHALL在函数开头检查金币是否足够支付折扣后价格，不够则直接return，不执行任何购买逻辑。

#### Scenario: 金币足够时正常购买
- **WHEN** 玩家有5金币，buff折扣后价格3，点击购买
- **THEN** 金币扣除3，buff成功购买

#### Scenario: 金币不足时阻止购买
- **WHEN** 玩家有2金币，buff折扣后价格3，点击购买
- **THEN** 函数直接return，金币不变，buff未购买

#### Scenario: 金币刚好等于价格
- **WHEN** 玩家有3金币，buff折扣后价格3，点击购买
- **THEN** 金币扣除3变为0，buff成功购买

### Requirement: 已购买状态标记

系统 SHALL 维护 `shop_buff_bought` 数组（3个bool元素），标记3个商店槽位是否已购买。购买时设为true，刷新换新buff时重置为false。

#### Scenario: 购买后标记为已购
- **WHEN** 玩家购买槽位1的buff
- **THEN** shop_buff_bought[0] = true

#### Scenario: 刷新已购槽位后重置标记
- **WHEN** 槽位1已购买（shop_buff_bought[0] = true），执行刷新
- **THEN** shop_buff_bought[0] = false，槽位1换新buff

### Requirement: 购买后禁用按钮

购买buff后，系统 SHALL 禁用对应槽位的购买按钮和锁按钮，防止重复购买和已购buff通过锁定复活。

#### Scenario: 购买后按钮禁用
- **WHEN** 玩家购买槽位1的buff
- **THEN** buff_shop_button_1.disabled = true，buff_lock_button_1.disabled = true

#### Scenario: 刷新后已购槽位按钮恢复
- **WHEN** 槽位1已购买，执行刷新换新buff
- **THEN** buff_shop_button_1.disabled = false（如果金币足够），buff_lock_button_1.disabled = false

### Requirement: setter链不重置已购按钮

`total_coins` setter 在判断buff购买按钮状态时 SHALL 检查 `shop_buff_bought` 标记，已购槽位的按钮保持禁用，不被setter链重新启用。

#### Scenario: 税吏折扣setter链不启用已购按钮
- **WHEN** 槽位1已购买（shop_buff_bought[0] = true），税吏buff的discount变化触发total_coins setter
- **THEN** buff_shop_button_1.disabled 保持true

