## Why

掉落猎手 (drop_hunter) buff 在实战中**永远不会触发**——`drop_slot_consumed_this_turn` 标志在 `_process_dropped_dice()` 中设置，而该函数在 post_attack buff 管线之后才执行。同时，同色共鸣 (color_resonance) 的"攻击范围内≥2同色→+35%"与纯色精通 (dice_mastery) 的"击杀≥3/4/5同色→+15/30/50%"高度重叠，玩家购买两个同色加成 buff 体验同质化。需要修复掉落猎手时序 bug，并用机制维度不同的"同色烙印"替换同色共鸣。

## What Changes

- **修复掉落猎手时序 bug**：将 `drop_slot_consumed_this_turn` 标志的计算从 `_process_dropped_dice()` 提取到 post_attack buff 管线之前执行，使掉落猎手 buff 能正确读到标志值。
- **BREAKING 删除同色共鸣 (color_resonance)**：移除 `scripts/buff/color_resonance_buff.gd` 和 `config/buff.json` 中的 `color_resonance` 条目。旧存档加载时跳过并警告（已有 D6 容错机制覆盖）。
- **新增同色烙印 (color_brand)**：新建 `scripts/buff/color_brand_buff.gd`，buff.json 新增 `color_brand` 条目（post_attack_buff, family=resonance, price=4）。机制为跨回合颜色承诺——每回合击杀的主色被"烙印"，下回合攻击同色史莱姆时 +25% 加成。

## Capabilities

### New Capabilities
- `color-brand`: 同色烙印 buff 的行为规范——跨回合烙印主色、烙印匹配加成、平票不刷新、clear_buff 重置烙印

### Modified Capabilities
- `drop-slot-consumed-tracking`: 修改 `drop_slot_consumed_this_turn` 的设置时机要求——标志 SHALL 在 post_attack buff 管线执行之前被设置，而非在 `_process_dropped_dice()` 中设置

## Impact

- `scripts/skill_system.gd`：提取掉落格子消耗标志计算到 post_attack buff 之前，从 `_process_dropped_dice()` 移除重复逻辑
- `scripts/buff/color_resonance_buff.gd`：删除
- `scripts/buff/color_brand_buff.gd`：新建
- `config/buff.json`：移除 `color_resonance` 条目，新增 `color_brand` 条目
- `scripts/autoload/current.gd`：无改动（`killed_slime_colors` 已存在，color_brand 直接复用）
- `test/scripts/buff/test_combo_buffs.gd`：掉落猎手测试可能需调整（现有测试手动设标志，仍可通过）
- `test/scripts/buff/test_resonance_buffs.gd`：移除 color_resonance 测试，新增 color_brand 测试
