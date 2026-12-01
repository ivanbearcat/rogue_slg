# buff-price-discount Specification

## Purpose
TBD - fix structural issue during archive of fix-buff-shop-purchase. Update Purpose after archive.
## Requirements
### Requirement: Buff purchase price discount
系统SHALL支持buff购买价格折扣机制，通过Current.buff_price_discount属性实现。折扣仅影响buff类商品(shop_buff_1/2/3)的购买价格，不影响消耗品、刷新费用或金币技能购买。折扣setter链触发total_coins setter时，SHALL检查shop_buff_bought标记，已购槽位的按钮保持禁用不被重新启用。

#### Scenario: 有折扣时购买buff
- **WHEN** Current.buff_price_discount > 0且玩家购买一个buff
- **THEN** 实际支付价格为max(0, shop_buff_X["buff_price"] - Current.buff_price_discount)，从Current.total_coins中扣除实际支付价格

#### Scenario: 折扣一次性消耗
- **WHEN** 使用折扣成功购买一个buff后
- **THEN** Current.buff_price_discount重置为0

#### Scenario: 折扣使价格降为0
- **WHEN** Current.buff_price_discount >= shop_buff_X["buff_price"]
- **THEN** 实际支付价格为0（免费购买该buff），折扣仍被消耗重置为0

#### Scenario: 折扣不影响金币不足判断
- **WHEN** Current.total_coins < shop_buff_X["buff_price"]但Current.total_coins >= max(0, shop_buff_X["buff_price"] - Current.buff_price_discount)
- **THEN** 允许购买（折扣后价格在承受范围内），按钮启用

#### Scenario: 折扣setter链不重置已购按钮
- **WHEN** 槽位N已购买（shop_buff_bought[N-1] = true），buff_price_discount变化触发total_coins setter链
- **THEN** buff_shop_button_N.disabled 保持true，不被setter链重新启用

### Requirement: Discount UI display
商店中buff价格标签SHALL显示折扣后的实际价格，而非原始价格。

#### Scenario: 有折扣时价格标签更新
- **WHEN** Current.buff_price_discount > 0
- **THEN** 3个buff商店按钮的价格标签显示max(0, buff_price - discount)的值

#### Scenario: 无折扣时价格标签正常
- **WHEN** Current.buff_price_discount == 0
- **THEN** 价格标签显示原始buff_price值

### Requirement: Discount property in Current
Current自动加载SHALL新增buff_price_discount属性，初始值为0，带setter通知game_manager更新UI。

#### Scenario: 属性初始化
- **WHEN** 游戏开始或关卡重置
- **THEN** Current.buff_price_discount为0

#### Scenario: setter触发UI更新
- **WHEN** Current.buff_price_discount被修改
- **THEN** 触发金币相关按钮状态更新（与total_coins setter一致的模式）

