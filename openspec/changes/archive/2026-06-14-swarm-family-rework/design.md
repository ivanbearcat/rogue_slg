## Context

潮涌系(swarm)是围绕"史莱姆数量"构建的buff家族，当前存在三个问题：
1. 显示层残留"蜂群"字样，与霸主名"潮涌霸主"不一致
2. 潮涌霸主效果（基于家族累计得分的5%/只加成）与史莱姆共鸣（基于单次攻击得分的3%/只加成）高度重叠
3. 史莱姆共鸣效果移给潮涌霸主后，需要新效果替代

当前史莱姆生成机制：
- `game_manager._pre_create_slime()`：预计算空位并实例化史莱姆节点（存入`_slime_create_array`）
- `game_manager._create_slime()`：将预生成的史莱姆加入场景树（`enemys.add_child`）
- `Current.slime_create_num`：控制每回合生成数量（基础3，后期6）
- `slime_plus_one`buff通过game_manager硬编码检查buff_id来增加`slime_create_num`
- **没有任何buff脚本直接调用史莱姆生成API**，所有生成逻辑在game_manager中

关键变量：
- `Current.slime_die_sum`：本次攻击击杀的史莱姆总数
- `Current.all_enemy_array`：场上所有存活史莱姆（getter）
- `Current.once_total_score`：本次攻击得分
- `Current.total_score`：当前总分

## Goals / Non-Goals

**Goals:**
- 统一潮涌系显示名称为"潮涌"/"潮涌系"
- 潮涌霸主改为基于单次攻击得分的3%/只线性叠加（与原史莱姆共鸣机制一致）
- 史莱姆共鸣改为击杀增殖：每击杀1只史莱姆30%概率生成1个新史莱姆（逐只独立判定）

**Non-Goals:**
- 不修改`family: "swarm"`逻辑标识符
- 不修改其他派系的buff
- 不修改史莱姆生成的底层机制（`_pre_create_slime`/`_create_slime`）
- 不修改潮涌系其他buff（多生成1史莱姆、潮涌之心、狂潮碾压等）

## Decisions

### D1: "蜂群"→"潮涌" 仅替换显示层中文

**选择**: 只修改tooltip、FAMILY_NAMES、OVERLORD_EFFECTS、测试注释中的"蜂群"文本
**理由**: `family: "swarm"`是逻辑标识符，被`BuffSystem.get_family_count("swarm")`等代码广泛使用，改动风险远大于收益

### D2: 潮涌霸主效果改为基于once_total_score

**选择**: `bonus = roundi(once_total_score * slime_count * 0.03)`，与原史莱姆共鸣公式完全一致
**理由**: 用户明确指定"每有1个史莱姆存活，以这次得分为基础，额外增加3%倍率的分数"。原实现用`accumulated`（家族累计）作为基数，改为`once_total_score`（单次攻击得分）更直观且与同族其他buff一致

### D3: 史莱姆共鸣改为击杀增殖，通过game_manager暴露的API生成史莱姆

**选择**: buff脚本中调用`game_manager`的方法来生成史莱姆。具体方案：
- 在`game_manager`中新增公开方法`spawn_slime_at_random_grid(count: int)`，封装空位查找+实例化+加入场景树的逻辑
- 史莱姆共鸣的`process_buff()`中：读取`Current.slime_die_sum`，对每只击杀独立30%掷骰，累计生成数量，调用`spawn_slime_at_random_grid(spawn_count)`

**替代方案**: 直接在buff脚本中复制史莱姆生成逻辑 → 拒绝，违反DRY且与game_manager的生成流程耦合
**替代方案**: 通过修改`Current.slime_create_num`让下回合多生成 → 拒绝，延迟一回合生效，不符合"击杀后立即增殖"的设计意图

### D4: 新史莱姆的触发时机为post_attack_buff

**选择**: 史莱姆共鸣保持`post_attack_buff`类型不变
**理由**: 击杀增殖需要知道击杀数量（`slime_die_sum`），该值在攻击结算后才可用。`post_attack_buff`时机正确

### D5: 新史莱姆共鸣的buff配置更新

**选择**:
- `buff_name`: "击杀增殖"（替代"史莱姆共鸣"）
- `buff_tooltip`: "每击杀1个史莱姆，30%概率生成1个新史莱姆"
- `buff_type`: "post_attack_buff"（不变）
- `buff_price`: 5（不变）
- `family`: "swarm"（不变）
- `tags`: 更新为 `["on_kill", "slime_count", "linear", "aggression", "common"]`

## Risks / Trade-offs

- **[风险] buff中调用game_manager方法生成史莱姆，时序可能与回合流程冲突** → 缓解：`spawn_slime_at_random_grid`在加入场景树后`await get_tree().process_frame`确保注册到`all_enemy_array`，与现有`_create_slime`流程一致
- **[风险] 击杀增殖可能使场上史莱姆数量爆炸** → 缓解：30%概率+空位限制自然形成上限；若无空位则不生成
- **[风险] 新生成的史莱姆在同一回合内被其他buff重复计算** → 缓解：`post_attack_buff`在攻击结算后触发，新生成的史莱姆不会影响本次攻击的得分计算
