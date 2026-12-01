## Context

商店系统由 `game_manager.gd` 和 `current.gd` 协同管理。`current.gd` 的 `total_coins` setter 是所有商店按钮状态的唯一管理者，通过读取 `game_manager.shop_buff_N` 数据和 `_buff_price_discount` 计算折扣价来决定按钮启用/禁用。`game_manager.gd` 的 `_set_shop_buff()` 负责随机抽取buff并更新商品数据，但在更新后不触发setter刷新按钮状态，导致时序错位。

当前架构存在三个核心问题：
1. **数据更新与状态刷新解耦** — `_set_shop_buff()` 改了商品数据，但按钮状态不会自动刷新
2. **无已购买标记** — 购买后仅靠 `modulate.a = 0` 隐藏图标，按钮实际未禁用，setter链还会重新启用它
3. **锁定buff未从池中排除** — 锁定的buff仍在抽取池中，可被其他槽位重复抽中

## Goals / Non-Goals

**Goals:**

- 商店BUFF购买按钮状态始终反映最新的商品价格和金币数量
- 金币不足时按钮禁用且购买函数有防御性检查
- 购买后按钮和锁按钮都被禁用，无法重复购买
- 锁定的buff不会重复出现在其他槽位
- 已购买的槽位在刷新时正确换新，不会"复活"旧buff
- 税吏折扣的setter链不会错误重置已禁用的按钮
- 删除瓶子物品系统（能量瓶、经验瓶、血瓶）的所有代码和UI

**Non-Goals:**

- 不修改税吏buff本身的折扣逻辑（`+=1` / `-=1` 累加机制不变）
- 不修改金币技能购买流程（已有正确的金币检查）
- 不修改buff刷新费用逻辑（`buff_refresh_cost`）
- 不修改血瓶获取机制（阈值累加获得血瓶），只删除商店购买血瓶的入口
- 不重构 `total_coins` setter 的整体结构（只增量修改）

## Decisions

### 决策1: 使用独立数组 `shop_buff_bought` 标记已购买状态

**选择**: 在 `game_manager.gd` 新增 `var shop_buff_bought := [false, false, false]`

**理由**:
- `modulate.a == 0` 作为标志脆弱（可能被其他逻辑修改），语义不清
- 清空 `shop_buff_N = {}` 会与锁定逻辑冲突（锁定时需保留数据）
- 独立数组语义明确，setter链和 `_set_shop_buff` 都能直接检查

**替代方案（已否决）**:
- 复用 `modulate.a` — 脆弱，语义不清
- 清空 `shop_buff_N` — 与锁定保留数据的需求冲突

### 决策2: `_set_shop_buff()` 末尾调用 `Current.total_coins = Current.total_coins` 刷新按钮状态

**选择**: 在 `_set_shop_buff()` 更新完商品数据后，手动触发 `total_coins` setter 刷新按钮状态

**理由**:
- 复用已有的setter逻辑，不引入新的刷新函数
- 此时 `shop_buff_N` 已是新数据，setter能正确计算
- setter中已包含已购买标记检查（决策1），不会错误启用已购槽位

**替代方案（已否决）**:
- 提取 `refresh_shop_button_states()` 公共函数 — 更干净但改动范围大，超出bugfix范畴

### 决策3: setter中检查已购买标记，跳过已购槽位的按钮启用

**选择**: 在 `total_coins` setter 的buff按钮状态判断中，先检查 `shop_buff_bought[N-1]`，若已购则强制禁用

**理由**:
- 防止折扣setter链（`buff_price_discount` setter → `total_coins = total_coins`）错误重新启用已购按钮
- 购买税吏后 `discount += 1` 触发setter链时，已购槽位不会被重新启用

### 决策4: 锁定buff从池中排除

**选择**: 在 `_set_shop_buff()` 抽取前，将所有锁定的 `shop_buff_N` 从 `_shop_pool` 中移除

**理由**:
- 防止同一buff出现在多个槽位
- 锁定的buff数据保留在 `shop_buff_N` 中（不换新），只是不出现在池中供其他槽位抽取

### 决策5: 购买后禁用购买按钮和锁按钮

**选择**: 在 `_on_buff_shop_button_N_pressed()` 中设置 `buff_shop_button_N.disabled = true` 和 `buff_lock_button_N.disabled = true`

**理由**:
- 防止重复购买（modulate.a=0不等于disabled）
- 防止锁定已购槽位导致buff复活
- `_set_shop_buff()` 刷新时检查已购买标记，若已购则换新buff并重置按钮状态

### 决策6: 删除瓶子物品系统

**选择**: 删除能量瓶、经验瓶、血瓶的按钮节点、信号连接、处理函数，以及 `total_coins` setter 中的相关状态逻辑

**理由**:
- 用户明确要求移除瓶子物品
- `potion-system` spec 中的"商店购买血瓶"需求需要 REMOVED
- 血瓶获取机制（阈值累加）保留不变，只删除商店购买入口

**注意**: `max_power` 和 `power` 的 setter 中有 `power_bottle_button` 的禁用逻辑，需一并删除。

## Risks / Trade-offs

- **[Risk] setter链仍多次触发** → 效率略低但结果正确，已购买标记确保最终状态一致。不在此bugfix中重构。
- **[Risk] 删除瓶子按钮后 `total_coins` setter 引用不存在的节点** → 必须确保setter中所有 `power_bottle_button`、`exp_bottle_button`、`hp_bottle_button` 引用全部删除。
- **[Risk] `max_power`/`power` setter 中的 `power_bottle_button` 引用** → 需一并清理，否则运行时报错。
- **[Trade-off] `total_coins = total_coins` hack** → 不够优雅但改动最小，符合bugfix范畴。
