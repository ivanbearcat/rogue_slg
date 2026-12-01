## ADDED Requirements

### Requirement: 关卡类型从stage_info.json读取
game_manager.gd中判断关卡类型（普通/精英/BOSS）MUST通过读取stage_info.json中的stage_type字段实现，MUST NOT使用硬编码的关卡号列表（如`if Current.count_stage in [3, 6, 9]`）。

#### Scenario: 精英关判断
- **WHEN** 当前关卡的stage_info.json中stage_type为"精英"
- **THEN** 系统调用_spawn_elite_slime()生成精英史莱姆

#### Scenario: BOSS关判断
- **WHEN** 当前关卡的stage_info.json中stage_type为"BOSS"
- **THEN** 系统调用_spawn_boss_slime(current_stage_info)生成BOSS史莱姆

#### Scenario: 普通关判断
- **WHEN** 当前关卡的stage_info.json中stage_type为"普通"
- **THEN** 系统不生成精英或BOSS史莱姆

#### Scenario: stage_type字段缺失
- **WHEN** 当前关卡的stage_info.json行中缺少stage_type字段
- **THEN** 系统默认为"普通"（不生成精英或BOSS）

### Requirement: 当前关卡配置查询
在关卡切换逻辑中，系统MUST遍历stage_info_json_data找到stage_num等于Current.count_stage的行，将其作为当前关卡配置传递给后续逻辑。该配置MUST同时用于：设置target_score、设置difficulty_icon、设置difficulty tooltip、判断关卡类型。

#### Scenario: 关卡切换时查询配置
- **WHEN** 玩家过关并进入下一关（如从关2进入关3）
- **THEN** 系统从stage_info_json_data中找到stage_num=3的行，读取其stage_type="精英"、target_score=400、stage_type_icon等字段

### Requirement: 新关卡类型分布（3×4周期结构）
stage_info.json中12关的stage_type MUST为：
- 关1: "普通", 关2: "普通", 关3: "精英", 关4: "BOSS"
- 关5: "普通", 关6: "普通", 关7: "精英", 关8: "BOSS"
- 关9: "普通", 关10: "精英", 关11: "精英", 关12: "BOSS"

#### Scenario: 3个周期各以BOSS收尾
- **WHEN** 查看stage_info.json的stage_type分布
- **THEN** 关4/8/12的stage_type均为"BOSS"

#### Scenario: 周期1和2各有2关普通
- **WHEN** 查看关1-4的stage_type
- **THEN** 关1="普通", 关2="普通", 关3="精英", 关4="BOSS"

#### Scenario: 周期3末尾全程高压
- **WHEN** 查看关9-12的stage_type
- **THEN** 关9="普通", 关10="精英", 关11="精英", 关12="BOSS"（4关中仅1关普通）

### Requirement: 精英关仍使用现有_spawn_elite_slime逻辑
精英关的精英史莱姆生成MUST继续使用现有的_spawn_elite_slime()函数，包括：随机门槛类型、从severity="curse"的debuff中随机选取1个诅咒、红色轮廓。不做改动。

#### Scenario: 精英关生成逻辑不变
- **WHEN** 当前关卡stage_type为"精英"（如关3）
- **THEN** 系统调用现有_spawn_elite_slime()，行为与之前完全一致

### Requirement: stage_type驱动UI显示
difficulty_icon的texture和tooltip_text MUST继续从stage_info.json的stage_type_icon和stage_type字段读取。"精英"类型MUST使用"res://images/enemy_icon/elite.png"图标。

#### Scenario: 精英关显示精英图标
- **WHEN** 进入关3（stage_type="精英"）
- **THEN** difficulty_icon显示elite.png，tooltip显示"精英"

#### Scenario: BOSS关显示BOSS图标
- **WHEN** 进入关4（stage_type="BOSS"）
- **THEN** difficulty_icon显示boss.png，tooltip显示"BOSS"
