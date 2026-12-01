## Context

项目是一个基于Godot的Roguelike SLG游戏，buff系统采用数据驱动管线架构：BuffSystem autoload管理5个时序(pre_attack/post_attack/pre_enemy_turn/pre_hero_turn/post_hero_move)×4个生命周期(ONCE/STAGE/ALWAYS/ELITE)的管线。每个buff继承自`Buff`基类，实现`set_buff()/process_buff()/clear_buff()`三个生命周期方法。buff配置数据存储在`res://config/buff.json`，debuff配置存储在`res://config/debuff.json`。

当前8个家族体系：swarm/coin/resonance/desperation/vitality/hunt/swift/evolution，每个家族有一个领主buff(auto_activate=true，家族buff≥4时激活)。

## Goals / Non-Goals

**Goals:**
- 优化buff命名，使名称与效果直观对应
- 调整swarm_heart为机制型效果（史莱姆分裂），增加潮涌系玩法多样性
- 扩充进化系buff数量（从3个增至6个），使进化系领主更易激活
- 新增潮涌系"低数量触发"buff，补充潮涌系在史莱姆稀少时的策略
- 调整slime_tide为条件型效果，削弱无条件生成史莱姆的强度
- 删除crisis_power(与desperation系其他buff定位重叠)
- 清理debuff.json中重复的current_score_down条目
- 确认tax_collector无派系归属

**Non-Goals:**
- 不修改BuffSystem管线架构
- 不修改领主buff的激活机制(≥4激活)
- 不修改任何debuff的脚本逻辑(仅删除重复条目)
- 不修改UI/tooltip格式化逻辑
- 不调整buff价格平衡

## Decisions

### D1: swarm_heart → slime_split 脚本替换策略

**决策**: 创建新的`slime_split_buff.gd`脚本，删除旧的`swarm_heart_buff.gd`。

**理由**: 效果从"数值型得分加成"完全变为"机制型史莱姆分裂"，逻辑无复用价值。新建脚本比修改旧脚本更清晰。

**替代方案**: 在swarm_heart_buff.gd上修改 — 拒绝，因为旧逻辑需完全清除，残留代码易造成混淆。

### D2: slime_split 的触发时机

**决策**: 使用 `pre_hero_turn` 时序（即每回合英雄行动前触发），在`process_buff()`中检查当前场上史莱姆并执行分裂逻辑。

**理由**: "每关史莱姆出生后"对应游戏流程中的回合开始阶段，此时史莱姆已生成完毕。pre_hero_turn是英雄行动前的最后时机，适合执行分裂。

**替代方案**: 使用pre_enemy_turn — 拒绝，因为敌方回合前史莱姆可能已移动，分裂时机不直观。

### D3: swarm_call（潮涌呼唤）的触发机制

**决策**: 使用 `pre_hero_turn` 时序，在`process_buff()`中检查`Current.all_enemy_array.size() < 3`，若满足条件则设置一个标记，使下一回合多生成1个史莱姆。

**理由**: 效果是"下回合多生成1个"，需要在当前回合检测条件并设置标记，下回合的史莱姆生成逻辑读取该标记。

**实现细节**: 在Current中新增`swarm_call_pending: int = 0`变量，process_buff检测条件满足时+1，史莱姆生成流程中读取并消耗该值。

### D4: slime_tide 效果修改

**决策**: 修改`slime_tide_buff.gd`，将`set_buff()`中的`Current.max_hp += 1 / Current.player_hp += 1`移除，改为设置标记变量。在`process_buff()`中检测`Current.player_hp > Current.max_hp * 0.5`，若满足则设置下回合多生成史莱姆的标记。

**理由**: 效果从"无条件增益"改为"条件型增益"，需重写set_buff和process_buff逻辑。复用swarm_call的标记机制（`Current.swarm_call_pending`或新增`slime_tide_pending`）。

**实现细节**: 新增`Current.slime_tide_pending: int = 0`变量。set_buff只创建UI，process_buff中检测HP条件并+1标记。

### D5: 进化系3个新buff的实现模式

