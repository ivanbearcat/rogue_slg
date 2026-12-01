## Why

当前升级自动+1HP是被动回血，玩家无法通过操作影响回血，缺乏拉扯感。同时扣血公式迫使玩家必须尽量清场，导致无法留足够史莱姆做大骰型（同对/同顺），策略空间被压缩成"保守清场"一条路。需要将回血从"成长白送"改为"操作驱动"，并通过生存BUFF让后期玩家敢留史莱姆追求高分。

## What Changes

- **BREAKING**: 移除升级+1HP机制（`_pending_level_up_hp_bonus`），升级不再回血
- 新增得分累计回血机制：单关内累计得分达到阈值回1HP，回血后阈值上涨，过关清零
- 升级效果改为：每5级仍+1 max_hp（上限成长保留），升级卡牌仍专注得分
- 新增 `vitality`(生机) 家族8个BUFF：铁胃、嗜血本能、战意高昂、逆境翻盘、以战养战、死线行者、战场补给、生机霸主
- 在 `buff_system.gd` 的 overlord 注册表中新增 vitality→vitality_overlord 映射
- 在 `current.gd` 中新增得分回血相关变量（累计分、阈值、涨幅等）
- 修改 `_apply_hp_damage()` 支持铁胃的最终伤害-1和死线行者的低血减半
- 修改 `_check_and_level_up()` 移除 `_pending_level_up_hp_bonus += 1` 逻辑
- 修改 `_apply_level_up_hp_bonus()` 移除或重构

## Capabilities

### New Capabilities
- `score-heal`: 得分累计回血核心机制（阈值、累计、触发、关卡重置）
- `vitality-buffs`: 生机家族8个生存回血BUFF（铁胃/嗜血本能/战意高昂/逆境翻盘/以战养战/死线行者/战场补给/生机霸主）

### Modified Capabilities
- `level-up-hp`: 升级不再+1HP，仅保留每5级+1 max_hp上限成长

## Impact

- `scripts/autoload/current.gd`: 新增得分回血变量，修改player_hp/max_hp setter
- `scripts/game_manager.gd`: 修改_apply_hp_damage()、_check_and_level_up()、_apply_level_up_hp_bonus()、回合结算流程
- `scripts/autoload/buff_system.gd`: 新增vitality→vitality_overlord映射
- `scripts/buff/buff.gd`: 无变更（family/tags/requires已支持）
- `config/buff.json`: 新增8个vitality BUFF定义
- `scripts/buff/`: 新增7个buff脚本（霸主复用overlord逻辑）
- 升级卡牌池（card_level_up.json）: 无变更，仍专注得分
