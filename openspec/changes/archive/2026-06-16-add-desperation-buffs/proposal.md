## Why

绝境族系目前只有4个buff（残血收割、危机之力、生命壁垒、诅咒焚烧）+ 1个霸主，全部是被动触发型——"等着变惨再发力"。缺少主动制造风险换取爆发的维度，构建路线单一。需要2个高风险高收益的新buff来丰富绝境族的策略空间：一个让玩家主动卖血换增幅，一个让落后局面下押注翻盘但承担空攻惩罚。

## What Changes

- 新增 **破釜沉舟 (scorched_earth)** buff：回合开始时，若HP>2则扣1HP，本回合攻击得分+35%；否则（HP≤2）不扣血也无增益
- 新增 **背水一战 (last_stand)** buff：攻击后，若当前分数低于目标分数50%则本次得分+40%；若本次攻击未得分（得分=0）则HP-1
- 在 `config/buff.json` 中添加2个buff的配置条目
- 在 `scripts/buff/` 中创建2个buff的GDScript实现文件
- 绝境族系从4个buff扩展为6个buff，霸主激活门槛不变（≥4），更容易达成激活条件

## Capabilities

### New Capabilities
- `scorched-earth-buff`: 破釜沉舟buff——每回合开始时若HP>2扣1HP换取+35%得分增幅，HP≤2时安全停用
- `last-stand-buff`: 背水一战buff——落后目标分数50%时攻击得分+40%，但空攻扣1HP

### Modified Capabilities
<!-- 无现有spec需要修改 -->

## Impact

- `config/buff.json`: 添加2条新buff配置
- `scripts/buff/`: 新增 `scorched_earth_buff.gd` 和 `last_stand_buff_buff.gd`
- `scripts/autoload/buff_system.gd`: 无需修改，现有管线已支持 pre_hero_turn 和 post_attack 时序
- `scripts/autoload/current.gd`: 破釜沉舟需要读写 `player_hp`，背水一战需要读写 `player_hp` 和比较 `total_score` vs `target_score`；这些属性均已存在
- 绝境族系buff总数从4增至6，霸主激活更容易（仍需≥4）
