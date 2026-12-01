## Why

无骰型删除后，骰型板右列从6行变为5行，与左列6行不对称。同时掉落格子骰子的当前状态仅展示在右上角不醒目位置，而骰型板是攻击结算时玩家注视的核心区域——关键信息（保留的骰子）与视觉焦点脱节。

## What Changes

- 将骰型板右列末行（原无骰型位置）改为掉落格子骰子状态展示行
- 显示内容：掉落骰子颜色+点数（有骰子时），或灰色占位（空时）
- 纯状态展示，攻击结算时不做框线联动反馈
- 删除原 `none_percent_frame` 节点，替换为新的掉落格子展示节点
- 保留右上角 `drop_slot_container` 不变（避免破坏掉落选择UI等现有引用）

## Capabilities

### New Capabilities
- `drop-slot-panel-row`: 骰型板右列末行的掉落格子骰子状态展示——显示颜色+点数或空状态，纯信息展示无交互

### Modified Capabilities
- `drop-slot`: 掉落格子setter更新时同步刷新骰型板末行显示（现有右上角UI保留不变，新增一个展示位置）

## Impact

- `scenes/main.tscn`: 删除 `none_percent_frame` 及其子节点，新增掉落格子展示行节点
- `scripts/autoload/current.gd`: `_update_drop_slot_ui()` 新增骰型板末行更新逻辑
- `scripts/skill_system.gd`: `_show_dice_panel()` 和 `_reset_dice_panel()` 中移除 none 相关逻辑，新增掉落行重置逻辑
- `config/dice_multiplier.json`: 无变更（none行已在之前删除）