**决策**:
- `drop_type_boost`（掉落进化）: 继承模式B（set空 + process算分），post_attack时序，检查`Current.dropped_dice_count`，每掉落1个骰子随机1个骰型倍率+6%
- `random_base_boost`（随机强化）: 继承模式A/B混合，pre_hero_turn时序，30%概率随机1个点数基础分+2
- `random_type_boost`（随机蜕变）: 同上模式，pre_hero_turn时序，30%概率随机1个骰型倍率+4%

**理由**: drop_type_boost与drop_bonus类似但作用于倍率而非基础分，适合post_attack。随机型buff在回合开始触发(pre_hero_turn)，与现有模式一致。

**骰型倍率修改**: 使用`Current.duizi_percent`等属性 + `game_manager._update_multiplier_dict()`，与evolution_overlord保持一致。

### D6: 重命名buff的脚本迁移策略

**决策**: 创建新脚本文件（新ID命名），复制旧脚本逻辑，删除旧脚本文件。buff.json中更新buff_id/buff_name/buff_res/buff_tooltip。

**映射表**:
| 旧ID | 新ID | 旧名称 | 新名称 | 新脚本文件 |
|---|---|---|---|---|
| slime_kill_empower | kill_score_empower | 击杀史莱姆倍率+1% | 击杀增幅 | kill_score_empower_buff.gd |
| drop_bonus | drop_base_boost | 掉落奖励 | 掉落强化 | drop_base_boost_buff.gd |
| kill_base_score_up | kill_base_boost | 击杀基础分提升 | 击杀强化 | kill_base_boost_buff.gd |

**理由**: 新ID更直观地描述效果类型（增幅=倍率加成，强化=基础加成）。

### D7: current_score_down debuff清理

**决策**: debuff.json中有两条current_score_down记录，一条debuff_type为pre_enemy_turn，一条为pre_hero_turn。删除pre_hero_turn版本。两个版本共用同一脚本`current_score_down_buff.gd`，因此脚本不需要修改。

**理由**: 保留pre_enemy_turn（敌方回合前扣分）更符合debuff的惩罚语义。共用脚本无需改动。

### D8: tax_collector 无派系确认

**决策**: 当前buff.json中tax_collector的family已经是`""`（空字符串），tags为`["on_buy", "ramping", "economy", "common"]`。无需修改family字段，但需确认tags中的"economy"不应暗示属于coin家族。

**理由**: tax_collector当前已是无派系，只需确认配置正确即可，无需额外修改。

## Risks / Trade-offs

- **[风险] swarm_heart→slime_split改变潮涌系核心机制** → 缓解：slime_split提供史莱姆数量增长，与潮涌系"数量压制"主题一致，且新增swarm_call补充低数量策略
- **[风险] slime_tide削弱可能影响前期生存** → 缓解：HP>50%条件在前期容易满足，实际削弱有限
- **[风险] 进化系新增3个buff使领主更容易激活** → 缓解：这是预期效果，进化系之前仅3个buff确实偏少
- **[风险] 脚本重命名可能遗漏引用** → 缓解：旧ID在代码中通过buff_meta动态加载，脚本路径由buff.json驱动，不存在硬编码引用
- **[风险] Current新增标记变量需同步初始化** → 缓解：在game_manager的关卡初始化流程中重置新增变量

## Migration Plan

1. 先修改buff.json和debuff.json配置
2. 创建新脚本文件
3. 修改现有脚本(slime_tide_buff.gd)
4. 删除旧脚本文件
5. 在game_manager.gd中添加Current新变量的初始化和史莱姆生成标记的读取逻辑
6. 验证：运行游戏确认所有buff正常注册和触发

## Open Questions

- slime_split的分裂史莱姆类型：是随机类型还是与母体相同？→ 假设随机生成（调用game_manager.spawn_slime_at_random_grid）
- swarm_call和slime_tide的"下回合多生成1个"标记是否共享机制？→ 假设分别使用独立标记变量(swarm_call_pending / slime_tide_pending)
- 新buff的icon资源：新增buff使用`res://icon.svg`作为临时图标
