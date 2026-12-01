## Why

杀戮系(slaughter)和连击系(combo)的buff数量过少（杀戮系3个、连击系仅1个），无法独立支撑一个完整的流派体验。连击系霸主(combo_overlord)甚至引用了不存在的 `BuffSystem.combo_ramp` 变量，处于损坏状态。将杀戮系合并进主题相近的猎杀系(hunt)，并移除连击系，可以精简家族数量、减少维护成本，同时保留所有有效buff的玩法价值。

## What Changes

- **BREAKING**: 杀戮系(slaughter)的3个buff（走位大师、史莱姆爆破、屠戮盛宴）的 family 字段从 `slaughter` 改为 `hunt`；屠戮盛宴从 `vitality,slaughter` 改为 `vitality,hunt`
- **BREAKING**: 删除杀戮霸主(slaughter_overlord)，其"移动力+1+杀戮叠层"机制不迁移（猎杀霸主已有独立机制）
- **BREAKING**: 删除连击系(combo)的combo_surge buff，将其从buff.json中移除
- **BREAKING**: 删除连击霸主(combo_overlord)，该buff从未在buff.json中注册且代码引用了不存在的combo_ramp
- 删除 `BuffSystem.slaughter_ramp` 变量及 `increment_slaughter_ramp()` 方法
- 从 `tooltip_formatter.gd` 的 FAMILY_COLORS/FAMILY_NAMES/OVERLORD_NAMES/OVERLORD_EFFECTS 中移除 `slaughter` 和 `combo` 条目
- 从 `buff.gd` 的家族注释中移除 `slaughter`
- 从 `game_manager.gd` 中移除 `BuffSystem.increment_slaughter_ramp()` 调用
- 同步更新测试代码：移除slaughter/combo相关测试用例，更新mock_buff_system
- 以代码为准同步 buff.json（确保配置与代码一致）

## Capabilities

### New Capabilities

（无新能力）

### Modified Capabilities

- `buff-family-config`: 杀戮系buff合并进猎杀系，连击系buff删除，家族数量从9个减少为7个

## Impact

- **config/buff.json**: 3个buff的family字段变更，2个buff条目删除（combo_surge + 屠戮盛宴的slaughter部分），slaughter_overlord和combo_overlord删除
- **scripts/buff/**: 删除 slaughter_overlord_buff.gd、combo_overlord_buff.gd、combo_surge_buff.gd；position_master_buff.gd、slime_explosion_buff.gd、mass_kill_heal_buff.gd 代码逻辑不变（family由配置驱动）
- **scripts/autoload/buff_system.gd**: 移除 slaughter_ramp 变量和 increment_slaughter_ramp() 方法
- **scripts/game_manager.gd**: 移除 increment_slaughter_ramp() 调用
- **scripts/tooltip_formatter.gd**: 移除 slaughter/combo 的颜色、名称、霸主映射
- **scripts/buff/buff.gd**: 更新家族注释
- **test/**: 更新/删除相关测试
