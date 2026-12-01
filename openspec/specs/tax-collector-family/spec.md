## MODIFIED Requirements

### Requirement: tax_collector无派系确认
tax_collector SHALL 保持family为空字符串("")，确认不属于任何家族体系。

#### Scenario: tax_collector不属于任何家族
- **WHEN** 读取buff.json中tax_collector条目
- **THEN** family字段为""，BuffSystem.get_family_count("coin")不包含tax_collector

#### Scenario: tax_collector不影响任何领主激活
- **WHEN** 计算各家族buff数量
- **THEN** tax_collector不计入任何家族计数
