## Why

游戏节奏偏慢，每回合缺乏微决策和短期目标。击杀史莱姆后只有最优骰型得分，剩余骰子完全浪费，玩家缺少"下一回合该做什么"的方向感。跳过回合仅获得+1能量，缺乏有趣的策略取舍。

## What Changes

- 新增"掉落格子"机制：击杀史莱姆后，未参与最优骰型的剩余骰子掉落，玩家可选择1个保留在掉落格子中，与下一回合的骰型组合计算
- **BREAKING** 删除"无骰型"计分：没有组成任何骰型的骰子不再得分，全部掉落
- 修改跳过回合行为：不再+1能量，改为掉落格子获得1个随机骰子（随机颜色+随机点数）
- 掉落格子容量为1，不跨关卡保留，关卡开始时为空，关卡结束时清空
- 掉落格子UI显示在右上角，使用已有史莱姆图片素材

## Capabilities

### New Capabilities
- `drop-slot`: 掉落格子的核心机制——存储、选择、参与骰型计算、跳过回合生成随机骰子

### Modified Capabilities
- `pre-attack-buff`: 攻击结算流程变更——掉落格子骰子参与骰型计算，无骰型不再得分，剩余骰子掉落并可选择保留

## Impact

- `scripts/class/scoring_algorithm.gd`：删除`_count_none()`方法，修改`count_highest_score()`无骰型返回0分
- `scripts/autoload/current.gd`：新增掉落格子变量，删除`none_percent`相关变量，修改跳过回合逻辑
- `config/dice_multiplier.json`：删除无骰型行
- `config/debuff.json`：删除`disable_none`诅咒
- `config/card_level_up.json`：删除无骰型强化卡牌
- `config/buff.json`：`no_attack`buff需适配新跳过回合机制
- `scenes/main.tscn`：右上角新增掉落格子UI区域
- 新增掉落格子选择UI场景和脚本
