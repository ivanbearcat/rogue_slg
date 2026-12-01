## ADDED Requirements

### Requirement: 每张升级卡牌MUST包含至少一个增益效果和一个减益效果

纯增益卡牌（仅有增益无任何减益）MUST NOT存在于卡牌池中。每张卡MUST至少包含一个 color=green 的增益效果和一个 color=red 的减益效果，或者使用swap/copy_from等机制性操作（其效果依赖于当前游戏状态而非确定性增益）。

#### Scenario: 白卡基础分系列包含增减益
- **WHEN** 白卡修改某个点数的基础分
- **THEN** MUST 同时包含至少一个其他点数的减益或倍率的减益

#### Scenario: 机制性操作卡牌（swap/copy等）不需要显式减益
- **WHEN** 卡牌的核心效果使用 swap、copy_from、set_to_max、set_to_avg、set 等机制性操作
- **THEN** 不强制要求额外减益，因为效果本身取决于当前游戏状态（可能有益也可能有害）

#### Scenario: 纯增益卡牌不得存在于卡牌池
- **WHEN** 检查 card_level_up.json 中的所有卡牌
- **THEN** 不存在仅有 add/mul 增益而无任何 sub/div(减益) 或机制性操作的卡牌

### Requirement: 白卡偏执系列设计约束

白卡基础分偏执系列（6张）MUST遵循对称设计：每张卡对一组相邻点数执行+7/-2操作，净收益+5。

#### Scenario: 偏执系列覆盖6组相邻对
- **WHEN** 遍历偏执系列6张卡
- **THEN** 覆盖 1↔2、2↔1、3↔4、4↔3、5↔6、6↔5 的6种组合，每张卡 +7其中一点、-2另一点

### Requirement: 白卡增幅系列设计约束

白卡基础分增幅系列（6张）MUST使用百分比增幅+绝对值牺牲的跨维度取舍：对一个点数基础分×1.15（+15%），对另一个点数基础分-5。

#### Scenario: 增幅系列覆盖6个点数
- **WHEN** 遍历增幅系列6张卡
- **THEN** 每张卡对一个点数 mul 1.15，对另一个不同点数 sub 5

### Requirement: 白卡倍率特训系列设计约束

白卡倍率特训系列（3张：对子特训、顺子特训、同色特训）MUST对低级倍率+12%（mul 1.12），对对应高级倍率-6%（mul 0.94）。

#### Scenario: 特训系列覆盖3种低级倍率
- **WHEN** 遍历特训系列3张卡
- **THEN** 对子特训→对子×1.12 + 同对×0.94；顺子特训→顺子×1.12 + 同顺×0.94；同色特训→同色×1.12 + 同对×0.94

### Requirement: 白卡倍率牺牲系列设计约束

白卡倍率牺牲系列（2张：同对牺牲、同顺牺牲）MUST对高级倍率+18%（mul 1.18），对两个低级倍率分别-8%（mul 0.92）和-7%（mul 0.93）。

#### Scenario: 牺牲系列覆盖2种高级倍率
- **WHEN** 遍历牺牲系列2张卡
- **THEN** 同对牺牲→同对×1.18 + 对子×0.92 + 同色×0.93；同顺牺牲→同顺×1.18 + 顺子×0.92 + 同色×0.93

### Requirement: 新增蓝卡单数突进

卡牌池MUST包含蓝卡"单数突进"：一点+8，五点+8，三点-4，weight=35。

#### Scenario: 单数突进与双数崛起对称
- **WHEN** 蓝卡池中同时存在单数突进和双数崛起
- **THEN** 单数突进强化奇数点数（一、五），双数崛起强化偶数点数（二、四），两者代价不同

### Requirement: 删除紫卡均衡之道和两极分化

卡牌池MUST NOT包含 purple_balance（均衡之道）和 purple_high_low（两极分化）。

#### Scenario: 均衡之道被删除
- **WHEN** 检查 card_level_up.json
- **THEN** 不存在 card_id 为 "purple_balance" 的条目

#### Scenario: 两极分化被删除
- **WHEN** 检查 card_level_up.json
- **THEN** 不存在 card_id 为 "purple_high_low" 的条目

### Requirement: 新增紫卡镜像交换

卡牌池MUST包含紫卡"镜像交换"：三点和四点互换（swap），weight=5。

#### Scenario: 镜像交换使用swap操作
- **WHEN** 玩家选择镜像交换卡
- **THEN** 三点基础分的值与四点基础分的值互换

### Requirement: 新增紫卡倍率吸血

卡牌池MUST包含紫卡"倍率吸血"：对子倍率+25%（mul 1.25），一点-6，六点-6，weight=5。

#### Scenario: 倍率吸血提供跨维度取舍
- **WHEN** 玩家选择倍率吸血卡
- **THEN** 对子倍率乘以1.25，一点基础分减6，六点基础分减6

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