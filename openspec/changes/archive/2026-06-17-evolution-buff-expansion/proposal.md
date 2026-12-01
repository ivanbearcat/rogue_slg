## Why

进化系(evolution)当前仅有4个buff，领主激活门槛≥4极难达成，导致进化系几乎无法触发领主效果。同时进化系缺乏概率型增益和倍率轴buff，玩法单一。此外，`movement_plus_one`已被疾风系条件移动力buff完全替代，属于冗余配置需要清理。

## What Changes

- **删除** `movement_plus_one` buff：移除 config/buff.json 条目、脚本文件、.uid文件、相关测试
- **新增** 进化系buff `evolution_dice_boost`（进化骰力）：每回合30%概率随机一项基础点数分值+3，累积型
- **新增** 进化系buff `evolution_multiplier_boost`（进化倍率）：每回合30%概率随机一项骰型倍率+3%，累积型
- **新增** 进化系buff `drop_multiplier_bonus`（掉落倍率）：每掉落1个骰子随机骰型倍率+2%
- **修改** `drop_bonus`：效果从"每掉落1个骰子随机1个点数基础分+1"改为"每掉落1个骰子随机1个点数基础分+2"
- **修改** `evolution_overlord`：效果从"所有基础分额外+1"改为"每回合随机一项基础点数分值+1，每回合随机一项骰型倍率+1%"，累积型

## Capabilities

### New Capabilities
- `evolution-dice-boost`: 进化骰力buff——30%概率随机基础点数+3的累积型增益
- `evolution-multiplier-boost`: 进化倍率buff——30%概率随机骰型倍率+3%的累积型增益
- `drop-multiplier-bonus`: 掉落倍率buff——每掉落1骰子随机骰型倍率+2%
- `movement-plus-one-removal`: 清理已废弃的movement_plus_one buff

### Modified Capabilities
- `buff-family-config`: drop_bonus效果数值从+1改为+2，evolution_overlord效果重定义

## Impact

- **config/buff.json**: 删除1个条目，新增3个条目，修改2个条目
- **scripts/buff/**: 删除 movement_plus_one_buff.gd + .uid，新增3个buff脚本
- **scripts/buff/evolution_overlord_buff.gd**: 重写process_buff逻辑
- **scripts/buff/drop_bonus_buff.gd**: 修改数值+1→+2
- **test/scripts/buff/**: 删除movement_plus_one相关测试，新增3个buff测试
- **进化系阵容**: 从4个扩至6个，领主激活门槛更容易达到
- **掉落策略**: drop_bonus + drop_multiplier_bonus 双重加成，掉落成为正收益路径
