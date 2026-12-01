## Context

当前 buff 系统已具备数据驱动管线(`BuffSystem` 5时序×4生命周期)、家族/标签查询 API、动态 tooltip 重生成机制(`rich_tooltip._on_mouse_entered()` 通过 `buff_instance` meta 调用 `_get_tooltip_extra()`)。本次变更在此成熟基座上做数值调整与展示增强,不引入新架构。

现存问题:
- `golden_touch` 的 `/3` 结算逻辑硬编码在 `game_manager._on_stage_clear_button_pressed()`(line 1846-1852),`process_buff()` 为空 pass —— buff 不拥有自己的效果逻辑
- `gold_empire` 倍率 `0.10` 过强
- `tooltip_formatter.OVERLORD_EFFECTS` 字典(line 51-60)有 4 处与代码脱节:coin(写"每回合+2金币"实际是击杀加成)、hunt(写"+15%"实际+50%)、swift(写"移动力+1"实际能量上限+1)、evolution(写"所有基础分+1"实际随机1点+1%倍率)
- 共鸣链的 `chain_multiplier` 和共鸣霸主的 `resonance_ramp` 是核心成长状态,tooltip 完全不体现

`dynamic-buff-tooltip-extra` change 已建好 `_get_tooltip_extra()` 虚方法 + `buff_instance` meta 通道,`color_brand_buff.gd` 是已落地的范例。共鸣链作为新消费者零成本复用。

## Goals / Non-Goals

**Goals:**
- 黄金之手:逻辑归入 buff 自身(`process_buff()`),`game_manager` 仅委托调用;金币阈值 3→10
- 金元帝国:倍率 10%→1%,tooltip 同步
- `OVERLORD_EFFECTS` 4 处描述对齐代码真相(以代码为单一真相源)
- 共鸣链 tooltip 动态显示当前 `chain_multiplier`
- 共鸣霸主 `resonance_ramp` 在所有共鸣系 buff tooltip 中可见(集中处理,一处生效)

**Non-Goals:**
- 不扩展 `BuffSystem` 时序(不新增 `stage_clear` 时序)—— 黄金之手采用委托调用路径
- 不改共鸣链 / 共鸣霸主的叠层积累逻辑(`chain_multiplier` ±0.10、`resonance_ramp += 0.01` 均不变)
- 不改其他家族领主的效果代码(仅修正 `OVERLORD_EFFECTS` 描述字典)
- 不为非共鸣系 buff 增加叠层 tooltip(本次仅共鸣系)
- 不改 `format_buff()` 签名(extra_text 参数已存在)
- 不实现 debuff 侧动态 extra

## Decisions

### 决策 1:黄金之手逻辑归位采用"委托调用"而非"扩展管线"

**选择**:`golden_touch_buff.gd` 的 `process_buff()` 接管 `/10` 结算逻辑(含金币增加、飘字效果、await sleep);`game_manager._on_stage_clear_button_pressed()` 通过 `BuffSystem` 查找到 golden_touch 实例后调用其 `process_buff()`,移除原硬编码的 `/3` 逻辑。

**理由**:扩展管线(新增 `stage_clear` 时序)需改 `BuffSystem` 核心 `TIMINGS` 数组、`pipelines` 网格、`do_buff()` 遍历 + EventBus 事件,风险大且 `stage_clear` 是唯一消费者,收益不抵成本。委托调用让 buff 拥有效果所有权(核心诉求),又不触动管线架构。

**备选(否决)**:新增 `stage_clear` 时序 —— 否决因管线扩展影响所有 `do_buff` 遍历路径,需全量回归;且为单一 buff 扩展核心架构不合理。

**调用路径**:
```
_on_stage_clear_button_pressed():
  ① total_coins += count_add_coins  (关卡奖励金币,不变)
  ② if BuffSystem.is_buff_registered("golden_touch"):
       找到实例 → await instance.process_buff()  (委托)
  ③ 后续关卡切换逻辑(不变)
```

需在 `BuffSystem` 增加按 `buff_id` 查找实例的方法(现有 `is_buff_registered` 只返回 bool,需扩展为 `get_buff_instance(buff_id) -> Buff`)。

### 决策 2:OVERLORD_EFFECTS 修正以代码为单一真相源

**选择**:逐一比对 8 个领主的代码实现,将 `OVERLORD_EFFECTS` 字典中 coin/hunt/swift/evolution 4 处改为与代码完全一致;同时同步 `buff.json` 中 gold_empire 的 tooltip(10%→1%)。其余 4 个(swarm/desperation/vitality/resonance)已一致,不动。

**对齐后的 4 处值**:
| family | 修正后描述 |
|--------|-----------|
| coin | 铸币系≥4时激活，每有5个金币，击杀获得1%的得分加成 |
| hunt | 猎杀系≥4时激活，猎杀系累积得分额外+50% |
| swift | 疾风系≥4时激活，能量上限+1，攻击时本回合每移动过1格+5%得分 |
| evolution | 进化系≥4时激活，每回合随机1个点数基础分+1，随机1个骰型倍率+1% |

