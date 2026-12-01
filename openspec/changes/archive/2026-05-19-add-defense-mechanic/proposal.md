## Why

当前HP扣血系统使用硬编码阶梯（1~3史莱姆→1血，4~6→2血，7+→3血），1个史莱姆就掉1血，缺乏防御维度的策略深度。玩家无法通过投资防御来减少伤害，只能被动承受。引入防御机制可以让玩家在"进攻（加分）"和"防御（减伤）"之间做出策略选择，增加rogue的成长维度。

## What Changes

- 新增防御属性 `player_defense`，初始值2，核心公式 `damage = max(0, ceil((slime_count - defense) / 3))`
- `_apply_hp_damage()` 从硬编码阶梯改为公式化计算
- 新增3个防御buff：铁壁（防御+1）、荆棘护甲（防御+1但多生成1史莱姆）、生命壁垒（HP≤3时防御+2）
- 新增2个破防debuff：破甲（本关防御-2，STAGE）、脆弱（每回合防御-1递减，STAGE，BOSS专属）
- **BREAKING** 修改现有 slime_plus_one buff：增加生命上限+1效果

## Capabilities

### New Capabilities
- `defense-mechanic`: 防御属性、伤害公式、防御buff/debuff的完整机制

### Modified Capabilities
- `late-turn-danger`: 防御机制改变了HP扣血的计算方式，影响后期回合的危险程度评估

## Impact

- `scripts/autoload/current.gd`: 新增 `player_defense` 变量
- `scripts/game_manager.gd`: 修改 `_apply_hp_damage()` 函数
- `scripts/buff/slime_plus_one_buff.gd`: 增加 max_hp+1 效果
- 新增5个buff/debuff脚本文件
- `config/buff.json`: 追加3个buff条目
- `config/debuff.json`: 追加1个debuff条目（armor_break）
- `config/boss_debuff.json`: 追加1个debuff条目（fragile）
