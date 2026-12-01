## ADDED Requirements

### Requirement: 点数封印配置展开为 6 个独立条目

系统 SHALL 在 `config/debuff.json` 中将原 `point_seal` 单一条目展开为 6 个独立条目（`point_seal_1` ~ `point_seal_6`），每个条目的 `data.disabled_points` 在配置中写死对应点数值。展开后原 `point_seal` 泛化条目 MUST 被删除。

#### Scenario: 点数封印条目结构

- **WHEN** 读取 `config/debuff.json` 中的点数封印条目
- **THEN** MUST 存在 6 个条目，`debuff_id` 分别为 `point_seal_1` 到 `point_seal_6`
- **AND** 每个条目的 `data.disabled_points` MUST 为单元素数组 `[1]` 到 `[6]`
- **AND** 每个条目的 `debuff_icon` MUST 为 `res://images/debuff_icon/point_seal.png`（固定图标，不随点数变化）
- **AND** 每个条目的 `debuff_res` MUST 指向 `res://scripts/debuff/point_seal_buff.gd`（共用脚本）
- **AND** 每个条目的 `debuff_type` MUST 为 `pre_hero_turn_buff`

#### Scenario: 点数封印 tooltip 显眼显示具体点数

- **WHEN** 玩家 hover 点数封印 debuff 图标查看 tooltip
- **THEN** tooltip MUST 包含红色加粗行显示具体封印点数
- **AND** 该行的 BBCode 格式 MUST 为 `\n[color=#cc0808][b]⚠ 本次封印：N点[/b][/color]`（N 为对应点数 1~6）
- **AND** 该行 MUST 出现在通用描述文本之后

### Requirement: 骰型封印配置展开为 5 个独立条目

系统 SHALL 在 `config/debuff.json` 中将原 `type_seal` 单一条目展开为 5 个独立条目（`type_seal_duizi` / `type_seal_shunzi` / `type_seal_tongse` / `type_seal_tongdui` / `type_seal_tongshun`），每个条目的 `data.disabled_types` 在配置中写死对应骰型。展开后原 `type_seal` 泛化条目 MUST 被删除。

#### Scenario: 骰型封印条目结构

- **WHEN** 读取 `config/debuff.json` 中的骰型封印条目
- **THEN** MUST 存在 5 个条目，`debuff_id` 分别为 `type_seal_duizi`、`type_seal_shunzi`、`type_seal_tongse`、`type_seal_tongdui`、`type_seal_tongshun`
- **AND** 每个条目的 `data.disabled_types` MUST 为单元素数组 `["duizi"]`、`["shunzi"]`、`["tongse"]`、`["tongdui"]`、`["tongshun"]`
- **AND** 每个条目的 `debuff_icon` MUST 为 `res://images/debuff_icon/type_seal.png`（固定图标，不随骰型变化）
- **AND** 每个条目的 `debuff_res` MUST 指向 `res://scripts/debuff/type_seal_buff.gd`（共用脚本）
- **AND** 每个条目的 `debuff_type` MUST 为 `pre_hero_turn_buff`

#### Scenario: 骰型封印 tooltip 显眼显示具体骰型

- **WHEN** 玩家 hover 骰型封印 debuff 图标查看 tooltip
- **THEN** tooltip MUST 包含红色加粗行显示具体封印骰型的中文名
- **AND** 该行的 BBcode 格式 MUST 为 `\n[color=#cc0808][b]⚠ 本次封印：对子[/b][/color]`（对子/顺子/同色/同对/同顺）
- **AND** 该行 MUST 出现在通用描述文本之后

### Requirement: 封印脚本删除运行时随机化逻辑

`point_seal_buff.gd` 和 `type_seal_buff.gd` MUST 删除 `_randomize_point()` / `_randomize_type()` 方法及对应的 `_init()` 随机化调用。脚本 SHALL 直接从 `buff_meta.data.disabled_points` / `buff_meta.data.disabled_types` 读取已写死的值。

#### Scenario: 点数封印脚本不再运行时随机

- **WHEN** `point_seal_buff.gd` 的 `_init()` 被调用
- **THEN** MUST NOT 执行任何随机选择逻辑
- **AND** MUST NOT 修改 `buff_meta.data.disabled_points`（配置已写死）
- **AND** MUST NOT 修改 `buff_meta.debuff_icon`（保持配置默认图标）
- **AND** `POINT_ICON_MAP` 常量 MUST 被删除

#### Scenario: 骰型封印脚本不再运行时随机

- **WHEN** `type_seal_buff.gd` 的 `_init()` 被调用
- **THEN** MUST NOT 执行任何随机选择逻辑
- **AND** MUST NOT 修改 `buff_meta.data.disabled_types`（配置已写死）
- **AND** MUST NOT 修改 `buff_meta.debuff_icon`（保持配置默认图标）
- **AND** `TYPE_ICON_MAP` 常量 MUST 被删除

### Requirement: 修复脆弱 tooltip 文案

`fragile` debuff 的 `debuff_tooltip` MUST 从"每回合防御-1（最低0）"修改为"每2回合防御-1（最低0）"，与 `fragile_buff.gd` 中 `count_round % 2 == 0` 的实际逻辑一致。

#### Scenario: 脆弱 tooltip 与代码一致

- **WHEN** 读取 `config/debuff.json` 中 `fragile` 条目的 `debuff_tooltip`
- **THEN** 文案 MUST 包含"每2回合防御-1"而非"每回合防御-1"
- **AND** `fragile_buff.gd` 的 `process_buff()` 逻辑 MUST 保持不变（不改代码）
