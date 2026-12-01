## Why

金币系与共鸣系 buff 存在数值失衡、描述与代码脱节、叠层状态对玩家不可见三类问题:(1) 黄金之手 /3 过强且逻辑硬编码在 `game_manager` 外部流程,未走 buff 标准管线;(2) 金元帝国 10% 加成过高,需下调至 1%;(3) `tooltip_formatter` 的 `OVERLORD_EFFECTS` 字典有 4 处与代码真实效果不符;(4) 共鸣链 / 共鸣霸主的成长性叠层(`chain_multiplier` / `resonance_ramp`)是核心机制,却完全不在 tooltip 中体现,玩家无法感知成长。本次一并修正,使数值平衡、描述与代码一致、叠层状态可见。

## What Changes

- **黄金之手(golden_touch)数值调整 + 逻辑归位**:金币阈值 `/3` → `/10`;触发时机(关卡结束)与激活逻辑不变,但将原本硬编码在 `game_manager._on_stage_clear_button_pressed()` 中的 `/3` 结算逻辑移入 `golden_touch_buff.gd` 的 `process_buff()`,`game_manager` 改为委托调用 buff 实例方法。**BREAKING**(金币产出数值变化)。
- **金元帝国(gold_empire)数值下调**:击杀得分加成倍率 `0.10` → `0.01`(每5金币1%);同步 `buff.json` 的 `buff_tooltip`。
- **`OVERLORD_EFFECTS` 字典对齐代码真相**:修正 `tooltip_formatter.gd` 中 4 处与代码脱节的领主效果描述 —— `coin`(改后1%描述)、`hunt`(累积×50%而非+15%)、`swift`(能量上限+1/每格5%而非移动力+1)、`evolution`(随机基础分+1+随机倍率+1% 而非所有基础分+1)。
- **共鸣链 tooltip 显示当前叠层**:`resonance_chain_buff.gd` 覆写 `_get_tooltip_extra()`,hover 时动态显示当前 `chain_multiplier`(例 "5层(50%)")。复用已建好的 `dynamic-buff-tooltip-extra` 基础设施(`buff_instance` meta + `_get_tooltip_extra()` 虚方法)。
- **共鸣霸主 tooltip 集中显示共振叠层**:在 `tooltip_formatter.format_buff()` 中,当 `family == "resonance"` 且共鸣霸主已激活(resonance系≥4)时,自动追加一行显示 `BuffSystem.resonance_ramp`(文案 "N层(N%)")。一处改动,所有共鸣系 buff tooltip 统一生效。

## Capabilities

### New Capabilities

(无 —— 本次均为对已有 capability 的需求修改)

### Modified Capabilities

- `coin-buff-effects`: 黄金之手金币阈值 3→10 且逻辑归入 buff 自身;金元帝国加成 10%→1%
- `buff-overlord`: `OVERLORD_EFFECTS` 字典 4 处描述(coin/hunt/swift/evolution)对齐代码真实效果
- `resonance-chain-delayed`: 共鸣链 tooltip 需动态显示当前 `chain_multiplier` 叠层
- `resonance-overlord-delayed`: 共鸣霸主的 `resonance_ramp` 叠层需在所有共鸣系 buff tooltip 中可见
- `dynamic-buff-tooltip`: 共鸣链加入 `_get_tooltip_extra()` 覆写者行列(已有机制的新消费者)

## Impact

- **脚本**:`scripts/buff/golden_touch_buff.gd`(逻辑接管)、`scripts/buff/gold_empire_buff.gd`(倍率)、`scripts/buff/resonance_chain_buff.gd`(覆写)、`scripts/tooltip_formatter.gd`(OVERLORD_EFFECTS + 共鸣叠层行)、`scripts/game_manager.gd`(委托调用)
- **配置**:`config/buff.json`(golden_touch、gold_empire 两处 `buff_tooltip`)
- **无新增依赖、无 API 破坏性变更**(除数值平衡外)
- **回归风险**:黄金之手逻辑迁移需确认关卡结算时序不变;金元帝国数值下调影响 coin 系强度曲线
