## MODIFIED Requirements

### Requirement: Swarm族buff标识符规范化
swarm族3个buff的ID和显示名称 SHALL 使用与"潮涌"主题一致的命名，消除与resonance族的命名冲突。

#### Scenario: 史莱姆潮buff标识
- **WHEN** 系统加载buff配置
- **THEN** 原`slime_plus_one`buff的ID SHALL为`slime_tide`，显示名称 SHALL为"史莱姆潮"

#### Scenario: 潮涌贡奉buff标识
- **WHEN** 系统加载buff配置
- **THEN** 原`slime_sum_score_increase`buff的ID SHALL为`swarm_tithe`，显示名称 SHALL为"潮涌贡奉"

#### Scenario: 史莱姆转生buff标识
- **WHEN** 系统加载buff配置
- **THEN** 原`slime_resonance`buff的ID SHALL为`slime_rebirth`，显示名称 SHALL为"史莱姆转生"

### Requirement: 所有引用位置同步更新
所有硬编码引用旧buff_id的位置 SHALL 同步更新为新ID，包括：配置文件、脚本文件名、脚本内容、图标文件名、测试代码。

#### Scenario: 配置文件字段更新
- **WHEN** 读取`config/buff.json`
- **THEN** 3个buff条目的`buff_id`、`buff_name`、`buff_icon`、`buff_res`字段 SHALL 使用新值

#### Scenario: 脚本文件重命名
- **WHEN** 遍历`scripts/buff/`目录
- **THEN** SHALL存在`slime_tide_buff.gd`、`swarm_tithe_buff.gd`、`slime_rebirth_buff.gd`，且旧文件名 SHALL不存在

#### Scenario: game_manager硬编码引用更新
- **WHEN** game_manager检查buff_id以应用史莱姆数量加成
- **THEN** 匹配的buff_id SHALL为`slime_tide`而非`slime_plus_one`

#### Scenario: public_lock_array引用更新
- **WHEN** swarm_tithe_buff或slime_rebirth_buff执行process_buff
- **THEN** public_lock_array中使用的锁标识 SHALL分别为`swarm_tithe_buff`和`slime_rebirth_buff`

#### Scenario: 图标文件重命名
- **WHEN** 遍历`images/buff_icon/`目录
- **THEN** SHALL存在`slime_tide.png`和`swarm_tithe.png`，且`slime_plus_one.png`和`slime_sum_score_increase.png` SHALL不存在

#### Scenario: 测试代码更新
- **WHEN** 运行swarm族buff测试
- **THEN** 测试函数名、buff_id、脚本路径 SHALL使用新命名，且测试 SHALL全部通过
