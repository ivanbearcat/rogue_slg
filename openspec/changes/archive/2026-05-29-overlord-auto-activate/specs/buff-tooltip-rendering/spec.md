## MODIFIED Requirements

### Requirement: Buff tooltip格式化
系统 SHALL 将buff的原始tooltip纯文本、家族、标签等元数据格式化为BBCode字符串，包含icon图标、名称粗体、数值着色、家族名着色、标签高亮。对于有family字段的BUFF，SHALL追加领主激活进度提示行。

#### Scenario: 格式化带家族的buff tooltip含领主进度
- **WHEN** 调用 `TooltipFormatter.format_buff(buff_meta)`，输入包含 `"family": "swarm"` 且当前蜂群系已注册3个BUFF
- **THEN** 输出BBCode字符串 SHALL 在标签行之后追加一行：领主进度提示，格式为`💡 蜂群系Buff≥4时激活[潮涌霸主]：所有蜂群系加成×1.5（当前：3/4）`，进度数字使用灰色

#### Scenario: 格式化带家族的buff tooltip进度已满
- **WHEN** 调用 `TooltipFormatter.format_buff(buff_meta)`，输入包含 `"family": "swarm"` 且当前蜂群系已注册4个BUFF
- **THEN** 领主进度提示 SHALL 显示`（当前：4/4）`部分使用绿色(#0fff5b)高亮，并追加`已激活`标注

#### Scenario: 格式化领主buff tooltip含激活状态
- **WHEN** 调用 `TooltipFormatter.format_buff(buff_meta)`，输入为领主BUFF（tags包含"legendary"且"multiplicative"）
- **THEN** 输出BBCode字符串 SHALL 在描述文本行后追加`（已激活 ✓）`，使用绿色(#0fff5b)粗体

#### Scenario: 格式化无家族buff tooltip无领主提示
- **WHEN** 调用 `TooltipFormatter.format_buff(buff_meta)`，输入不包含 `"family"` 字段
- **THEN** 输出 SHALL NOT 包含领主进度提示行