## MODIFIED Requirements

### Requirement: 经济型buff回本期归一化
经济型buff的收益SHALL调整到回本期2-5回合。具体修改如下：

| buff_id | 原效果 | 新效果 | 修改文件 |
|---------|--------|--------|---------|
| mint_press | 单次击杀≥4+2金 | 单次击杀≥3+2金 | mint_press_buff.gd |
| coin_storm | 30%概率+2金 | 50%概率+2金 | coin_storm_buff.gd |
| triple_round_toll | 3倍数回合+2金 | 3倍数回合+3金 | triple_round_toll_buff.gd |
| golden_touch | 每5金币+1金 | 每3金币+1金 | golden_touch_buff.gd |
| comeback_king | HP=1时血瓶+1 | HP≤2时血瓶+1 | comeback_king_buff.gd |

#### Scenario: mint_press降低击杀阈值
- **WHEN** mint_press_buff执行且单次击杀史莱姆=3
- **THEN** 金币SHALL增加2

#### Scenario: mint_press低于3不触发
- **WHEN** mint_press_buff执行且单次击杀史莱姆=2
- **THEN** 金币SHALL不增加

#### Scenario: coin_storm概率提升
- **WHEN** coin_storm_buff执行
- **THEN** 50%概率获得2金币（原30%）

#### Scenario: triple_round_toll金额提升
- **WHEN** triple_round_toll_buff执行且当前回合数为3的倍数
- **THEN** 金币SHALL增加3（原2）

#### Scenario: golden_touch降低金币阈值
- **WHEN** 关卡结束且golden_touch_buff已注册，当前金币=7
- **THEN** 额外金币SHALL为floor(7/3)=2（原floor(7/5)=1）

#### Scenario: comeback_king放宽HP条件
- **WHEN** comeback_king_buff生效且玩家HP=2
- **THEN** 血瓶恢复量SHALL额外+1（即+2HP）
