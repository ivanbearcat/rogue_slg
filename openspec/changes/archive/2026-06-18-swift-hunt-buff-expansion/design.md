## Context

当前 buff 系统采用数据驱动管线架构（buff_system.gd），5 个时序 × 4 个生命周期。buff 配置存储在 `config/buff.json`，每个 buff 对应 `scripts/buff/` 下的一个 GDScript 继承 `Buff` 基类。

疾风系现有 3 个可购买 buff + 1 个 overlord，共 4 个。猎杀系现有 5 个可购买 buff + 1 个 overlord，共 6 个。疾风系 buff 缺乏条件驱动的移动力获取机制，所有移动力增益仅有 `movement_plus_one`（无条件+1）。swift_overlord 的"疾风系得分+5%"效果和 overlord 通用模式雷同，缺乏疾风系特色。

## Goals / Non-Goals

**Goals:**
- 为猎杀系新增 1 个击杀阈值类 buff，丰富猎杀系击杀条件维度
- 为疾风系新增 4 个条件移动力 buff，覆盖血量/场况/强敌/连击四种驱动维度
- 修改 swift_overlord 效果为"每移动1格+5%"，强化疾风系"移动=力量"核心理念
- 重命名 move_attack_score_increase 为 swift_amplify，使命名更符合族系风格
- 新增 grids_moved_this_turn 变量支持"移动格数"追踪

**Non-Goals:**
- 进化系 buff 暂不改动
- 不修改 buff_system.gd 核心管线逻辑
- 不修改 Buff 基类接口
- 不新增 buff 时序类型

## Decisions

### D1: 条件移动力 buff 采用动态增减模式

**决策**: 疾风系4个条件移动力 buff（swift_streak、phantom_dash、vigor_sprint、hero_rush）均在 `pre_hero_turn` 时动态检查条件，满足则 `hero_movement += 1`，不满足则 `hero_movement -= 1`。

**替代方案**: 在 `set_buff` 中一次性判断（如 movement_plus_one 模式），但无法响应条件变化。

**理由**: 条件是动态的——连击可能断、史莱姆可能被杀、血量可能掉、精英可能被击败。动态增减让 buff 效果随战况实时变化，增加策略深度。实现参考 swift_overlord 的 `_move_bonus_added` 模式。

### D2: 新增 Current.grids_moved_this_turn 变量

**决策**: 在 `current.gd` 中新增 `grids_moved_this_turn: int`，在 `hero_move()` 中赋值为 `id_path.size() - 1`，在回合结束和撤回移动时重置为 0。

**替代方案**: 用 `hero_grid_index - pre_move_grid_index` 的曼哈顿距离实时计算。

**理由**: 实时计算需要 post_attack 时 pre_move_grid_index 仍有效，但该值在撤回移动时可能被重置。独立变量更可靠，且可用于未来其他 buff。id_path 是 A* 路径，其长度-1 即为实际移动格数，在 hero_move() 中已经计算好，赋值成本极低。

**赋值点**:
- `game_manager.hero_move()`: `Current.grids_moved_this_turn = Current.id_path.size() - 1`
- `game_manager._turn_process()` 回合重置: `Current.grids_moved_this_turn = 0`
- `game_manager._on_undo_move_button_pressed()` 撤回: `Current.grids_moved_this_turn = 0`

### D3: swift_overlord 新效果的时序选择

**决策**: swift_overlord 的"每移动1格+5%得分"在 post_attack 时触发，使用 `Current.grids_moved_this_turn` 计算加成。

**理由**: 和现有 overlord 的 process_buff 时序一致（post_attack），无需改变时序。grids_moved_this_turn 在英雄移动后已有值，攻击时读取正确。

### D4: move_attack_score_increase 重命名策略

**决策**: buff_id 改为 `swift_amplify`，buff_name 改为"疾风增幅"，脚本文件名改为 `swift_amplify_buff.gd`。使用 godot_rename_file 的 update_references 功能自动更新引用。

**理由**: 原名"移动力击杀额外加分"过于冗长且不准确（效果与击杀无关）。新名"疾风增幅"简洁且族系归属清晰。

## Risks / Trade-offs

- **[动态移动力 buff 生命周期]** 动态增减的 `_move_granted` 标记需在 clear_buff 时正确清理 → 在 clear_buff 中统一检查并回退 hero_movement
- **[grids_moved_this_turn 初始化]** 如果英雄未移动就攻击（站桩），grids_moved_this_turn = 0，swift_overlord 加成 = 0% → 符合设计意图（不移动无加成）
- **[grids_moved_this_turn 与金币技能移动]** 金币技能的移动（coin_skill_move）是否也需要计入 → 当前仅计算 hero_move 的移动格数，金币技能移动不计入，可后续按需扩展
- **[重命名影响范围]** move_attack_score_increase 在测试文件中被引用 → 需同步更新测试文件中的 buff_id 和脚本路径
