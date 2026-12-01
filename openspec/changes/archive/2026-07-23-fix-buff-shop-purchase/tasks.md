## 1. 引入已购买状态标记

- [x] 1.1 在 `game_manager.gd` 中新增 `var shop_buff_bought := [false, false, false]` 成员变量
- [x] 1.2 在 `total_coins` setter（`current.gd`）的buff按钮状态判断中，每个槽位先检查 `game_manager.shop_buff_bought[N-1]`，若为true则强制 `disabled = true` 并跳过价格比较

## 2. 修复 `_set_shop_buff()` 按钮状态刷新

- [x] 2.1 在 `_set_shop_buff()` 末尾添加 `Current.total_coins = Current.total_coins` 触发setter刷新按钮状态
- [x] 2.2 在 `_set_shop_buff()` 中检查已购槽位：若 `shop_buff_bought[N-1] == true`，无视锁定状态直接换新buff，重置 `shop_buff_bought[N-1] = false`，重新启用按钮和锁按钮

## 3. 修复锁定buff从池中排除

- [x] 3.1 在 `_set_shop_buff()` 抽取前，遍历3个槽位，将锁定的 `shop_buff_N` 从 `_shop_pool` 中移除（`_shop_pool.erase(shop_buff_N)`），避免重复出现

## 4. 购买函数添加金币检查和按钮禁用

- [x] 4.1 在 `_on_buff_shop_button_1_pressed()` 开头添加 `if Current.total_coins < _actual_price: return` 防御性检查（在计算 `_actual_price` 之后）
- [x] 4.2 在 `_on_buff_shop_button_1_pressed()` 中购买后设置 `buff_shop_button_1.disabled = true`、`buff_lock_button_1.disabled = true`、`shop_buff_bought[0] = true`
- [x] 4.3 对 `_on_buff_shop_button_2_pressed()` 重复4.1-4.2的修改（槽位2）
- [x] 4.4 对 `_on_buff_shop_button_3_pressed()` 重复4.1-4.2的修改（槽位3）

## 5. 修复免费刷新路径按钮状态

- [x] 5.1 在 `_on_buff_refresh_button_pressed()` 的免费刷新分支（`Current.zero_coin_refresh_times > 0`）中，`_set_shop_buff()` 之后添加 `Current.total_coins = Current.total_coins` 刷新按钮状态

## 6. 删除瓶子物品系统

- [x] 6.1 在 `game_manager.gd` 中删除 `power_bottle_button`、`exp_bottle_button`、`hp_bottle_button` 的 `@onready` 变量声明（行116-118）
- [x] 6.2 在 `game_manager.gd` 中删除 `_on_power_bottle_button_pressed()`、`_on_exp_bottle_button_pressed()`、`_on_hp_bottle_button_pressed()` 函数（行2067-2077）
- [x] 6.3 在 `current.gd` 的 `total_coins` setter 中删除 `power_bottle_button`、`exp_bottle_button`、`hp_bottle_button` 的所有 `disabled` 和 `modulate` 逻辑（行180-198）
- [x] 6.4 在 `current.gd` 的 `max_power` setter 中删除 `power_bottle_button` 的 `disabled` 和 `modulate` 逻辑（行463-467）
- [x] 6.5 在 `current.gd` 的 `power` setter 中删除 `power_bottle_button` 的 `disabled` 和 `modulate` 逻辑（行475-479）
- [x] 6.6 在 `scenes/main.tscn` 中删除 `power_bottle_button`、`exp_bottle_button`、`hp_bottle_button` 节点及其子节点
- [x] 6.7 在 `scenes/main.tscn` 中删除3个瓶子按钮的 `pressed` 信号连接（行6700-6703）

## 7. 验证

- [x] 7.1 运行游戏，打开商店确认3个buff按钮和价格正确显示，瓶子按钮已消失
- [x] 7.2 金币足够时所有buff按钮可点击，购买后按钮和锁按钮禁用
- [x] 7.3 金币不足时buff按钮灰色不可点击
- [x] 7.4 锁定一个buff后刷新，锁定buff不出现在其他槽位
- [x] 7.5 购买buff后刷新，已购槽位正确换新buff
- [x] 7.6 购买税吏后购买其他buff，折扣正确生效且不重复购买税吏
- [x] 7.7 免费刷新后按钮状态正确反映新buff价格
