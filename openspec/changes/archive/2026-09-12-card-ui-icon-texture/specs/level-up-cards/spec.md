## ADDED Requirements

### Requirement: 升级卡牌采用底图+icon双层视觉结构

card_level_up.json 中每张卡牌 MUST 包含 `card_textrue`（底图）与 `icon_texture`（icon 图）两个字段：

- `card_textrue` MUST 仅按 `card_id` 第一段（稀有度颜色）取值：
  - `white` -> `res://images/card/normal.png`
  - `blue` -> `res://images/card/blue.png`
  - `purple` -> `res://images/card/purple.png`
  - `orange` -> `res://images/card/orange.png`
- `icon_texture` MUST 按卡牌的类型段取值，指向 `res://images/ui_icon/<类型>.tres`，类型段集合为：one、two、three、four、five、six、duizi、shunzi、tongse、tongdui、tongshun（共 11 种，均存在对应 tres 资源）

#### Scenario: 白卡底图映射

- **WHEN** 检查任意 `card_id` 以 `white_` 开头的卡牌
- **THEN** 其 `card_textrue` 为 `res://images/card/normal.png`

#### Scenario: 蓝卡底图映射

- **WHEN** 检查任意 `card_id` 以 `blue_` 开头的卡牌
- **THEN** 其 `card_textrue` 为 `res://images/card/blue.png`

#### Scenario: 紫卡与橙卡底图映射

- **WHEN** 检查 `card_id` 以 `purple_` 或 `orange_` 开头的卡牌
- **THEN** 底图分别为 `res://images/card/purple.png` / `res://images/card/orange.png`

#### Scenario: 类型卡的 icon 映射

- **WHEN** 检查任意类型段为 duizi/shunzi/tongse/tongdui/tongshun 或 one~six 的卡牌
- **THEN** 其 `icon_texture` 为 `res://images/ui_icon/<类型段>.tres`

#### Scenario: icon 资源均存在

- **WHEN** 加载所有卡牌的 `icon_texture` 路径
- **THEN** 全部指向 `images/ui_icon/` 下已存在的 .tres 资源，无加载失败

### Requirement: 升级界面动态填充卡的icon图

升级卡牌选择界面生成 3 张随机卡牌时，MUST 同时将每张卡的底图设置到 `card1/card2/card3`（TextureRect），并将 `icon_texture` 加载后设置到对应卡牌下的 `card1_texture/card2_texture/card3_texture` 子节点。

#### Scenario: 三张卡同时显示底图与icon

- **WHEN** `_set_level_up_card()` 完成 3 张随机卡的填充
- **THEN** 每张卡的 icon 子节点 texture 均等于该卡 `icon_texture` 加载结果，且与底图相互独立

#### Scenario: 名称与描述不受icon改动影响

- **WHEN** 卡牌填充完成
- **THEN** `cardN_name` 与 `cardN_description` 的行为与改动前一致

### Requirement: 删除none类型卡牌

卡牌池 MUST NOT 包含任何旧图类型段为 none 的卡牌，即删除以下 3 张：`blue_all_add_risk`（破釜沉舟）、`purple_frenzy`（走火入魔）、`orange_full_boost`（全面强化）。

#### Scenario: none卡牌不存在于卡池

- **WHEN** 检查 card_level_up.json 与随机抽卡逻辑
- **THEN** 不存在 card_id 为 `blue_all_add_risk`、`purple_frenzy`、`orange_full_boost` 的条目，且它们不会被抽中

## MODIFIED Requirements

### Requirement: 现有卡牌修复约束

对保留但需修复的卡牌，MUST遵循以下规则：
- blue_duizi_overdraft（对子透支）：MUST添加顺子倍率减益（mul 0.90）
- blue_tongse_bet（同色押注）：MUST添加同对倍率减益（mul 0.90）
- purple_resonance（骰子共鸣）：MUST添加三点减益（sub 3）
- purple_feedback（倍率反哺）：MUST将顺子改为mul操作，MUST添加六点减益（sub 4）
- purple_chain（连锁反应）：MUST添加对子倍率减益（mul 0.90）
- orange_mega_resonance（超级共鸣）：MUST添加三点-4和四点-4减益

#### Scenario: 修复后的卡牌均非纯增益

- **WHEN** 检查所有修复后的卡牌
- **THEN** 每张卡均包含至少一个减益效果
