## ADDED Requirements

### Requirement: Movement plus one buff removed from all project files

movement_plus_one buff SHALL 从项目中完全移除，包括配置文件条目、脚本文件、uid文件和测试代码。

#### Scenario: Config entry removed
- **WHEN** 加载config/buff.json
- **THEN** 不存在buff_id为"movement_plus_one"的条目

#### Scenario: Script files deleted
- **WHEN** 检查scripts/buff/目录
- **THEN** 不存在movement_plus_one_buff.gd和movement_plus_one_buff.gd.uid文件

#### Scenario: Test references removed
- **WHEN** 检查test/scripts/buff/test_combo_buffs.gd
- **THEN** 不存在test_movement_plus_one_buff函数及相关测试代码

#### Scenario: No other hard references
- **WHEN** 搜索整个项目代码
- **THEN** 除可能的注释外，不存在对"movement_plus_one"的硬引用
