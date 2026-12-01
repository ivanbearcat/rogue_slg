## ADDED Requirements

### Requirement: Synergy line rendering
当两个已激活的 Buff 之间存在联动关系时，SHALL 在 Buff 栏中绘制连线。联动关系包括：同族（family 相同）和依赖（requires 引用）。

#### Scenario: Same family line
- **WHEN** 两个已激活的 Buff 拥有相同 `family`（非空）
- **THEN** 在它们的 buff_texture 图标之间绘制白色连线

#### Scenario: Requires dependency line
- **WHEN** 一个已激活的 Buff 的 `requires` 引用了另一个已注册的 Buff
- **THEN** 在它们的图标之间绘制金色连线

### Requirement: Line appearance
连线 SHALL 使用 Line2D 绘制，叠放在 buff_container 上方的独立 Control 层中。同族连线为白色半透明，依赖连线为金色半透明。线宽 2px。

#### Scenario: Line visual properties
- **WHEN** 渲染同族连线
- **THEN** Line2D 的 color 为 `Color(1, 1, 1, 0.5)`，width 为 2

#### Scenario: Dependency line visual properties
- **WHEN** 渲染依赖连线
- **THEN** Line2D 的 color 为 `Color(1, 0.84, 0, 0.5)`，width 为 2

### Requirement: Overlord glow effect
当族主 Buff 激活时（同族≥4），该族所有已激活的 Buff 图标 SHALL 显示光环效果（modulate 变亮 + 脉冲动画）。

#### Scenario: Overlord activation glow
- **WHEN** swarm_overlord 激活（潮涌系 Buff≥4）
- **THEN** 所有潮涌系已激活 Buff 的 buff_texture.modulate 变为 `Color(1.3, 1.3, 1.0, 1.0)` 并播放脉冲 tween

### Requirement: Dynamic line update
连线 SHALL 在以下时机重新计算和渲染：新 Buff 注册时、Buff 清除时、每帧更新位置时。

#### Scenario: Line update on new buff
- **WHEN** 新注册了一个 family="swarm" 的 Buff
- **THEN** 与已有同族 Buff 之间新增连线

#### Scenario: Line removal on buff clear
- **WHEN** 一个同族 Buff 被清除
- **THEN** 与其相关的连线被移除

### Requirement: Synergy overlay node
buff_system.gd SHALL 创建一个名为 `synergy_overlay` 的 Control 节点，作为 buff_container 的兄弟节点，用于承载所有 Line2D 连线。

#### Scenario: Overlay exists
- **WHEN** buff_system._ready() 执行完毕
- **THEN** game_manager 中存在 synergy_overlay Control 节点