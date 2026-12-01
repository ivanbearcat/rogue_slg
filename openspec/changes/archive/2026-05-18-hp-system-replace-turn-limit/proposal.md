## Why

当前每关卡限制10回合的机制是纯时间压力，和场上局势无关。史莱姆只是"站在那里等着被杀"，不对玩家造成任何直接损失，导致前7回合几乎没有紧迫感。血量系统让史莱姆数量本身变成压力源，和核心玩法（击杀史莱姆）形成完美闭环，创造"清场→安全→史莱姆累积→压力→再清场"的拉扯节奏。

## What Changes

- **BREAKING** 移除10回合硬限制作为失败条件，改为HP≤0时游戏结束
- **BREAKING** 移除回合数作为胜利条件的一部分（当前要求count_round≤10）
- 新增玩家HP系统：初始5HP，初始上限5，跨关继承，溢出消失
- 新增回合结束扣血机制：根据场上史莱姆数量阶梯扣血（0只→-0, 1-3只→-1, 4-6只→-2, 7+只→-3）
- 新增生命史莱姆：每关HP≤3时出现1只，击杀+3HP，不计入扣血数量，粉色边框
- 新增升级回血：每升1级+1HP
- 新增等级成长：每5级HP上限+1，同时HP+1
- 新增商店血药：3金币→+2HP
- 修改过关奖励：剩余HP×1=金币（替代原来的10-回合数）
- 修改UI：隐藏回合船进度条，在船位置放心形血条，保留回合数显示
- 适配现有buff：turn_plus_one→"第一回合不扣血"，late_bloom保留"回合≥7时+25%"

## Capabilities

### New Capabilities
- `hp-system`: 玩家血量系统——HP值、上限、扣血阶梯、跨关继承、等级成长
- `life-slime`: 生命史莱姆——HP≤3时出现、击杀+3HP、不计入扣血数量
- `hp-ui`: 血量UI——心形血条替代回合船、HP数值显示

### Modified Capabilities
- `turn-system`: 回合失败条件从count_round>10改为HP≤0，移除回合数胜利条件限制
- `stage-reward`: 过关奖励从剩余回合金币改为剩余HP金币

## Impact

- `scripts/autoload/current.gd`：新增player_hp、max_hp变量，修改count_round相关逻辑
- `scripts/game_manager.gd`：修改_pre_hero_turn_begin()失败条件、_check_stage_clear()胜利条件、_turn_clean()增加扣血逻辑、新增_create_life_slime()和_apply_hp_damage()
- `scripts/slime_small.gd`：新增life_slime标识
- UI场景：隐藏回合船，新增心形血条
- `config/buff.json`：适配turn_plus_one和late_bloom
- `scripts/buff/turn_plus_one_buff.gd`：逻辑改为"第一回合不扣血"
- `scripts/buff/late_bloom_buff.gd`：保留原有逻辑不变
