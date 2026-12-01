## Why

当前12关节奏存在核心问题：3/6/9精英+12BOSS的模式让前期9关缺乏高潮锚点，9→12关之间3关纯普通导致节奏塌陷，9→10关目标分数2.25倍跳跃过于陡峭，且整局只有1个BOSS导致后期紧张感不足。参考Balatro的Ante结构（每Ante末必有BOSS），需要将12关重构为4个章节（每章3关），每章末尾有差异化BOSS，使玩家始终在"向下一个BOSS推进"的状态中。

## What Changes

- **BREAKING** 关卡类型重构：3/6/9关从"精英"改为"BOSS"，2/5/8/10/11关改为"精英"，1/4/7关保持"普通"
- **BREAKING** 分数曲线平滑化：12关目标分数从25k降至11k，消除9→10关的2.25倍跳跃，改为每Ante间~1.5x递增
- **BREAKING** BOSS差异化系统：4个BOSS各有不同门槛骰型、专属debuff、额外精英数量（守门人/变色龙/暴君/混沌王）
- 关卡配置从硬编码改为数据驱动：精英/BOSS判断从 `if count_stage in [3,6,9]` 改为读取 `stage_info.json` 的 `stage_type`
- BOSS生成函数接受配置参数（门槛类型、debuff列表、额外精英数）
- 金币奖励调整：BOSS关8/10/12/15，精英关5，普通关3
- 商店保持每关都有，不做改动
- 不实现BOSS阶段系统

## Capabilities

### New Capabilities
- `boss-differentiation`: 4个BOSS的差异化配置与生成逻辑，包含门槛骰型、专属debuff、额外精英数量
- `data-driven-stage-type`: 关卡类型判断从硬编码改为读取stage_info.json配置

### Modified Capabilities
<!-- 无现有spec需要修改 -->

## Impact

- `config/stage_info.json`：12行数据全部更新（stage_type、target_score、reward_coin、新增boss_*字段）
- `scripts/game_manager.gd`：_spawn_boss_slime()函数签名改为接受配置参数，精英/BOSS判断逻辑改为读JSON
- `config/boss_debuff.json`：可能需要新增BOSS引用的debuff条目（color_chaos、score_cap、dice_decay），或让_spawn_boss_slime同时查找debuff_json_data
- `scripts/autoload/current.gd`：BOSS_GATE_TYPES/BOSS_GATE_COUNT可能被stage_info中的boss_gate_type/boss_gate_count替代
- UI显示：difficulty_icon和tooltip已通过stage_type_icon和stage_type驱动，无需额外改动
