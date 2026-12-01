## Context

绝境族系是Roguelike SLG中的8大buff族系之一，核心主题是"越惨越强"。当前4个buff全部是被动触发型：HP≤2时触发（危机之力+50%、生命壁垒+2防御）、回合≥7触发（残血收割+25%）、debuff多时触发（诅咒焚烧+12%/个）。缺少主动制造风险的维度。

现有buff系统采用数据驱动管线架构：5个时序（pre_attack / post_attack / pre_enemy_turn / pre_hero_turn / post_hero_move）× 4个生命周期（ONCE / STAGE / ALWAYS / ELITE），buff脚本继承 `Buff` 基类，通过 `BuffSystem` autoload 管理注册和执行。

关键代码：
- `scripts/buff/buff.gd`: 基类，提供 `set_buff()` / `process_buff()` / `clear_buff()` 生命周期
- `scripts/autoload/buff_system.gd`: 管线管理，按 ONCE→STAGE→ELITE→ALWAYS 顺序执行
- `scripts/autoload/current.gd`: 游戏状态单例，`player_hp` / `total_score` / `target_score` 等属性
- `config/buff.json`: buff配置表，每个条目包含 buff_id / buff_name / buff_type / buff_price / family / tags 等

## Goals / Non-Goals

**Goals:**
- 新增破釜沉舟buff：pre_hero_turn时序，HP>2扣1HP换+35%得分，HP≤2安全停用
- 新增背水一战buff：post_attack时序，落后目标50%时+40%，空攻扣1HP
- 两个buff均归属desperation族系，计入霸主激活计数
- 复用现有buff管线架构，无需修改BuffSystem核心代码

**Non-Goals:**
- 不修改现有绝境族系buff的数值或机制
- 不修改霸主激活门槛（仍≥4）
- 不添加新的时序类型或生命周期类型
- 不修改商店UI或buff购买流程

## Decisions

### Decision 1: 破釜沉舟选用 pre_hero_turn 时序

**选择**: pre_hero_turn（英雄回合开始前触发）

**替代方案**:
- post_hero_move：移动后触发 → 玩家可能已消耗移动力才发现被扣血，体验差
- post_attack：攻击后触发 → 和攻击得分绑定，但每回合可能攻击多次，叠加次数不可控

**理由**: pre_hero_turn每回合触发一次且在行动之前，玩家能清楚看到"我这回合被扣了血，要顶着低血线打"，紧张感前置。与铁壁、铁胃等pre_hero_turn buff同时机，交互清晰。HP>2的阈值确保不会在HP=2时就触发（给危机之力留出空间），HP降到2后自动停用，玩家处于危机之力的触发线上但不再被持续扣血。

### Decision 2: 破釜沉舟的HP阈值为>2（而非>1）

**选择**: HP>2时才扣血，即只有HP≥3时触发

**替代方案**:
- HP>1（即HP≥2就触发）→ HP降到1才停，太危险，和霸主免死机制冲突
- HP>3 → 太保守，只有满血才触发，不够刺激

**理由**: HP>2的设计让玩家在HP=2时处于"安全区"——不再被扣血但也失去了增幅。此时恰好是危机之力（HP≤2→+50%）的触发线。玩家从HP5开始，打3回合后到HP2，获得3回合×35%增幅，然后自动切换到危机之力的50%增幅。这个过渡是自然且有策略的。

### Decision 3: 背水一战在post_attack时序触发

**选择**: post_attack（攻击后触发）

**理由**: 背水一战需要判断本次攻击的得分情况（是否得分=0），必须在攻击结算后才能判断。post_attack时序是现有管线中最合适的。绝境族系已有curse_burner使用此时序，模式成熟。

### Decision 4: 背水一战的"未得分"判定

**选择**: 本次攻击得分=0时判定为"未得分"

**替代方案**:
- 击杀数=0 → 某些攻击可能不杀史莱姆但有基础得分，概念不一致
- 得分<某阈值 → 太模糊

**理由**: 得分=0是最明确的判定条件，对应"这回合攻击完全落空"。代码中 `Current.once_total_score` 记录本次攻击得分，直接比较即可。

### Decision 5: buff的生命周期选择

**选择**: 两个新buff均使用 STAGE 生命周期（单关内持续生效）

**理由**: 两个buff都是每关内持续生效的，不需要ONCE（一次性）或ELITE（精英关专用）或ALWAYS（全局永驻）。这与现有大多数同类型buff的生命周期一致（crisis_power、curse_burner等均为STAGE）。

## Risks / Trade-offs

- **[风险] 破釜沉舟+铁胃=白嫖** → 铁胃的效果是"每回合扣血-1"，恰好抵消破釜沉舟的扣血。这不是bug而是一个有趣的combo，玩家需要同时投入2个buff位和12金币才能达成，代价合理。不做额外限制。

- **[风险] 背水一战可能连续扣血致死** → HP=1时如果空攻扣血会直接到0=死亡。这是预期的高风险行为——玩家需要确保攻击有效。绝境霸主的免死机制可以兜底。不做额外安全阀。

- **[风险] 绝境族系buff增至6个，霸主激活过于容易** → 当前4个buff需要几乎全买才能激活霸主（≥4），新buff让选择空间更大但激活门槛不变。这是预期的改善，让绝境流更容易成型。
