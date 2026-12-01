## ADDED Requirements

### Requirement: 倍率卡牌效果使用百分比乘除操作

倍率相关卡牌的 card_effects 中，作用于倍率属性（duizi_percent、shunzi_percent、tongse_percent、tongdui_percent、tongshun_percent、all_percent）的 operate MUST 使用 `mul`（增益）或 `div`（减益），而非 `add`/`sub`。value MUST 为比例系数（增益≥1.0，减益<1.0但>0.0）。

#### Scenario: 增益倍率使用mul操作
- **WHEN** 卡牌效果目标是倍率属性且为增益效果
- **THEN** operate 为 `mul`，value 为 ≥1.0 的比例系数（如 1.12 表示+12%）

#### Scenario: 减益倍率使用mul操作（乘以小于1的系数）
- **WHEN** 卡牌效果目标是倍率属性且为减益效果
- **THEN** operate 为 `mul`，value 为 <1.0 的比例系数（如 0.90 表示-10%）

#### Scenario: 百分比操作对各骰子数量等级等比例生效
- **WHEN** 一张倍率+12%的卡牌被应用
- **THEN** dice_multiplier_dict 中所有 dice_sum 等级的对应倍率值 MUST 都乘以 1.12（从2骰到8骰，每级真实增幅均为+12%）

#### Scenario: 百分比操作对各骰型等比例生效
- **WHEN** 一张"对子+12%"的卡牌被应用
- **THEN** 无论对子基础倍率是200（2骰）还是1900（6骰），相对增幅 MUST 均为+12%

#### Scenario: 基础分操作保持绝对值体系不变
- **WHEN** 卡牌效果目标是基础分属性（one_score~six_score、all_score、random_score等）
- **THEN** operate MUST 保持 `add`/`sub`/`mul`（百分比增幅基础分的mul操作也允许），value 为绝对值或比例系数，与倍率体系独立

### Requirement: 卡牌描述文字与实际机制一致

卡牌的 card_description 中 MUST 使用百分比表述倍率增减（如"[color=green]+12%[/color]"而非"[color=green]+12[/color]"），MUST 使用绝对值表述基础分增减（如"[color=green]+7[/color]"而非"[color=green]+7%[/color]"）。

#### Scenario: 倍率增益描述使用百分比格式
- **WHEN** 卡牌包含倍率增益效果
- **THEN** card_description MUST 显示如"对子倍率[color=green]+12%[/color]"

#### Scenario: 倍率减益描述使用百分比格式
- **WHEN** 卡牌包含倍率减益效果
- **THEN** card_description MUST 显示如"顺子倍率[color=red]-10%[/color]"

#### Scenario: 基础分增减描述使用绝对值格式
- **WHEN** 卡牌包含基础分增减效果
- **THEN** card_description MUST 显示如"一点[color=green]+7[/color]"或"六点[color=red]-4[/color]"