# shop-buff-lock Specification

## Purpose
TBD - created by archiving change fix-buff-shop-purchase. Update Purpose after archive.
## Requirements
### Requirement: 锁定buff从抽取池中排除

`_set_shop_buff()` 抽取新buff前，SHALL将所有已锁定的 `shop_buff_N` 从抽取池 `_shop_pool` 中移除，避免同一buff出现在多个槽位。

#### Scenario: 锁定buff不重复出现
- **WHEN** 槽位1锁定Buff A，执行刷新
- **THEN** 槽位2和槽位3不会抽到Buff A

#### Scenario: 未锁定buff正常参与抽取
- **WHEN** 槽位1未锁定，执行刷新
- **THEN** 槽位1的旧buff仍在抽取池中，可能被任何槽位抽中

### Requirement: 锁定状态跨关卡保留

锁定按钮状态 SHALL 跨关卡保留，让玩家可以锁定买不起的buff到下一关购买。已购槽位的锁定状态在购买时重置。

#### Scenario: 锁定状态保留到下一关
- **WHEN** 第N关玩家锁定槽位1的Buff A，不购买直接进入下一关
- **THEN** 第N+1关商店打开时，槽位1仍显示Buff A，锁定状态保持

#### Scenario: 购买后锁定重置
- **WHEN** 玩家购买槽位1的buff（无论是否锁定）
- **THEN** buff_lock_button_1.button_pressed = false，buff_lock_button_1.disabled = true

### Requirement: 已购槽位刷新时换新

`_set_shop_buff()` 遇到已购槽位（`shop_buff_bought[N-1] == true`）时，SHALL无视锁定状态，直接换新buff并重置购买标记和按钮状态。

#### Scenario: 已购槽位刷新换新
- **WHEN** 槽位1已购买，执行刷新
- **THEN** 槽位1换新buff，shop_buff_bought[0] = false，按钮重新启用（如果金币足够）

#### Scenario: 已购槽位无视锁定
- **WHEN** 槽位1已购买且锁按钮被按下，执行刷新
- **THEN** 槽位1仍换新buff（已购状态优先于锁定状态）

### Requirement: 购买后锁按钮禁用

购买buff后，对应槽位的锁按钮 SHALL 被禁用，防止玩家锁定已购槽位导致buff复活。

#### Scenario: 购买后锁按钮不可点击
- **WHEN** 玩家购买槽位1的buff
- **THEN** buff_lock_button_1.disabled = true，无法切换锁定状态

