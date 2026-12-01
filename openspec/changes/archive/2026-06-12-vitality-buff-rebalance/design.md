## Context

生机系(vitality)是6个BUFF家族之一，核心定位是"回血/生存驱动续航"。当前实现存在以下问题：

1. **生机霸主无限成长**：每次回血事件触发max_hp+2，一局游戏可让max_hp从5膨胀到15+，破坏平衡
2. **嗜血战意双功能过强**：阈值-5+溢出保留两个效果叠加，10金币性价比过高
3. **逆境翻盘机制错位**：降低阈值是预防性效果，与"逆境翻盘"的应急语义不符
4. **以战养战线性回血过强**：残余7只史莱姆回7HP，收益过高
5. **缺少击杀回血策略**：生机系所有回血都偏向"留怪/防守"，没有与"积极清怪"匹配的选项

关键实现文件：
- `scripts/game_manager.gd`：_apply_score_heal()、_check_stage_clear()、_on_potion_button_pressed()
- `config/buff.json`：BUFF数据定义
- `scripts/buff/`：各BUFF脚本

## Goals / Non-Goals

**Goals:**
- 将生机霸主从无限成长改为可控的过关固定收益
- 简化嗜血战意为单功能(溢出保留)，降低价格匹配价值
- 让逆境翻盘名副其实(低血量应急增效)
- 降低以战养战回血量，改为阶梯式
- 新增击杀回血BUFF，填补"积极清怪"策略空白

**Non-Goals:**
- 不修改其他家族(潮涌/金元/共鸣/连击/绝境)的BUFF
- 不修改debuff系统
- 不修改血瓶获取的基础阈值机制(仅修改嗜血战意的阈值-5部分)
- 不修改生机霸主的激活条件(vitality≥4)

## Decisions

### D1: 生机霸主 — 过关hp+1，满血时max_hp+1

**选择**：过关时hp+1；若hp==max_hp(满血)，则max_hp+1

**替代方案**：
- A) 仅hp+1，满血不加上限 → 满血时buff完全浪费，体验差
- B) 仅max_hp+1 → 不回血，纯成长，前期无感
- C) hp+1且max_hp+1 → 每关固定+2有效血量，成长过快

**理由**：方案保证每关必定增加1点有效血量。残血时直接回1HP有即时价值，满血时上限+1有成长价值，永不被浪费。

**实现位置**：`game_manager.gd` 的 `_check_stage_clear()` 中，在以战养战回血逻辑之后添加霸主过关回血逻辑。删除所有"回血时max_hp+2"的代码（_on_potion_button_pressed和以战养战回血中的霸主检查）。

### D2: 嗜血战意 — 仅溢出保留(封顶)，删除阈值-5，价格10→7

**选择**：保留溢出保留但增加封顶(accumulated不超过effective_threshold)，删除阈值-5

**溢出封顶规则**：
- 血瓶未满时：正常溢出保留(accumulated -= effective_threshold)
- 血瓶已满时：accumulated截断为min(accumulated, effective_threshold)，不再增长

**替代方案**：
- A) 溢出保留无封顶 → 血瓶满时可囤积大量累计，用掉后瞬间再获多瓶，过强
- B) 完全删除溢出保留 → buff变为空，不可取

**理由**：封顶防止囤积，同时保留溢出保留的核心价值(不浪费超额得分)。

**实现位置**：`game_manager.gd` 的 `_apply_score_heal()` 中，删除blood_fury_count阈值降低逻辑，保留溢出保留分支，在while循环后添加封顶逻辑。

### D3: 逆境翻盘 — HP=1时血瓶恢复量+1

**选择**：使用血瓶时，若HP==1则heal_amount=2，否则heal_amount=1

**替代方案**：
- A) HP≤2时+2 → 触发条件过宽，太容易触发
- B) HP=1时血瓶恢复量×2 → 语义相同但乘法不如加法直观

**理由**：HP=1是真正的"逆境"，此时+2HP(从1到3)实现"翻盘"。加法比乘法更可预测。

**实现位置**：`game_manager.gd` 的 `_on_potion_button_pressed()` 中，heal_amount根据HP和comeback_king决定。删除`_apply_score_heal()`中逆境翻盘的阈值降低逻辑。

### D4: 以战养战 — floor(残余史莱姆/3) HP

**选择**：阶梯式回血，公式为floor(残余史莱姆数/3)

**替代方案**：
- A) floor(史莱姆/2) → 2只就回1HP，削弱不够
- B) ceil(史莱姆/3) → 1只就回1HP，几乎没削弱

**理由**：floor(n/3)在3只时才回1HP，6只回2HP，9只回3HP。大幅削弱低史莱姆数时的回血，保留高史莱姆数时的价值。

**实现位置**：`game_manager.gd` 的 `_check_stage_clear()` 中，sustain_heal = floor(sustain_slime_count / 3)。

### D5: 新BUFF mass_kill_heal — 单次击杀>3只回1HP

**选择**：post_attack时序，检查单次攻击击杀数>3则回1HP

**属性**：
- buff_id: mass_kill_heal
- buff_name: 屠戮盛宴
- family: vitality
- buff_type: post_attack_buff
- buff_price: 5
- rarity: common
- tags: on_attack, hp, aggression

**替代方案**：
- A) 击杀每3只回1HP → 与以战养战太相似
- B) 击杀>2只回1HP → 触发太容易

**理由**：>3只的门槛确保不会轻易触发，需要一次攻击清掉大片史莱姆才有收益。与以战养战(过关时残余史莱姆)形成策略互斥。

**实现位置**：新增`scripts/buff/mass_kill_heal_buff.gd`，在process_buff()中检查击杀数。

### D6: 霸主增幅范围调整

生机霸主旧效果(回血×1.5)已被完全替换为过关回血+满血成长，不再有"增幅"概念。需确认：
- 霸主新效果(过关hp+1/max_hp+1)不与任何其他回血交互
- 删除所有"霸主×1.5增幅"相关逻辑和spec引用

## Risks / Trade-offs

- [生机系整体强度下降] → 霸主从无限成长变固定收益，嗜血战意删阈值-5，以战养战大幅削弱。整体生机系续航能力降低，但更可控。→ 通过新BUFF(屠戮盛宴)补偿部分回血能力
- [逆境翻盘触发条件苛刻] → 仅HP=1时增效，HP=2不触发。→ 这是设计意图：真正的逆境才翻盘
- [以战养战1-2只史莱姆0收益] → 残余1-2只时不回血。→ 阶梯式设计鼓励留更多史莱姆，与屠戮盛宴(鼓励杀更多)形成策略选择
- [溢出封顶可能让玩家感觉"浪费"] → 血瓶满时累计被截断。→ 封顶防止囤积失控，且无嗜血战意时溢出直接清零，有嗜血战意至少保留到阈值
