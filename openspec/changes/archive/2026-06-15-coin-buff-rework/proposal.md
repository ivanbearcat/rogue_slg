## Why

当前铸币系(coin)buff设计同质化严重：6个buff中有4个直接鼓励"攒钱不花"（金币击杀加分、黄金之手、金币风暴、金元帝国），导致金币系统的核心循环（赚取→消费→更强）被削弱——玩家最优策略变成囤积金币而非消费。需要重做铸币系buff，让攒钱和花钱都有收益，增加策略张力。

## What Changes

- **回合结束金币增加(turn_coin_increase)**：效果从"每回合+1金币"改为"3的倍数回合+2金币"
- **金币数量击杀增加分数(coin_attack_score_increase)**：效果从"攻击后每金币+2%攻击得分"改为"每回合获得金币数量的分数"；时序从`post_attack`改为`pre_enemy_turn`
- **铸币增压(mint_press)**：效果从"每击杀1只史莱姆+1金币"改为"单次击杀史莱姆≥4时+2金币"
- **黄金之手(golden_touch)**：效果从"每5金币+15%攻击得分"改为"关卡结束时每有5个金币+1金币"；从攻击加成变为关卡结算收入；需改为外部流程标记型buff
- **金币风暴(coin_storm)**：效果从"金币≥8时回合结束+目标分3%"改为"每回合30%概率获得2金币"；从条件得分变为概率收入
- **税吏(tax_collector)**：价格从5改为3；派系从`""`保持为`""`(无派系)；效果从"购买后首次攻击+25%"改为"下一次购买buff类商品价格-1"（一次性折扣）；需新增全局折扣机制
- **金元帝国(gold_empire)**：效果从"coin系≥4时每回合金币20%分数+金币+2"改为"coin系≥4时每有5金币击杀+10%得分加成"

## Capabilities

### New Capabilities
- `buff-price-discount`: buff购买价格折扣机制——税吏需要此机制来实现"下次购买buff价格-1"的功能，包括Current新增折扣标记、game_manager购买流程折扣计算、UI价格显示更新

### Modified Capabilities
- `coin-buff-effects`: 7个铸币系buff的效果重做——涉及buff.json配置更新、buff脚本逻辑重写、时序变更、外部流程集成

## Impact

- **配置文件**：`config/buff.json`中7个buff的`buff_tooltip`、`buff_type`、`buff_price`、`family`字段更新
- **buff脚本**：7个`scripts/buff/*_buff.gd`文件的`set_buff()`/`process_buff()`/`clear_buff()`逻辑重写
- **Current/autoload**：新增`buff_price_discount`属性（税吏折扣标记）
- **game_manager**：buff购买流程需检查折扣标记并扣减；关卡结算流程需检查golden_touch标记并执行金币奖励；UI价格显示需反映折扣
- **buff_system**：coin_attack_score_increase的时序从post_attack迁移到pre_enemy_turn
- **测试**：`test/scripts/buff/test_coin_buffs.gd`需全面更新以匹配新效果
