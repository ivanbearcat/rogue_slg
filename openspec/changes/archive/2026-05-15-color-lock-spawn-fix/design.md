## Context

颜色锁定buff（color_lock_buff.gd）当前在 process_buff() 中独立生成史莱姆，绕过了 _pre_create_slime() 的正常流程。点数锁定buff（point_lock_buff.gd）则通过修改现有骰子实现，更合理。关卡切换时史莱姆是延续上一关的状态（不清除），所以场上通常有史莱姆可供点数锁定修改。

## Goals / Non-Goals

**Goals:**
- 将颜色锁定从"场上强制生成"改为"出生时保证"，融入 _pre_create_slime() 流程
- 不额外增加场上史莱姆数量
- 增加1回合延迟，提升策略深度（杀了要等一回合才补）
- 保持点数锁定不变（修改现有骰子）

**Non-Goals:**
- 不修改点数锁定buff的实现
- 不修改关卡切换时史莱姆的延续逻辑
- 不修改 _pre_create_slime() 的距离约束等核心逻辑

## Decisions

### D1: 颜色锁定改为在 _pre_create_slime() 中替换

**决策**: 在 _pre_create_slime() 生成史莱姆列表后，检查是否有颜色锁定buff激活，如果有，将出生列表中的一个史莱姆场景替换为目标颜色场景。

**理由**: 融入出生系统，不额外增加史莱姆数量，有1回合延迟增加策略感。

**实现**: 在 _pre_create_slime() 的 `for grid_index in create_slime_grid_index_array` 循环后，遍历 BuffSystem 中的 pre_enemy_turn_buff_always 和 pre_enemy_turn_buff_stage，找出所有 color_lock_buff，收集需要保证的颜色，然后替换出生列表中的场景。

### D2: color_lock_buff.gd 的 process_buff() 改为空操作

**决策**: color_lock_buff.gd 的 process_buff() 不再执行任何逻辑，只保留 set_buff() 和 clear_buff()。

**理由**: 颜色锁定的实际逻辑移到了 _pre_create_slime() 中，buff本身只需要注册/注销即可。buff的存在（在BuffSystem列表中）就是信号，_pre_create_slime() 通过检查buff列表来判断需要保证哪些颜色。

### D3: 多个颜色锁定的处理

**决策**: 如果有多个颜色锁定buff（如绿色锁定+红色锁定），每个保证一种颜色，按顺序替换出生列表中的不同史莱姆。

**理由**: 4个颜色锁定都买的话，出生列表中4个位置分别保证4种颜色，这很合理。但出生数量可能少于锁定数量（如只出生3个但有4个锁定），此时按优先级（buff在列表中的顺序）保证前N个。

### D4: tooltip更新

**决策**: 颜色锁定buff的tooltip从"保证场上至少有1个X色史莱姆"改为"下次出生的史莱姆中保证有X色"。

## Risks / Trade-offs

- **[1回合延迟]** 杀了目标颜色后要等一回合才补，期间可能没有该颜色 → 这是设计意图，增加策略深度
- **[第一回合]** 游戏开始时场上没有史莱姆，颜色锁定在第一次 _pre_create_slime() 时生效 → 自然衔接，没有问题
- **[出生数量不足]** 如果只有1个出生名额但有2个颜色锁定，只能保证1个 → 按buff顺序优先保证，合理
