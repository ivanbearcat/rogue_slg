## Purpose

规范商店"换一批"刷新按钮的行为：跨关卡统一的纯图片视觉样式、免费刷新BUF生效时的可用性，以及点击后的费用结算路径。保障玩家在任何关卡和任何金币状态下都能获得一致的刷新操作体验。

## ADDED Requirements

### Requirement: 刷新按钮跨关卡图片样式统一

商店刷新按钮的价格标签 SHALL 在任何关卡的商店打开时呈现纯图片样式：由刷新图标（`res://images/ui_icon/refresh.png`，24px）、金币图标（`res://images/ui_icon/coin.png`，16px）与刷新费用数字组成，不包含"换一批"文字。费用抬升与免费刷新计价逻辑保持不变。

#### Scenario: 第2关及以后打开商店的样式

- **WHEN** 玩家通过所有常规入口进入任何关卡的商店（含每关商店重置、免费刷新BUF激活、付费刷新后费用抬升）
- **THEN** 刷新按钮价格标签 SHALL 显示 `[img=24]res://images/ui_icon/refresh.png[/img]` 与 `[img=16]res://images/ui_icon/coin.png[/img]{当前刷新费用}`，不出现"换一批"文字

#### Scenario: 免费刷新激活时的样式

- **WHEN** `zero_coin_refresh_times > 0`
- **THEN** 价格标签 SHALL 依然由两个图标组成，费用数字显示为 0，样式与付费状态一致

### Requirement: 免费刷新优先于金币判断

商店刷新按钮的启用状态计算 SHALL 在金币不足判断之前先检查免费刷新次数：`zero_coin_refresh_times > 0` 时即金币为0，按钮 SHALL 保持可用。点击时 SHALL 优先消耗免费刷新次数且不扣金币。

#### Scenario: 金币为0且有免刷次数时按钮可用

- **WHEN** `total_coins == 0` 且 `zero_coin_refresh_times > 0`
- **THEN** 刷新按钮 SHALL 为启用状态，外观不呈现禁用态

#### Scenario: 金币为0且无免刷次数时按钮禁用

- **WHEN** `total_coins < buff_refresh_cost` 且 `zero_coin_refresh_times == 0`
- **THEN** 刷新按钮 SHALL 为禁用状态

#### Scenario: 免费刷新点击结算

- **WHEN** 玩家在 `zero_coin_refresh_times > 0` 时点击刷新按钮
- **THEN** SHALL 消耗1次免刷次数、更换商品、不扣除金币且刷新费用不抬升
