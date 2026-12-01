## Why

当前6个buff和13个debuff的ID/名称采用英文直译或功能描述式命名（如`full_range_slime_double_score`、`disable_points`），既冗长又缺乏辨识度，与游戏中其他buff的诗意化命名风格（如"狂潮碾压"、"铁壁"、"嗜血战意"）不统一。需要根据效果重新设计ID和名称，使其简洁、有辨识度、风格一致。

## What Changes

**BREAKING** - 以下6个buff的`buff_id`和`buff_name`将变更：

| 旧ID | 旧名称 | 效果 | 新ID | 新名称 |
|---|---|---|---|---|
| full_range_slime_double_score | 技能打满分数翻倍 | 攻击范围全满+40%得分 | full_range_assault | 满域强袭 |
| attack_power_slime_score_increase | 击杀能量史莱姆 | 击杀能量史莱姆+40%得分 | power_slime_bounty | 能量猎赏 |
| power_attack_score_increase | 使用能量击杀加分 | 使用能量时+30%得分 | power_surge | 能量涌动 |
| power_slime_plus_one | 能量史莱姆+1 | 能量史莱姆数+1 | extra_power_slime | 额外能量 |
| max_power_puls_one | 能量上限+1 | 能量上限+1 | power_cap_up | 能量扩容 |
| free_refresh_one_times | 免费刷新商店一次 | 免费刷新1次 | free_refresh | 免费刷新 |

**BREAKING** - 以下13个debuff的`debuff_id`和`debuff_name`将变更：

| 旧ID | 旧名称 | 效果 | 新ID | 新名称 |
|---|---|---|---|---|
| disable_points | 禁用1种点数 | 随机1种骰面分数→0 | point_seal | 点数封印 |
| disable_dice_type | 禁用1种骰型 | 随机1种骰型倍率→0 | type_seal | 骰型封印 |
| target_score_up | 目标分数上升 | 目标分+1% | score_pressure | 分数施压 |
| current_score_down | 当前分数下降 | 总分-2% | score_drain | 分数流失 |
| move_down | 移动力下降 | 移动力-1 | leg_shackles | 腿镣 |
| no_power_slime | 无能量史莱姆 | 取消能量史莱姆高亮 | power_slime_blind | 能量致盲 |
| power_current_score_down | 使用能量扣分 | 使用能量时-10% | power_backlash | 能量反噬 |
| reroll_slime | 重掷史莱姆 | 重掷所有史莱姆 | slime_chaos | 史莱姆混沌 |
| slime_current_score_down | 史莱姆下降分数 | 每敌人×0.5% | swarm_drain | 虫群侵蚀 |
| slime_move | 史莱姆移动 | 每回合史莱姆移动1格 | slime_migration | 史莱姆迁徙 |
| no_drop_slot | 禁用掉落格子 | 掉落槽持续清空 | drop_ban | 掉落禁令 |
| score_cap | 得分上限 | 单次得分≤目标40% | score_ceiling | 分数穹顶 |
| attack_score_down | 攻击得分下降 | 攻击得分-15% | attack_weaken | 攻击削弱 |

## Capabilities

### New Capabilities
- `buff-id-rename`: 6个buff的ID/名称重命名，涉及buff.json、脚本文件名、脚本内部引用、图标路径
- `debuff-id-rename`: 13个debuff的ID/名称重命名，涉及debuff.json、脚本文件名、脚本内部引用、图标路径

### Modified Capabilities

## Impact

- **配置文件**: `config/buff.json`（6条）、`config/debuff.json`（13条）的`buff_id`/`debuff_id`、`buff_name`/`debuff_name`字段
- **脚本文件**: 19个脚本文件需重命名（`旧ID_buff.gd` → `新ID_buff.gd`），脚本内部如有自引用也需同步
- **图标资源**: buff的`buff_icon`路径如包含旧ID则需重命名图标文件；debuff图标路径同理
- **全局引用**: `game_manager.gd`、`buff_system.gd`、测试文件等中按ID查询的代码需同步更新
- **测试文件**: `test/scripts/buff/` 下涉及旧ID的测试用例需同步更新
