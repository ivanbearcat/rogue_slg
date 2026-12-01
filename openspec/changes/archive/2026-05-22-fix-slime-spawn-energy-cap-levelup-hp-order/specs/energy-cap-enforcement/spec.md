## ADDED Requirements

### Requirement: 能量增加时强制上限约束
系统 SHALL 在能量（power）增加时强制执行上限约束，确保 `Current.power` 永不超过 `Current.max_power`。

#### Scenario: 击杀能量史莱姆时能量不超过上限
- **WHEN** 玩家击杀能量史莱姆，且当前能量已达到 max_power（2）
- **THEN** 能量保持为 max_power，不增加

#### Scenario: 击杀能量史莱姆时能量正常增加
- **WHEN** 玩家击杀能量史莱姆，且当前能量为0
- **THEN** 能量增加为1

#### Scenario: buff增加max_power后能量上限正确
- **WHEN** max_power从2增加到3，当前能量为2
- **THEN** 击杀能量史莱姆后能量可以增加到3（不超过新的max_power）

### Requirement: power setter统一上限约束
`current.gd` 中 `power` 的 setter SHALL 在赋值时执行 `mini(v, max_power)` 约束，确保任何途径对 power 的赋值都不会超过上限。

#### Scenario: 直接赋值超过上限时被约束
- **WHEN** 代码执行 `Current.power = 5`，且 max_power 为 2
- **THEN** power 实际值为 2

#### Scenario: 能量瓶补满不超过上限
- **WHEN** 使用能量瓶（`Current.power = Current.max_power`）
- **THEN** power 正确设为 max_power，UI按钮正确禁用