## Context

铸币系(coin)是9大buff派系之一，当前包含6个可购买buff+1个领主。核心问题是buff同质化——多数鼓励囤积金币而非消费，削弱了金币→buff→更强→更多金币的正循环。当前buff_system管线架构支持5个时序(pre_attack/post_attack/pre_enemy_turn/pre_hero_turn/post_hero_move)×4个生命周期(ONCE/STAGE/ALWAYS/ELITE)，7个buff重做需要在此框架内调整。

金币经济关键参数：初始15金、每关结算约3~8金、buff售价3~9金、刷新费1→2→3递增(每关重置)。

## Goals / Non-Goals

**Goals:**
- 重做7个铸币系/关联buff的效果，使攒钱与花钱都有收益
- 新增buff购买折扣机制以支持税吏的新效果
- 保持coin族领主(金元帝国)激活路径可行(需≥4个coin系buff)
- 所有新效果在现有buff_system管线框架内实现，不新增时序

**Non-Goals:**
- 不新增buff(如之前讨论的"铸币共鸣"或"熔金淬刃")——用户明确只改现有7个
- 不修改debuff或其他派系的buff
- 不修改金币技能(coin_skill)系统
- 不修改商店UI布局或购买流程架构(仅加折扣逻辑)

## Decisions

### D1: coin_attack_score_increase 时序迁移

**决策**：从`post_attack`迁移到`pre_enemy_turn`

**理由**：原效果"攻击后每金币+2%得分"是攻击增益，新效果"每回合获得金币数的分数"是回合固定收入。`pre_enemy_turn`是回合结束阶段，适合固定收入型buff。

**替代方案**：保持post_attack但改为"攻击时每金币+1分"——但这仍然是攻击增益，不符合"每回合获得"的语义。

**影响**：buff.json的`buff_type`字段需更新；buff注册时需使用`set_pre_enemy_turn_buff`而非`set_post_attack_buff`；buff_system管线中该buff从post_attack管线移到pre_enemy_turn管线。

### D2: golden_touch 外部流程实现

**决策**：采用被动标记型buff模式（process_buff=pass），在game_manager关卡结算流程中通过`BuffSystem.is_buff_registered("golden_touch")`检查并执行效果

**理由**：关卡结束不在5个标准时序中。已有的`sustain`、`comeback_king`、`war_supply`等buff都采用此模式，实现成熟一致。

**替代方案**：在pre_enemy_turn的最后一回合检测即将过关——但判断"即将过关"需要预计算，复杂度高且不可靠。

### D3: 税吏折扣机制

**决策**：在Current新增`buff_price_discount: int = 0`，税吏set_buff时+1，game_manager购买buff时检查并扣减折扣（一次性），购买后折扣清零

**理由**：最简实现，只影响buff购买价格，不影响消耗品/刷新/金币技能。一次性折扣避免多税吏叠加导致价格归零。

**替代方案**：
- 永久折扣(不清零)——买3个税吏=所有buff-3金，过于强力
- 修改buff.json的buff_price字段——不可行，buff_price是配置数据不应动态修改
- 修改shop_buff_X字典的buff_price——技术上可行但违反数据不变性原则

**UI影响**：金币不足判断(`Current.total_coins < shop_buff_X["buff_price"]`)需改为`< max(0, buff_price - discount)`；价格标签显示需减去折扣；金币不足变灰逻辑在Current setter中需同步更新。

### D4: 铸币增压触发条件

**决策**：`Current.slime_die_sum >= 4`时触发，金币+2

**理由**：`slime_die_sum`是单次攻击击杀的史莱姆总数，已在现有代码中计算。门槛≥4比≥3更合理——典型技能攻击2~4格，杀≥4需要较大范围技能，有策略筛选。

### D5: 金币风暴概率机制

**决策**：`process_buff`中使用`randf() < 0.3`判定，成功则+2金币

**理由**：概率触发是roguelike常见模式，30%概率+2金≈期望0.6金/回合，一关约5金，售价7金约1.5关回本。合理但不会过强。

### D6: 金元帝国效果实现

**决策**：`process_buff`中计算`bonus = roundi(once_total_score * (total_coins / 5) * 0.10)`，在coin系≥4时生效

**理由**：直接使用整数除法`total_coins / 5`得到阶梯数，每阶梯10%。简单、可预测、与现有百分比加分模式一致。

## Risks / Trade-offs

- **[R1] coin族只剩5个buff供领主激活(需要4个)** → 原来6个coin+税吏不算，改后coin仍5个(回合金币/金币击杀/铸币增压/黄金之手/金币风暴)，税吏移出不影响 → 无风险

- **[R2] coin_attack_score_increase改为固定数值加分(金币数=分数)** → 如果目标分数是100+，10金币/回合≈80分/关可能过强；如果目标分数是500+则合理 → 需要根据实际数值曲线验证，建议先实现再根据测试调整

- **[R3] 税吏折扣只影响buff购买** → 税吏售价3金省1金表面亏2金，但价值在于买得起原本买不起的高价buff(杠杆效应) → 策略性足够

- **[R4] 黄金之手关卡结束+金币可能形成缓慢复利** → 每5金+1金，增长缓慢线性(10→12→14...)，远低于之前20%方案的指数增长 → 可接受

- **[R5] 铸币增压≥4门槛可能触发频率低** → 如果玩家多用2~3格小范围技能，几乎不触发；用大范围技能时则有意义 → 这正是策略筛选的设计意图
