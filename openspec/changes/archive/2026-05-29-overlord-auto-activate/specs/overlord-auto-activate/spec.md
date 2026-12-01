## ADDED Requirements

### Requirement: Overlord auto-activation on family threshold
系统 SHALL 在每次购买并注册同族BUFF后，检查该家族已注册BUFF数量。当数量≥4时，自动注册该家族对应的领主BUFF，无需玩家购买。

#### Scenario: Family count reaches threshold
- **WHEN** 玩家购买第4个蜂群系BUFF，`BuffSystem.get_family_count("swarm")`变为4
- **THEN** 系统 SHALL 自动调用`_set_buff()`注册`swarm_overlord`领主BUFF，创建图标并显示在overlord_container中

#### Scenario: Family count below threshold
- **WHEN** 玩家购买第3个蜂群系BUFF，`BuffSystem.get_family_count("swarm")`为3
- **THEN** 系统 SHALL NOT 注册`swarm_overlord`领主BUFF

#### Scenario: Overlord already registered
- **WHEN** `swarm_overlord`已被自动注册，玩家购买第5个蜂群系BUFF
- **THEN** 系统 SHALL NOT 重复注册`swarm_overlord`

### Requirement: Overlord excluded from shop pool
商店 SHALL NOT 将标记为`auto_activate: true`的BUFF条目包含在随机抽取的商店池中。

#### Scenario: Overlord not in shop
- **WHEN** `_set_shop_buff()`从`buff_json_data`中随机抽取商店商品
- **THEN** 所有`auto_activate: true`的条目 SHALL 被排除，不出现在3个商店槽位中

#### Scenario: Non-overlord buffs still available
- **WHEN** `_set_shop_buff()`执行
- **THEN** 所有`auto_activate`不为true的BUFF条目 SHALL 仍可被抽取

### Requirement: Overlord buff data auto_activate flag
buff.json中6个领主BUFF条目 SHALL 声明`"auto_activate": true`字段，且 SHALL NOT 包含`buff_price`字段。

#### Scenario: Overlord data structure
- **WHEN** 从buff.json加载swarm_overlord条目
- **THEN** 该条目 SHALL 包含`"auto_activate": true`且 SHALL NOT 包含`buff_price`键

#### Scenario: Non-overlord data unchanged
- **WHEN** 从buff.json加载非领主BUFF条目
- **THEN** 该条目 SHALL NOT 包含`auto_activate`字段，且 SHALL 保留`buff_price`字段

### Requirement: Overlord multiplier simplified to family count only
`_apply_overlord_multiplier()` SHALL 仅检查`family_count >= 4`作为领主乘法激活条件，SHALL NOT 检查领主BUFF是否已注册。

#### Scenario: Overlord multiplier activates on family count
- **WHEN** 蜂群系已注册BUFF数量为4，`_apply_overlord_multiplier()`执行
- **THEN** SHALL 追加`int(accumulated * 0.5)`额外得分，无论`swarm_overlord`是否已注册

#### Scenario: Overlord multiplier does not activate below threshold
- **WHEN** 蜂群系已注册BUFF数量为3，`_apply_overlord_multiplier()`执行
- **THEN** SHALL NOT 追加额外得分

### Requirement: Overlord registration check removed
`_is_overlord_registered()`方法 SHALL 从`buff_system.gd`中移除。所有调用点 SHALL 替换为`get_family_count() >= 4`检查。

#### Scenario: Vitality overlord heal check
- **WHEN** game_manager检查vitality领主回血×1.5条件
- **THEN** SHALL 使用`BuffSystem.get_family_count("vitality") >= 4`而非`BuffSystem._is_overlord_registered("vitality")`

### Requirement: Overlord auto-activate check after buff registration
`game_manager._set_buff()` SHALL 在BUFF注册完成后调用`_check_overlord_auto_activate(buff_row)`检查是否需要自动注册领主。

#### Scenario: Auto-activate check triggered
- **WHEN** `_set_buff(buff_row)`执行完毕
- **THEN** SHALL 调用`_check_overlord_auto_activate(buff_row)`，传入刚注册的BUFF数据

#### Scenario: Auto-activate check determines family
- **WHEN** `_check_overlord_auto_activate()`接收到family为"swarm"的buff_row
- **THEN** SHALL 检查`BuffSystem.get_family_count("swarm")`是否≥4，若是则查找并注册swarm_overlord