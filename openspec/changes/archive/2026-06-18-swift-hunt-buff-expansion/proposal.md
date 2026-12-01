## Why

疾风系和猎杀系 buff 数量不足，玩家难以凑齐 4 个同族系 buff 来激活 overlord 领主。疾风系现有 buff 偏向"无条件移动力+1"和"线性得分加成"，缺乏条件驱动的移动力获取和移动力→得分的特色转化机制。猎杀系缺乏"击杀数量阈值"类 buff。同时 swift_overlord 的"疾风系得分+5%"效果过于平淡，不符合疾风系"移动=力量"的核心理念。

## What Changes

- 新增猎杀系 buff `hunt_pursuit`（猎杀追击）：击杀≥3只史莱姆时+25%分数
- 新增疾风系 buff `swift_streak`（疾风连击）：连续得分回合≥2时移动力+1
- 新增疾风系 buff `phantom_dash`（残影疾步）：场上史莱姆≥5时移动力+1
- 新增疾风系 buff `vigor_sprint`（旺盛疾跑）：HP≥80%时移动力+1
- 新增疾风系 buff `hero_rush`（英雄冲锋）：精英/BOSS在场时移动力+1
- 重命名 `move_attack_score_increase` → `swift_amplify`（疾风增幅），效果不变
- **修改 `swift_overlord` 效果**：移动力+1 不变，得分效果从"疾风系得分+5%"改为"攻击时本回合每移动过1格+5%得分"
- 新增 `Current.grids_moved_this_turn` 变量追踪本回合移动格数

## Capabilities

### New Capabilities

- `hunt-pursuit-buff`: 猎杀系新 buff，击杀≥3只史莱姆时以单次得分为基础+25%分数
- `swift-conditional-movement-buffs`: 疾风系4个条件移动力 buff（疾风连击、残影疾步、旺盛疾跑、英雄冲锋），pre_hero_turn 时动态检查条件增减移动力
- `grids-moved-tracking`: 新增 Current.grids_moved_this_turn 变量，在 hero_move/回合结束/撤回移动三处维护

### Modified Capabilities

- `buff-family-config`: swift_overlord 效果从"疾风系得分+5%"改为"每移动1格+5%得分"，buff.json 和脚本需更新
- `data-driven-buff-pipeline`: move_attack_score_increase 重命名为 swift_amplify，buff_id/buff_name/脚本文件名变更

## Impact

- `config/buff.json`: 新增 5 个 buff 条目，修改 swift_overlord tooltip，修改 move_attack_score_increase → swift_amplify
- `scripts/buff/`: 新增 5 个 buff 脚本，重命名 1 个脚本，修改 swift_overlord_buff.gd
- `scripts/autoload/current.gd`: 新增 grids_moved_this_turn 变量
- `scripts/game_manager.gd`: hero_move() 中赋值 grids_moved_this_turn，_turn_process() 和撤回移动中重置
- `test/scripts/buff/`: 更新 move_attack_score_increase 相关引用为 swift_amplify
