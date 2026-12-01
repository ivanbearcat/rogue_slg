## Why

当前游戏有两套独立的惩罚系统并行运行：威胁史莱姆系统（每关第3回合出现1只，5种类型，每回合触发减益，击杀停止）和诅咒关卡系统（第3/6/9/12关开始自动给debuff，整关持续，过关清除）。两套系统生命周期不一致（回合级 vs 关卡级），玩家对诅咒debuff缺乏主动权（无法消除只能忍受），且威胁史莱姆的5种效果机制各异导致实现复杂。合并为统一的"精英/BOSS史莱姆+骰型门槛击杀"系统可以简化架构、赋予玩家主动权（击杀消除debuff）、并与核心骰型计分系统深度联动创造策略深度。

## What Changes

- **BREAKING**: 去掉"精英"关卡类型，stage_info.json只保留普通/BOSS两种类型，原精英关(3/6/9)改为普通关+精英史莱姆开局生成
- **BREAKING**: 删除威胁史莱姆系统，移除5种威胁类型（corrosion/curse/plague/parasite/swell）及相关代码（_spawn_threat_slime, _process_threat_slime_effects, threat_slime_array, threat_types, threat_type_colors等）
- **BREAKING**: 删除诅咒关卡自动debuff机制（_set_stage_debuff在关卡开始时的调用），改由精英/BOSS史莱姆出现时施加
- 合并curse_debuff.json的4种温和debuff到debuff.json作为"诅咒debuff"子类，精英史莱姆从该池中随机选择
- 新增精英史莱姆：原精英关(3/6/9)开局生成，带1个随机debuff，击杀后debuff消失，每回合随机4方向移动1格
- 新增骰型门槛击杀机制：精英史莱姆需要特定骰型组合才能击杀（5种门槛：3-对子/3-顺子/3-同色/2-同对/2-同顺），精英骰子必须参与门槛骰型组成
- 新增BOSS史莱姆：第12关开局生成，带1个BOSS debuff，击杀后debuff消失，门槛固定为3-同对或3-同顺
- 新增tooltip系统：精英/BOSS史莱姆显示debuff描述+需要的骰型+骰数
- 修改ScoringAlgorithm：需额外检查是否存在包含精英/BOSS骰子的骰型组合满足门槛（不能只看最高分组合）
- 精英/BOSS未满足门槛时不受影响（普通史莱姆正常死），满足门槛时被击杀且骰子正常参与计分

## Capabilities

### New Capabilities
- `elite-slime`: 精英史莱姆的生成、移动、debuff施加/消除、骰型门槛击杀机制
- `boss-slime`: BOSS史莱姆的生成、移动、BOSS debuff施加/消除、骰型门槛击杀机制
- `dice-type-gate`: 骰型门槛击杀的核心判定逻辑——检查攻击中是否存在包含目标史莱姆骰子的门槛骰型组合

### Modified Capabilities
- `threat-slime`: **BREAKING** — 删除整个威胁史莱姆系统，由elite-slime替代
- `stage-debuff`: **BREAKING** — 删除关卡开始自动施加诅咒debuff的机制，改由精英/BOSS史莱姆出现时施加；合并curse_debuff.json到debuff.json
- `scoring`: 修改计分算法，增加骰型门槛判定（检查包含特定骰子的骰型组合是否满足门槛）

## Impact

- `scripts/game_manager.gd`: 删除威胁史莱姆相关函数，新增精英/BOSS史莱姆生成和移动逻辑，修改关卡初始化流程
- `scripts/slime_small.gd`: 重构threat_type为elite_type/boss_type，新增骰型门槛属性，修改击杀逻辑
- `scripts/autoload/current.gd`: 删除威胁史莱姆追踪变量，新增精英/BOSS史莱姆追踪变量
- `scripts/class/scoring_algorithm.gd`: 新增骰型门槛判定方法
- `scripts/skill_system.gd`: 修改skill_attack流程，增加精英/BOSS门槛判定
- `scripts/autoload/buff_system.gd`: 可能需要新增"精英史莱姆级"debuff生命周期（击杀消除而非过关清除）
- `config/stage_info.json`: 去掉精英关卡类型
- `config/debuff.json`: 合入curse_debuff.json的4种debuff，增加诅咒标记
- `config/curse_debuff.json`: 删除（内容已合入debuff.json）
- `config/boss_debuff.json`: 保留，BOSS史莱姆使用