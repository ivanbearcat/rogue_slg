## Context

当前 `skill_system.gd` 的 `skill_attack()` 流程中，`Current.slime_die_sum` 统计攻击范围内所有被击杀的史莱姆数量（排除门槛未通过的精英/Boss）。击杀增幅和击杀强化两个buff使用此计数作为触发次数。

`Current.scored_dice_info` 已在 `skill_attack()` 中计算并存储，格式为 `[[color, point], ...]`，包含所有参与了骰型计分的骰子原始数据。该数据在史莱姆死亡循环之前就已设置好（line 84），可直接使用。

## Goals / Non-Goals

**Goals:**
- 新增 `pattern_kill_sum` 变量，仅统计凑成骰型的击杀数
- 击杀增幅和击杀强化改用新变量
- 消耗匹配确保数量准确（scored_dice_info 中有几个 [color, point] 就匹配几个）
- buff.json 描述同步更新
- 保持 `slime_die_sum` 不变，供其他buff继续使用

**Non-Goals:**
- 不修改其他使用 `slime_die_sum` 的buff逻辑
- 不修改 scoring_algorithm 本身
- 不改变游戏平衡性数值（倍率+3%、基础分+1的数值不变）

## Decisions

### 1. 匹配方式：消耗式匹配

用 `scored_dice_info.duplicate()` 创建副本，每匹配到一个被击杀史莱姆的 [color, point] 就从副本中 `remove_at(idx)`。这样确保：
- 多个相同骰子都能正确匹配（如3个[red,3]组成对子，3个都触发）
- 超过骰型所需数量的骰子不会多算

**不使用**简单的 `slime_dice in scored_check`（存在性检查），因为那会导致同色同点数的史莱姆被重复计算。

### 2. slime_color_dict 提前到函数开头

当前 `slime_color_dict` 定义在精英门槛检查的局部作用域（line 56-61），史莱姆死亡循环也需要用到。将其提取到 `skill_attack()` 函数开头作为共享字典。

### 3. 变量重置位置

`Current.pattern_kill_sum = 0` 在两处重置：
- `skill_system.gd` 的史莱姆死亡循环开头（与 `slime_die_sum = 0` 同位置）
- `game_manager.gd` 的回合重置处（与 `slime_die_sum = 0` 同位置，line 403 附近）

### 4. Current 变量声明

在 `current.gd` 的 `slime_die_sum` 旁边新增 `var pattern_kill_sum: int`，注释说明用途。

## Risks / Trade-offs

- **平衡性风险**: 两个buff触发频率降低，当玩家骰型组合不好时buff效果显著减弱。这是设计意图（强化"骰型+击杀"联动策略），但可能使这两个buff在高难度关卡中价值下降。
- **slime_color_dict 重复定义**: 提取到函数开头后，局部作用域的临时变量变为函数级变量，作用域扩大但无副作用。
- **scored_dice_info 包含掉落格子骰子**: 掉落格子的骰子参与计分但在 `all_enemy_array` 的史莱姆死亡循环中不会被遍历到（它们不是敌人），所以不会误匹配。无需特殊处理。
