## Why

当前关卡结构为4个Ante的"普通→精英→BOSS"循环，每3关就遇到精英+BOSS，节奏过于紧凑。具体问题：第2关就遇精英（新手还没理解机制就受诅咒）、每周期仅1关普通缺乏金币积累期、后期10-11关连续精英导致诅咒过载。需要更宽松的前期节奏和渐进式压力曲线。

## What Changes

- **BREAKING**: 12关结构从"4×3关循环"改为"3×4关循环"，采用"普通→普通→精英→BOSS"的基础模式
- 第3周期末尾改为"普通→精英→精英→BOSS"（保留终局高压叙事）
- 移除暴君BOSS（关9），保留3个BOSS：守门人(关4)→变色龙(关8)→混沌王(关12)
- BOSS诅咒规则改为数据驱动：`boss_fixed_curses`（固定诅咒列表）+ `boss_curse_count`（随机诅咒数量）
- 第1个BOSS(关4): 1随机诅咒；第2个BOSS(关8): 2随机诅咒；第3个BOSS(关12): 1固定诅咒(attack_score_down) + 2随机诅咒
- 目标分数曲线重新校准，适配新的4关周期结构
- 金币奖励曲线适配新结构

## Capabilities

### New Capabilities
- `boss-curse-config`: BOSS诅咒从硬编码`randi_range(1,2)`改为从stage_info.json读取`boss_fixed_curses`和`boss_curse_count`字段，支持固定诅咒+随机诅咒的组合

### Modified Capabilities
- `data-driven-stage-type`: 关卡类型分布从4×3改为3×4周期结构，关卡1-12的stage_type重新分配
- `boss-differentiation`: 从4个BOSS改为3个BOSS，移除暴君(tyrant)；分数曲线和金币奖励重新校准；BOSS诅咒规则改为配置驱动
- `stage-debuff`: 诅咒分布随关卡结构变化调整，精英关位置从2/5/8/10/11改为3/7/10/11，BOSS关诅咒数量改为1/2/3渐进

## Impact

- **config/stage_info.json**: 12关配置完全重写（类型、分数、金币、BOSS参数）
- **scripts/game_manager.gd**: `_spawn_boss_slime()`诅咒逻辑从硬编码`randi_range(1,2)`改为读取配置
- **GAMEPLAY_DESIGN_CURRENT.md**: 关卡表（§十二）和游戏流程总览（§十七）需同步更新
- **金帀经济**: 总收入从79金降至68金（-14%），但诅咒也从9个降至10个（分布更合理）
