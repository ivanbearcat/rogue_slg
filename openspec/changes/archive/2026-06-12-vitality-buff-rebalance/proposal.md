## Why

生机系BUFF存在严重的强度失衡：生机霸主(每次回血max_hp+2)导致无限成长失控，嗜血战意(阈值-5+溢出保留)效果过强且价格偏高，以战养战(线性回血)在残余史莱姆多时回血量过高。同时生机系缺少与"积极清怪"策略匹配的回血BUFF，所有回血都偏向"留怪/防守"策略。需要对生机系进行整体平衡性调整，并引入击杀回血BUFF填补策略空白。

## What Changes

- **BREAKING** 生机霸主(vitality_overlord)：效果从"vitality≥4激活，每次回血max_hp+2"改为"激活后，过关时hp+1；若hp已满则max_hp+1"
- **BREAKING** 嗜血战意(blood_fury)：删除"阈值-5"效果，仅保留溢出保留（封顶=当前阈值），价格从10降至7
- **BREAKING** 逆境翻盘(comeback_king)：效果从"超防御值史莱姆每只阈值-3"改为"HP=1时血瓶恢复量+1(即+2HP)"
- **BREAKING** 以战养战(sustain)：效果从"每只残余史莱姆回1HP(线性)"改为"floor(残余史莱姆/3)HP(阶梯式)"
- 新增BUFF mass_kill_heal(屠戮盛宴)：单次攻击击杀>3只史莱姆回1HP，vitality家族

## Capabilities

### New Capabilities
- `mass-kill-heal`: 新BUFF屠戮盛宴的数据定义、效果实现和tooltip

### Modified Capabilities
- `vitality-buffs`: 生机霸主、嗜血战意、逆境翻盘、以战养战的效果变更
- `blood-fury-buff`: 嗜血战意删除阈值-5，溢出保留增加封顶，价格调整
- `buff-overlord`: 生机霸主效果从回血增幅改为过关回血+满血成长
- `score-heal`: 嗜血战意溢出保留封顶机制影响得分回血结算
- `potion-system`: 逆境翻盘新效果(HP=1时血瓶+2)影响血瓶使用逻辑

## Impact

- `scripts/game_manager.gd`: _apply_score_heal()溢出封顶逻辑、_check_stage_clear()霸主过关回血、_on_potion_button_pressed()逆境翻盘血瓶增效、以战养战阶梯公式
- `config/buff.json`: blood_fury价格10→7、新增mass_kill_heal定义
- `scripts/buff/vitality_overlord_buff.gd`: 霸主效果重写
- `scripts/buff/blood_fury_buff.gd`: 删除阈值-5逻辑
- `scripts/buff/comeback_king_buff.gd`: 效果重写为血瓶增效
- `scripts/buff/sustain_buff.gd`: 回血公式改为阶梯式
- 新增 `scripts/buff/mass_kill_heal_buff.gd`
- `all_buffs_doc.md`: 文档更新
- `openspec/specs/`: 多个spec文件更新
