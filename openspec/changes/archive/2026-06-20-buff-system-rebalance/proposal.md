## Why

当前buff系统存在以下问题：部分buff命名与效果不直观（如slime_kill_empower/drop_bonus/kill_base_score_up），部分buff家族归属不合理（tax_collector应属无派系），部分buff效果需要调整平衡性（如swarm_heart从纯数值改为机制型），以及进化系buff数量不足需要扩充。本次改动旨在优化buff命名、调整家族归属、增删buff以改善游戏平衡性和玩法多样性。

## What Changes

- **修改** tax_collector 的 family 从 `""` 保持为 `""`（确认无派系，移除 tags 中不合理的 economy 标签归类，确保不属于任何家族）
- **修改** swarm_heart 效果从"每有3个存活史莱姆+10%倍率"改为"每关史莱姆出生后，每个都有15%概率分裂出新史莱姆"；名称改为"史莱姆分裂"，ID改为 `slime_split`
- **删除** crisis_power buff，同步删除 buff.json 对应条目和脚本文件
- **删除** debuff.json 中 current_score_down 的 pre_hero_turn 时序版本，保留 pre_enemy_turn 版本
- **新增** 潮涌系buff：史莱姆数量<3时下回合多生成1个史莱姆（ID: `swarm_call`，名称: "潮涌呼唤"）
- **修改** slime_tide 效果从"生命上限+1并恢复1HP，每回合多生成1个史莱姆"改为"生命>50%时，下回合多生成1个史莱姆"
- **新增** 进化系buff：每掉落1个骰子，随机1个骰型倍率+6%（ID: `drop_type_boost`，名称: "掉落进化"）
- **新增** 进化系buff：每回合开始30%概率随机1个点数基础分+2（ID: `random_base_boost`，名称: "随机强化"）
- **新增** 进化系buff：每回合开始30%概率随机1个骰型倍率+4%（ID: `random_type_boost`，名称: "随机蜕变"）
- **重命名** slime_kill_empower → `kill_score_empower`（名称: "击杀增幅"），效果不变
- **重命名** drop_bonus → `drop_base_boost`（名称: "掉落强化"），效果不变
- **重命名** kill_base_score_up → `kill_base_boost`（名称: "击杀强化"），效果不变
- **同步更新** buff.json 中所有受影响buff的 buff_id、buff_name、buff_res、buff_tooltip 等字段

## Capabilities

### New Capabilities
- `swarm-call`: 潮涌系新增buff — 史莱姆数量<3时下回合多生成1个史莱姆
- `drop-type-boost`: 进化系新增buff — 每掉落1个骰子随机1个骰型倍率+6%
- `random-base-boost`: 进化系新增buff — 每回合开始30%概率随机1个点数基础分+2
- `random-type-boost`: 进化系新增buff — 每回合开始30%概率随机1个骰型倍率+4%

### Modified Capabilities
- `slime-split`（原swarm_heart）: 效果从数值型改为机制型（史莱姆分裂），ID和脚本路径变更
- `slime-tide`: 效果从生命上限+1改为生命>50%时生成史莱姆
- `buff-rename`: slime_kill_empower/drop_bonus/kill_base_score_up 重命名及对应脚本/配置更新
- `tax-collector-family`: 确认无派系归属
- `debuff-cleanup`: 删除current_score_down的pre_hero_turn时序版本

## Impact

- **buff.json**: 新增4条记录，修改5条记录，删除1条记录（crisis_power）
- **debuff.json**: 删除1条记录（current_score_down的pre_hero_turn版本）
- **scripts/buff/**: 新增4个脚本，删除1个脚本（crisis_power_buff.gd），重命名3个脚本，修改2个脚本（slime_tide_buff.gd, swarm_heart→slime_split_buff.gd）
- **scripts/debuff/**: 删除1个脚本（current_score_down_buff.gd的pre_hero_turn版本，若两个版本共用脚本则需修改逻辑）
- **game_manager.gd**: 可能需要调整slime_tide和swarm_heart相关的外部流程代码
- **BuffSystem**: 无需修改（管线架构不变）
- **测试文件**: 需同步更新引用旧ID的测试用例