**理由**:代码是运行时真实行为,描述应追随代码而非反之。反向(改代码迁就描述)会引入额外的平衡性影响。

### 决策 3:共鸣链复用 `_get_tooltip_extra()` 虚方法

**选择**:`resonance_chain_buff.gd` 覆写 `_get_tooltip_extra()`,实时读取 `chain_multiplier` 返回 BBCode 着色行。

**文案格式**:`当前叠层：N层(N%)`,其中 `N = int(chain_multiplier / 0.01)`(即 0.10→10层(10%)),共鸣系家族色 `#42A5F5`。

**语义说明**:`chain_multiplier` 是"下次攻击将应用的叠层"(process_buff 先应用再调整),tooltip 文案用"当前叠层"而非"已生效叠层",避免误导。

**备选(否决)**:在 `process_buff` 末尾手动 `set_rich_tooltip` 刷新 —— 否决因 hover 时会被动态重生成覆盖(dynamic-buff-tooltip 机制),手动刷新是冗余的;虚方法在 hover 时实时读状态才是正解。

### 决策 4:共鸣霸主 `resonance_ramp` 在 `format_buff()` 集中处理

**选择**:在 `tooltip_formatter.format_buff()` 的"领主进度提示"段(line 99-108)之后,新增一段:当 `family == "resonance"` 且 `BuffSystem.get_family_count("resonance") >= 4` 且 `BuffSystem.resonance_ramp > 0` 时,追加 `💡 当前共振：N层(N%)` 行。

**理由**:共鸣系有 6 个 buff(dice_mastery/color_brand/rainbow_surge/resonance_chain/four_color_resonance/chromatic_frenzy),若每个都覆写 `_get_tooltip_extra()` 会有 6 处重复代码且 color_brand 需合并两段 extra。集中处理一处生效,所有共鸣系 buff(含未来新增)自动获得该行,且与现有"领主进度提示"集中处理的模式一致。

**与决策 3 的共存**:共鸣链的 `_get_tooltip_extra()` 返回的是自身 `chain_multiplier`(实例级),`format_buff()` 集中追加的是 `resonance_ramp`(全局级),两者 extra 来源不同、行不同,在 tooltip 中并存显示,互不干扰(extra 先于家族行追加)。

**文案格式**:`当前共振：N层(N%)`,其中 `N = int(resonance_ramp / 0.01)`。与共鸣链叠层文案格式统一,便于玩家建立"N层=N%"的心智模型。

### 决策 5:叠层数值显示用整数层而非小数倍率

**选择**:`chain_multiplier` 和 `resonance_ramp` 均显示为 `N层(N%)` 而非 `×0.10`。

**理由**:玩家心智中"层"比"倍率小数"直观;`0.01` 为 1 层是代码中 resonance_ramp 的增量单位,天然对齐。

## Risks / Trade-offs

- **[黄金之手逻辑迁移时序]** `process_buff()` 内含 `await Tools.time_sleep(1)`,委托调用需 `await instance.process_buff()`,否则关卡切换可能在飘字完成前执行。→ **Mitigation**:`_on_stage_clear_button_pressed` 中 `await` 该调用,保持与原硬编码 `await Tools.time_sleep(1)` 一致的阻塞语义。
- **[BuffSystem 新增 get_buff_instance 方法]** 需遍历所有时序查找,但 buff 数量有限(单局<30),性能无虞。→ **Mitigation**:复用 `is_buff_registered` 的遍历模式,返回首个匹配实例。
- **[OVERLORD_EFFECTS 与 buff.json 双源]** 修正后 `OVERLORD_EFFECTS`(tooltip_formatter)与 `buff.json` 的 `buff_tooltip` 仍是两份描述,未来可能再次脱节。→ **Mitigation**:本次不消除双源(改动过大),但在代码注释标注"此处应与 buff.json 同步"。
- **[共鸣霸主未激活时 resonance_ramp 为 0]** 若共鸣系<4,resonance_ramp 不会增长,tooltip 不显示共振行(条件 `>= 4` 把关),避免显示无意义的"0层(0%)"。→ **Mitigation**:条件判断已覆盖。
- **[color_brand 双 extra 并存]** color_brand 既有自身烙印 extra 又有集中追加的共振行,tooltip 行数增加。→ **Mitigation**:两行内容正交(烙印=颜色,共振=数值),不冗余;视觉上 extra 行先于家族行,层次清晰。

## Migration Plan

无数据迁移,纯代码 + 配置改动。回滚策略:还原 6 个文件(`golden_touch_buff.gd` / `gold_empire_buff.gd` / `resonance_chain_buff.gd` / `tooltip_formatter.gd` / `game_manager.gd` / `config/buff.json`)+ 还原 `buff_system.gd`(若新增了 get_buff_instance),无残留状态。

## Open Questions

无。所有数值(3→10、10%→1%)、文案("N层(N%)")、路径(委托调用、集中处理)均已确认。
