# Spec Delta

## ADDED Requirements

### Requirement: 选人画面悬停 tooltip
选人画面的职业卡与 BOSS 选择格 SHALL 接入 TooltipManager 动态绑定 tooltip：悬停时在鼠标附近显示、移出即隐藏；SHALL 在悬停时刻才做翻译与格式化（语言热切换后再次悬停取实时值）；绑定 SHALL 清空节点原生 tooltip_text 避免双显。BOSS 行的空占位格 SHALL NOT 绑定 tooltip（悬停无弹窗）。

#### Scenario: 悬停显示与移出隐藏

- **WHEN** 鼠标悬停到职业卡或 BOSS 格上再移开
- **THEN** 悬停时弹窗在鼠标附近显示对应内容，移开后立即隐藏

#### Scenario: 空占位格无 tooltip

- **WHEN** 鼠标悬停到 BOSS 行预留的空占位格
- **THEN** 不显示任何弹窗

#### Scenario: 语言热切后悬停取实时值

- **WHEN** 切换语言后再次悬停同一格
- **THEN** 弹窗内容按当前语言在悬停时刻重新翻译与格式化

### Requirement: 选人画面职业卡 tooltip 内容
职业卡 tooltip SHALL 显示：职业名称行、移动力行（按该职业配置的移动力，"N 格"）、技能行（按技能配置中该职业的行，逐条"技能名：描述"）；该职业在技能配置中无行时（占位职业）SHALL 显示"技能待实装"占位行替代技能行，SHALL NOT 编造未实装的技能特性。技能实装并补配置后，tooltip SHALL 自动展示新行（内容由配置驱动）。

#### Scenario: 士兵卡显示技能简介

- **WHEN** 悬停士兵职业卡
- **THEN** 弹窗显示职业名、移动力与三技能的名称与描述（与技能配置一致，数值按格式化器规则着色）

#### Scenario: 占位职业显示待实装

- **WHEN** 悬停无技能配置行的职业卡（当前法师/弓箭手）
- **THEN** 弹窗显示职业名与移动力，技能区显示"技能待实装"，不显示虚构技能描述

### Requirement: 选人画面 BOSS 格 tooltip 内容
BOSS 格 tooltip SHALL 显示：BOSS 名称行（BOSS 语义色）、弱点行（与场内 BOSS 弱点句式同源：门槛骰型与骰数 + "达成时本次攻击得分 ×2，并驱散 BOSS 的诅咒"说明）、固定诅咒行（逐条按 debuff 格式化）、常驻能力行（逐条按 debuff 格式化）。内容 SHALL 取自选中 BOSS 的注册表条目与 debuff 配置按 ID 查行；条目缺失对应字段时对应行 SHALL 省略且不产生错误。

#### Scenario: 混沌之王 tooltip 结构

- **WHEN** 悬停混沌之王 BOSS 格
- **THEN** 弹窗依次显示 BOSS 名称、弱点行（同顺 3 骰 + ×2 与驱散说明）、固定诅咒攻击削弱行、常驻能力混沌变换行

#### Scenario: 条目缺行省略

- **WHEN** 某注册表条目未配置常驻能力时悬停该 BOSS 格
- **THEN** 弹窗省略常驻能力行，其余行正常显示，无错误
