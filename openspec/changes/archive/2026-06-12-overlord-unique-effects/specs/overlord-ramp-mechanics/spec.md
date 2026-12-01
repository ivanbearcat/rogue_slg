## ADDED Requirements

### Requirement: Resonance ramp state management
buff_system SHALL 维护 `resonance_ramp: float` 实例变量，初始值为0.0，每关开始时重置为0.0。当共鸣系领主激活(同族≥4)且有共鸣系buff成功触发得分时，`resonance_ramp += 0.05`，上限0.50。

#### Scenario: Resonance ramp initialization
- **WHEN** buff_system初始化或新关卡开始
- **THEN** resonance_ramp = 0.0

#### Scenario: Resonance ramp increment on family contribution
- **WHEN** 共鸣系≥4 buff已注册，_track_family_contribution记录到resonance族有正向得分贡献
- **THEN** resonance_ramp = min(resonance_ramp + 0.05, 0.50)

#### Scenario: Resonance ramp no increment when overlord not active
- **WHEN** 共鸣系已注册buff数量<4，有共鸣系buff成功触发得分
- **THEN** resonance_ramp不增加

### Requirement: Combo ramp state management
buff_system SHALL 维护 `combo_ramp: float` 实例变量，初始值为0.0，每关开始时重置为0.0。当连击系领主激活(同族≥4)且玩家消耗移动力时，`combo_ramp += 0.03`，上限0.50。

#### Scenario: Combo ramp initialization
- **WHEN** buff_system初始化或新关卡开始
- **THEN** combo_ramp = 0.0

#### Scenario: Combo ramp increment on movement consumption
- **WHEN** 连击系≥4 buff已注册，game_manager调用BuffSystem.increment_combo_ramp()
- **THEN** combo_ramp = min(combo_ramp + 0.03, 0.50)

#### Scenario: Combo ramp no increment when overlord not active
- **WHEN** 连击系已注册buff数量<4，玩家消耗移动力
- **THEN** combo_ramp不增加

### Requirement: Increment API for external triggers
buff_system SHALL 提供 `increment_combo_ramp()` 公共方法供game_manager在玩家移动时调用。

#### Scenario: increment_combo_ramp called
- **WHEN** game_manager调用BuffSystem.increment_combo_ramp()
- **THEN** 若连击系≥4 buff已注册，combo_ramp += 0.03(上限0.50)；否则无操作

### Requirement: Ramp reset on stage change
buff_system SHALL 在关卡切换时将resonance_ramp和combo_ramp重置为0.0。

#### Scenario: Stage change resets ramps
- **WHEN** 收到clear_stage_buff事件或新关卡开始
- **THEN** resonance_ramp = 0.0，combo_ramp = 0.0
