## ADDED Requirements

### Requirement: Overlord container in buff_ui
buff_ui内部 SHALL 使用VBoxContainer作为根容器，包含两行：上方为原buff_container行（普通增益图标），下方为overlord_container行（领主图标）。

#### Scenario: buff_ui internal structure
- **WHEN** main.tscn加载buff_ui节点
- **THEN** buff_ui的子节点 SHALL 为VBoxContainer，VBoxContainer内 SHALL 包含两个子行：上方为原Panel+buff_container，下方为overlord行Panel+overlord_container

#### Scenario: buff_container reference preserved
- **WHEN** game_manager.gd通过`%buff_container`引用buff_container
- **THEN** buff_container SHALL 仍为HFlowContainer，位置在VBoxContainer的上方行中

### Requirement: Overlord container with golden border
overlord_container行 SHALL 使用金色边框Panel作为背景，与普通buff_container的半透明黑色Panel视觉区分。

#### Scenario: Overlord panel style
- **WHEN** overlord_container行的Panel渲染
- **THEN** Panel SHALL 使用金色（#FFD700）边框样式，边框宽度≥2px

#### Scenario: Overlord container layout
- **WHEN** overlord_container渲染
- **THEN** SHALL 为HFlowContainer，图标水平流式排列，与buff_container布局方式一致

### Requirement: Overlord buff icon in overlord_container
领主BUFF的`set_buff()`方法 SHALL 将图标加入`game_manager.overlord_container`而非`game_manager.buff_container`。

#### Scenario: Overlord icon placement
- **WHEN** swarm_overlord_buff.gd的`set_buff()`执行
- **THEN** `buff_texture` SHALL 作为子节点加入`game_manager.overlord_container`

#### Scenario: Normal buff icon unchanged
- **WHEN** 非领主BUFF的`set_buff()`执行
- **THEN** `buff_texture` SHALL 仍加入`game_manager.buff_container`

### Requirement: Overlord activation flash animation
领主BUFF图标首次出现时 SHALL 播放闪烁动画：scale从0→1.2→1 + modulate.a从0→1，持续约0.5秒。

#### Scenario: Overlord icon flash on appear
- **WHEN** swarm_overlord领主BUFF自动注册，图标加入overlord_container
- **THEN** 图标 SHALL 播放Tween动画：scale在0.5秒内从Vector2(0,0)到Vector2(1.2,1.2)再到Vector2(1,1)，同时modulate.a从0到1

#### Scenario: Normal buff no flash
- **WHEN** 非领主BUFF注册
- **THEN** 图标 SHALL NOT 播放闪烁动画，保持原有行为