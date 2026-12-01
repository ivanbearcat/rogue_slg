## ADDED Requirements

### Requirement: BOSS诅咒配置字段
stage_info.json中BOSS关的配置行MUST包含以下诅咒相关字段：
- `boss_fixed_curses`: 固定诅咒debuff ID列表（array of string），这些诅咒MUST在BOSS生成时强制施加
- `boss_curse_count`: 随机诅咒数量（integer），系统MUST从debuff.json中severity="curse"的条目中随机抽取该数量的诅咒施加

非BOSS关的配置行MUST NOT包含上述字段（或这些字段MUST被忽略）。

#### Scenario: 守门人BOSS的诅咒配置
- **WHEN** 当前关卡为第4关（boss_id="gatekeeper"）
- **THEN** boss_fixed_curses为空数组[]，boss_curse_count=1（仅1个随机诅咒）

#### Scenario: 变色龙BOSS的诅咒配置
- **WHEN** 当前关卡为第8关（boss_id="chameleon"）
- **THEN** boss_fixed_curses为空数组[]，boss_curse_count=2（2个随机诅咒）

#### Scenario: 混沌王BOSS的诅咒配置
- **WHEN** 当前关卡为第12关（boss_id="chaos_king"）
- **THEN** boss_fixed_curses=["attack_score_down"]，boss_curse_count=2（1个固定诅咒+2个随机诅咒）

### Requirement: BOSS诅咒施加逻辑
_spawn_boss_slime()函数MUST按以下顺序施加诅咒：
1. 先施加boss_fixed_curses列表中的所有固定诅咒
2. 再从debuff.json中severity="curse"的条目中随机抽取boss_curse_count个不重复的诅咒施加
3. 固定诅咒和随机诅咒MUST NOT重叠（随机抽取时MUST排除已在boss_fixed_curses中的debuff_id）

#### Scenario: 仅随机诅咒
- **WHEN** boss_fixed_curses=[]且boss_curse_count=1
- **THEN** 系统从curse池中随机抽取1个诅咒施加

#### Scenario: 固定+随机诅咒
- **WHEN** boss_fixed_curses=["attack_score_down"]且boss_curse_count=2
- **THEN** 系统先施加attack_score_down固定诅咒，再从curse池中（排除attack_score_down）随机抽取2个诅咒施加

#### Scenario: 配置缺失时使用fallback
- **WHEN** stage_config中缺少boss_fixed_curses和boss_curse_count字段
- **THEN** boss_fixed_curses默认为[]，boss_curse_count默认为1

#### Scenario: boss_curse_count超过可用诅咒数
- **WHEN** boss_curse_count=3但curse池中（排除固定诅咒后）只有2个可用诅咒
- **THEN** 系统施加所有可用诅咒（不足部分跳过，不报错）

### Requirement: 诅咒UI显示
BOSS生成时的debuff_effect_label MUST显示所有施加的诅咒（固定+随机），格式与现有精英/BOSS诅咒显示一致。

#### Scenario: 混沌王BOSS诅咒显示
- **WHEN** 混沌王BOSS生成并施加1固定+2随机诅咒
- **THEN** debuff_effect_label显示"BOSS出现！"后跟3个诅咒图标
