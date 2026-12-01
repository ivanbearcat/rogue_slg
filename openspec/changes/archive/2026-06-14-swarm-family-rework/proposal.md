## Why

潮涌系(swarm)的显示名称仍残留"蜂群"字样，与霸主名称"潮涌霸主"不一致；潮涌霸主当前效果（基于家族累计得分的5%/只加成）与史莱姆共鸣效果高度重叠且缺乏特色；史莱姆共鸣需要重新设计为增加史莱姆数量的效果以强化潮涌系"数量压制"的主题。

## What Changes

- 所有"蜂群"显示文本替换为"潮涌"，"蜂群系"替换为"潮涌系"（仅显示层，`family: "swarm"` 逻辑标识符不变）
- **BREAKING**: 潮涌霸主效果重做：从"每有1个存活史莱姆，蜂群系得分额外+5%"改为"每有1个史莱姆存活，以这次得分为基础，额外增加3%倍率的分数"
- **BREAKING**: 史莱姆共鸣效果重做：从"每有1个史莱姆存活，以这次得分为基础，额外增加3%倍率的分数"改为"每击杀1个史莱姆，30%概率生成1个新史莱姆"（逐只判定：击杀N只= N次独立30%掷骰）

## Capabilities

### New Capabilities
- `slime-resonance-rework`: 史莱姆共鸣效果重设计——击杀增殖机制（每击杀1只史莱姆30%概率生成新史莱姆）

### Modified Capabilities
- `slime-resonance-buff`: 史莱姆共鸣的行为完全变更，从分数加成改为击杀增殖
- `buff-overlord`: 潮涌霸主效果变更，从家族累计乘数改为单次得分线性叠加

## Impact

- `config/buff.json`：潮涌霸主tooltip、史莱姆共鸣tooltip和效果脚本引用
- `scripts/buff/swarm_overlord_buff.gd`：process_buff逻辑重写
- `scripts/buff/slime_resonance_buff.gd`：process_buff逻辑完全重写（从分数加成改为击杀增殖+史莱姆生成）
- `scripts/tooltip_formatter.gd`：FAMILY_NAMES和OVERLORD_EFFECTS中"蜂群"→"潮涌"
- `test/scripts/buff/test_swarm_buffs.gd`：测试注释和断言更新
- 依赖史莱姆生成机制的代码（需确认生成史莱姆的API调用方式）
