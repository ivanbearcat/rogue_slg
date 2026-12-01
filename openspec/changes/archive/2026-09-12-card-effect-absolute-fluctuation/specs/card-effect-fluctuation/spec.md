# 卡牌效果浮动规则 Spec Delta

## Purpose

约束升级卡牌生成时 add/sub 类效果值的随机浮动规则：固定基准值 ±2 的整数区间，保证小基准值卡牌也有真实波动，并允许效果值为 0。

## ADDED Requirements

### Requirement: add/sub 效果值按固定 ±2 绝对区间浮动

系统 SHALL 将升级卡牌中 operate 为 add 或 sub 的效果值从基准值浮动为 [value - 2, value + 2] 内的均匀随机整数。

#### Scenario: 基准值 7 的卡牌

- **WHEN** 一条 add/sub 效果的基准值为 7
- **THEN** 浮动后的值为 5、6、7、8 或 9 之一，且各值等概率出现

#### Scenario: 基准值 2 的卡牌

- **WHEN** 一条 add/sub 效果的基准值为 2
- **THEN** 浮动后的值在 [0, 4] 内（含 0 和 4）

#### Scenario: 大基准值收窄相对波动

- **WHEN** 一条 add/sub 效果的基准值为 25
- **THEN** 浮动后的值在 [23, 27] 内（相对波动约 ±8%，属设计预期）

### Requirement: 效果值下限为 0

系统 SHALL 允许浮动后的 add/sub 效果值为 0，不得将下限钳制到 1。

#### Scenario: 浮动到 0 的效果

- **WHEN** 基准值为 2 的 add 效果浮动出 0
- **THEN** 该效果值为 0 且被正常采用，卡牌描述如实显示"加 0 点"效果

### Requirement: 其他操作类型不受 ±2 规则影响

对 operate 为 mul 的效果，系统 SHALL 依旧只对增量部分（value - 1.0）浮动；对 set、swap、copy_from、set_to_max、set_to_avg 类效果，系统 SHALL 保持不浮动。

#### Scenario: mul 卡牌行为不变

- **WHEN** 一条 mul 效果基准值为 1.3（即 +30%）
- **THEN** 实际效果值为 1.0 + 0.3 × [0.8, 1.2]，即 +24% 到 +36% 之间

#### Scenario: 不浮动类型行为不变

- **WHEN** 一条效果 operate 为 set 或 swap
- **THEN** 效果值与基准值完全一致，无任何浮动
