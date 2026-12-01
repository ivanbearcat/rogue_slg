## ADDED Requirements

### Requirement: 付费刷新金币不足守卫

付费刷新分支（`zero_coin_refresh_times <= 0` 的 else 路径）SHALL 在扣费前检查 `Current.total_coins >= buff_refresh_cost`：不足时 SHALL 不扣费、不更换商品、不抬升刷新费用，直接静默 return（该分支 SHALL 不发射任何 ui_alert 提示；常规路径下金币不足时按钮本就被 `total_coins` setter 联动禁用，守卫只兜 setter 联动与商店数据更新之间的时序差——如换关后新商品价格高于当前金币但按钮尚未被联动禁用——导致的可点击窗口，静默拒绝即可）。免费刷新分支（`zero_coin_refresh_times > 0`）SHALL 不经过金币判断。

#### Scenario: 金币不足时付费刷新被拒绝

- **WHEN** `zero_coin_refresh_times == 0`、金币为 0（或低于 `buff_refresh_cost`）、刷新按钮处于可点击状态（数据时序差窗口内），玩家点击刷新按钮
- **THEN** SHALL 不扣除金币、不更换商品、不抬升费用，直接返回且无任何 ui_alert 发射

#### Scenario: 免费刷新不受守卫影响

- **WHEN** `zero_coin_refresh_times > 0` 且金币不足以支付 `buff_refresh_cost` 时免费刷新
- **THEN** SHALL 正常消耗免费次数换新商品，金币不变

#### Scenario: 金币足够时付费刷新不回归

- **WHEN** 金币 >= `buff_refresh_cost` 且无免费次数，玩家点击刷新
- **THEN** 按既有结算执行（扣费、换品、费用+1），不发出提示
